import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import '../../../core/network/api_exception.dart';
import '../data/animal_repository.dart';
import '../domain/animal_summary.dart';
import '../domain/animal_detail.dart';
import '../domain/animal_home_selection.dart';

enum AnimalListPhase { signedOut, idle, loading, ready, error }

/// One app-owned snapshot. Session identity is an opaque generation, not a token.
class AnimalListController extends ChangeNotifier {
  AnimalListController(this.repository);
  final AnimalRepository repository;
  Object? _session;
  Object? get sessionIdentity => _session;
  AnimalListPhase phase = AnimalListPhase.signedOut;
  AnimalDetail? lastUpdatedDetail;
  int? lastHomeChangedId;
  int? lastCoolingChangedId;
  final _homes = <int, AnimalHomeSelection>{};
  AnimalHomeSelection? homeOf(int id) => _homes[id];
  int mutationRevision = 0;
  final _removedIds = <int>{};
  bool isRemoved(int id) => _removedIds.contains(id);
  int get readGeneration => _generation;
  List<AnimalSummary> _animals = const [];
  List<AnimalSummary> get animals => _animals;
  int? selectedId;
  AnimalSummary? get selected =>
      _animals.where((a) => a.id == selectedId).firstOrNull;
  CancelToken? _token;
  Future<void>? _pending;
  int _generation = 0, _consumers = 0;
  bool _disposed = false;

  /// Future real auth composition must call this for login/logout/account switch.
  /// New login instances need a new identity even when the account ID is equal.
  void setSession(Object? identity) {
    if (identical(identity, _session)) return;
    _invalidate();
    _session = identity;
    lastUpdatedDetail = null;
    lastHomeChangedId = null;
    lastCoolingChangedId = null;
    _homes.clear();
    _removedIds.clear();
    _animals = const [];
    selectedId = null;
    phase = identity == null ? AnimalListPhase.signedOut : AnimalListPhase.idle;
    notifyListeners();
  }

  void retain() => _consumers++;
  void release() {
    if (_consumers > 0) _consumers--;
    if (_consumers == 0 && phase == AnimalListPhase.loading) {
      _invalidate();
      phase = _session == null
          ? AnimalListPhase.signedOut
          : AnimalListPhase.idle;
    }
  }

  void _invalidate() {
    _generation++;
    _token?.cancel('Animal list request superseded.');
    _token = null;
    _pending = null;
  }

  void select(int id) {
    if (phase != AnimalListPhase.ready || !_animals.any((a) => a.id == id)) {
      return;
    }
    selectedId = id;
    notifyListeners();
  }

  Future<void> ensureLoaded() =>
      phase == AnimalListPhase.idle ? load() : Future.value();

  /// Publish the PATCH response before refetching summaries. Invalidate old GETs.
  void updated(AnimalDetail value, {required Object session}) {
    if (_disposed || !identical(session, _session) || isRemoved(value.id)) {
      return;
    }
    _invalidate();
    lastUpdatedDetail = value;
    lastHomeChangedId = null;
    lastCoolingChangedId = null;
    _observeHome(value);
    mutationRevision++;
    _animals = List.unmodifiable([
      for (final animal in _animals)
        if (animal.id == value.id)
          AnimalSummary(
            id: value.id,
            name: value.name,
            species: value.species,
            morph: value.morph,
            feed: value.feed,
            alertCount: value.alerts.length,
          )
        else
          animal,
    ]);
    phase = AnimalListPhase.ready;
    notifyListeners();
  }

  /// 204 confirms deletion; a fresh full list can confirm only inaccessibility.
  /// Both remove this ID from the current session's navigable local state.
  void removed(
    int id, {
    required Object session,
    List<AnimalSummary>? freshList,
  }) {
    if (_disposed || !identical(session, _session)) return;
    if (id <= 0 || freshList?.any((a) => a.id == id) == true) {
      throw ArgumentError('Removed animal must not be in the confirmed list.');
    }
    _invalidate();
    _removedIds.add(id);
    _homes.remove(id);
    lastCoolingChangedId = null;
    lastHomeChangedId = null;
    // This is a removal event, not a replay of an earlier PATCH on another ID.
    lastUpdatedDetail = null;
    mutationRevision++;
    _animals = List.unmodifiable(
      (freshList ?? _animals).where((a) => !isRemoved(a.id)),
    );
    if (!_animals.any((a) => a.id == selectedId)) {
      selectedId = _animals.firstOrNull?.id;
    }
    phase = AnimalListPhase.ready;
    notifyListeners();
  }

