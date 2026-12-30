import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import '../../../core/network/api_exception.dart';
import '../../pets/presentation/animal_list_controller.dart';
import '../data/enclosure_repository.dart';
import '../domain/enclosure_summary.dart';

enum EnclosureListPhase { signedOut, idle, loading, ready, error, forbidden }

/// App-owned list, bound to the same opaque session identity as the animals.
class EnclosureListController extends ChangeNotifier {
  EnclosureListController(this.repository, this.animals)
    : _session = animals.sessionIdentity {
    phase = _session == null
        ? EnclosureListPhase.signedOut
        : EnclosureListPhase.idle;
    animals.addListener(_sessionChanged);
  }
  final EnclosureRepository repository;
  final AnimalListController animals;
  Object? _session;
  Object? get sessionIdentity => _session;
  late EnclosureListPhase phase;
  List<EnclosureSummary> _items = const [];
  List<EnclosureSummary> get items => _items;
  int? selectedId;
  int _generation = 0, _consumers = 0;
  bool _disposed = false;
  CancelToken? _token;
  Future<void>? _pending;

  void _invalidate() {
    _generation++;
    _token?.cancel('Enclosure list superseded.');
    _token = null;
    _pending = null;
  }

  void _sessionChanged() {
    if (_disposed || identical(_session, animals.sessionIdentity)) return;
    _invalidate();
    _session = animals.sessionIdentity;
    _items = const [];
    selectedId = null;
    phase = _session == null
        ? EnclosureListPhase.signedOut
        : EnclosureListPhase.idle;
    notifyListeners();
  }

  void retain() => _consumers++;
  void release() {
    if (_consumers > 0) _consumers--;
    if (_consumers == 0 && phase == EnclosureListPhase.loading) {
      _invalidate();
      phase = _session == null
          ? EnclosureListPhase.signedOut
          : EnclosureListPhase.idle;
    }
  }

  bool select(int id) {
    if (!repository.canRead ||
        _session == null ||
        phase != EnclosureListPhase.ready ||
        !_items.any((e) => e.id == id)) {
      return false;
    }
    selectedId = id;
    notifyListeners();
    return true;
  }

  Future<void> ensureLoaded() =>
      phase == EnclosureListPhase.idle ? load() : Future.value();
  Future<void> load({bool refresh = false}) {
    if (_disposed) return Future.value();
    if (!repository.canRead || _session == null) {
      _invalidate();
      _items = const [];
      selectedId = null;
      phase = EnclosureListPhase.signedOut;
      notifyListeners();
      return Future.value();
    }
    if (_pending != null && !refresh) return _pending!;
    _invalidate();
    final generation = _generation, session = _session;
    final token = CancelToken();
    _token = token;
    phase = EnclosureListPhase.loading;
    // Install before notification: listeners may reenter load synchronously.
    final future = Future<void>.microtask(() async {
      if (_disposed || generation != _generation || token.isCancelled) return;
      await _read(generation, session!, token);
    });
    _pending = future;
    notifyListeners();
    return future;
  }

  Future<void> _read(int generation, Object session, CancelToken token) async {
    try {
      final values = await repository.load(cancelToken: token);
      if (_disposed ||
          generation != _generation ||
          !identical(session, _session)) {
        return;
      }
      if (!repository.canRead) {
        _items = const [];
        selectedId = null;
        phase = EnclosureListPhase.signedOut;
      } else {
        _items = List.unmodifiable(values);
        if (!_items.any((e) => e.id == selectedId)) selectedId = null;
        phase = EnclosureListPhase.ready;
      }
    } catch (error) {
      if (_disposed || generation != _generation) return;
      // Never retain an old account's selectable data on a failed read.
      _items = const [];
      selectedId = null;
      if (!repository.canRead ||
          error is EnclosureAuthenticationRequired ||
          (error is ApiException && error.isUnauthorized)) {
        animals.setSession(null);
        phase = EnclosureListPhase.signedOut;
      } else {
        phase = error is ApiException && error.statusCode == 403
            ? EnclosureListPhase.forbidden
            : EnclosureListPhase.error;
      }
    } finally {
      if (!_disposed && generation == _generation) {
        _token = null;
        _pending = null;
        notifyListeners();
      }
    }
  }

  @override
  void dispose() {
    _disposed = true;
    _invalidate();
    animals.removeListener(_sessionChanged);
    super.dispose();
  }
}