  void _observeHome(AnimalDetail value) {
    if (value.character == null) {
      return; // No observable setting in this response.
    }
    final observed = AnimalHomeSelection.fromDetail(value);
    if (observed == null) {
      _homes.remove(value.id);
    } else {
      _homes[value.id] = observed;
    }
  }

  /// Only a current detail controller calls this after its generation checks.
  void observedDetail(AnimalDetail value, {required Object session}) {
    if (_disposed || !identical(session, _session) || isRemoved(value.id)) {
      return;
    }
    final before = _homes[value.id];
    _observeHome(value);
    if (before != _homes[value.id]) notifyListeners();
  }

  void homeChanged(
    int id,
    AnimalHomeSelection selection, {
    required Object session,
  }) {
    if (_disposed || !identical(session, _session) || isRemoved(id)) return;
    _invalidate();
    _homes[id] = selection;
    lastCoolingChangedId = null;
    lastUpdatedDetail = null;
    lastHomeChangedId = id;
    mutationRevision++;
    notifyListeners();
  }

  /// PUT only returns dates. Refetch derived feed/health status, never infer it.
  void coolingChanged(int id, {required Object session}) {
    if (_disposed || !identical(session, _session) || isRemoved(id)) return;
    _invalidate();
    lastUpdatedDetail = null;
    lastHomeChangedId = null;
    lastCoolingChangedId = id;
    mutationRevision++;
    notifyListeners();
  }

  /// Publish an explicit readback only if no intervening mutation occurred.
  bool reconciled(
    List<AnimalSummary> values, {
    required Object session,
    required int revision,
    required int readGeneration,
  }) {
    if (_disposed ||
        !identical(session, _session) ||
        revision != mutationRevision ||
        readGeneration != _generation) {
      return false;
    }
    _invalidate();
    _animals = List.unmodifiable(values.where((a) => !isRemoved(a.id)));
    if (!_animals.any((a) => a.id == selectedId)) {
      selectedId = _animals.firstOrNull?.id;
    }
    phase = AnimalListPhase.ready;
    notifyListeners();
    return true;
  }

  Future<void> load({bool refresh = false, int? selectCreatedId}) {
    if (_disposed) return Future.value();
    if (_session == null || !repository.canRead) {
      _invalidate();
      _animals = const [];
      selectedId = null;
      phase = AnimalListPhase.signedOut;
      notifyListeners();
      return Future.value();
    }
    if (_pending != null && !refresh) return _pending!;
    _invalidate();
    final generation = _generation;
    final session = _session;
    final token = CancelToken();
    _token = token;
    phase = AnimalListPhase.loading;
    // Install the Future before notifying consumers, to deduplicate reentry.
    final future = Future<void>.microtask(() async {
      try {
        if (!_current(generation, session, token)) return;
        final values = await repository.load(cancelToken: token);
        if (!_current(generation, session, token)) return;
        if (!repository.canRead) {
          setSession(null);
          return;
        }
        _animals = List.unmodifiable(values.where((a) => !isRemoved(a.id)));
        final preferred = selectCreatedId ?? selectedId;
        selectedId = _animals.any((a) => a.id == preferred)
            ? preferred
            : _animals.firstOrNull?.id;
        phase = AnimalListPhase.ready;
      } catch (error) {
        if (!_current(generation, session, token)) return;
        if (error is AnimalAuthenticationRequired ||
            (error is ApiException && error.isUnauthorized)) {
          setSession(null);
          return;
        } else {
          // A failed refresh must not erase the last confirmed PATCH snapshot.
          phase = AnimalListPhase.error;
        }
      } finally {
        if (_current(generation, session, token)) {
          _pending = null;
          _token = null;
          notifyListeners();
        } else if (!_disposed && generation == _generation) {
          _pending = null;
          _token = null;
          notifyListeners();
        }
      }
    });
    _pending = future;
    notifyListeners();
    return future;
  }

  bool _current(int generation, Object? session, CancelToken token) =>
      !_disposed &&
      generation == _generation &&
      identical(session, _session) &&
      !token.isCancelled;

  Future<void> registrationCreated(int id, {required Object? session}) {
    if (session == null || !identical(session, _session)) return Future.value();
    return load(refresh: true, selectCreatedId: id);
  }

  @override
  void dispose() {
    _disposed = true;
    _invalidate();
    super.dispose();
  }
}
