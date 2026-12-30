import 'dart:async';
import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import '../../../core/network/api_exception.dart';
import '../data/animal_repository.dart';
import '../data/animal_home_dto.dart';
import '../domain/animal_detail.dart';
import '../domain/animal_home_selection.dart';
import 'animal_list_controller.dart';
import '../../habitat/domain/enclosure_summary.dart';
import '../../habitat/presentation/enclosure_list_controller.dart';

enum AnimalHomePhase {
  editing,
  saving,
  saved,
  invalid,
  forbidden,
  notFound,
  uncertain,
  checking,
  reviewed,
  unobservable,
  signedOut,
}

class AnimalHomeController extends ChangeNotifier {
  AnimalHomeController(this.repository, this.list, this.detail)
    : _session = list.sessionIdentity {
    selected = current;
    list.addListener(_scopeChanged);
  }
  final AnimalRepository repository;
  final AnimalListController list;
  AnimalDetail detail;
  final Object? _session;
  AnimalHomePhase phase = AnimalHomePhase.editing;
  AnimalHomeSelection? selected, checked;
  AnimalHomeSelection? get current =>
      list.homeOf(detail.id) ?? AnimalHomeSelection.fromDetail(detail);
  bool _disposed = false;
  int _generation = 0;
  CancelToken? _token;
  bool get busy =>
      phase == AnimalHomePhase.saving || phase == AnimalHomePhase.checking;
  bool get canEdit =>
      !list.isRemoved(detail.id) &&
      (phase == AnimalHomePhase.editing || phase == AnimalHomePhase.invalid);
  bool get canSave => canEdit && selected != null && selected != current;
  bool get canRecheck =>
      phase == AnimalHomePhase.uncertain ||
      phase == AnimalHomePhase.unobservable;
  bool get _active =>
      !_disposed &&
      _session != null &&
      identical(_session, list.sessionIdentity) &&
      repository.canChangeHome;

  void choose(AnimalHome home) {
    if (!canEdit || !_active) return;
    selected = AnimalHomeSelection.builtIn(home);
    notifyListeners();
  }

  /// Accept only an enclosure returned by this session's current catalogue.
  void chooseEnclosure(
    EnclosureSummary enclosure,
    EnclosureListController catalog,
  ) {
    if (!canEdit ||
        !_active ||
        !identical(catalog.animals, list) ||
        !identical(catalog.sessionIdentity, _session) ||
        !catalog.repository.canRead ||
        catalog.phase != EnclosureListPhase.ready ||
        !catalog.items.any((item) => identical(item, enclosure))) {
      return;
    }
    selected = enclosure.selection;
    notifyListeners();
  }

  void _scopeChanged() {
    if (_disposed) return;
    if (identical(_session, list.sessionIdentity) &&
        !list.isRemoved(detail.id)) {
      return;
    }
    _generation++;
    _token?.cancel('Home setting session or animal changed.');
    selected = checked = null;
    phase = list.isRemoved(detail.id)
        ? AnimalHomePhase.notFound
        : AnimalHomePhase.signedOut;
    notifyListeners();
  }

  void _signedOut() {
    if (list.sessionIdentity != null) list.setSession(null);
    selected = checked = null;
    phase = AnimalHomePhase.signedOut;
  }

  Future<void> save() async {
    if (_disposed || !canSave) return;
    if (!_active) {
      _signedOut();
      notifyListeners();
      return;
    }
    final generation = ++_generation;
    final token = CancelToken();
    _token = token;
    final choice = selected!;
    phase = AnimalHomePhase.saving;
    notifyListeners();
    try {
      final value = await repository.changeHome(
        detail.id,
        AnimalHomeRequest.selection(choice),
        cancelToken: token,
      );
      if (_disposed || generation != _generation) return;
      if (!_active) {
        _signedOut();
        return;
      }
      if ((choice.home != null && value != choice) ||
          (value.enclosureId != null &&
              value.enclosureId != choice.enclosureId)) {
        throw const ApiException(ApiFailureKind.invalidResponse);
      }
      phase = AnimalHomePhase.saved;
      list.homeChanged(detail.id, value, session: _session!);
      unawaited(list.load(refresh: true));
    } catch (error) {
      if (_disposed || generation != _generation) return;
      if (!_active ||
          error is AnimalAuthenticationRequired ||
          (error is ApiException && error.isUnauthorized)) {
        _signedOut();
      } else {
        phase = switch (error) {
          ApiException(statusCode: 400) => AnimalHomePhase.invalid,
          ApiException(statusCode: 403) => AnimalHomePhase.forbidden,
          ApiException(statusCode: 404) => AnimalHomePhase.notFound,
          _ => AnimalHomePhase.uncertain,
        };
      }
    } finally {
      if (!_disposed && generation == _generation) {
        _token = null;
        notifyListeners();
      }
    }
  }

  Future<void> recheck() async {
    if (_disposed || !canRecheck) return;
    if (!_active || !repository.canRead) {
      _signedOut();
      notifyListeners();
      return;
    }
    final generation = ++_generation,
        revision = list.mutationRevision,
        reads = list.readGeneration;
    final token = CancelToken();
    _token = token;
    phase = AnimalHomePhase.checking;
    notifyListeners();
    try {
      final value = await repository.detail(detail.id, cancelToken: token);
      if (_disposed || generation != _generation) return;
      if (!_active || !repository.canRead) {
        _signedOut();
        return;
      }
      if (value.id != detail.id) {
        throw const ApiException(ApiFailureKind.invalidResponse);
      }
      if (revision != list.mutationRevision || reads != list.readGeneration) {
        phase = AnimalHomePhase.uncertain;
        return;
      }
      if (value.character == null) {
        phase = AnimalHomePhase.unobservable;
        return; // GET cannot reveal current home without a saved character.
      }
      checked = AnimalHomeSelection.fromDetail(value);
      detail = value;
      list.updated(value, session: _session!);
      phase = AnimalHomePhase.reviewed;
    } catch (error) {
      if (_disposed || generation != _generation) return;
      if (!_active ||
          error is AnimalAuthenticationRequired ||
          (error is ApiException && error.isUnauthorized)) {
        _signedOut();
      } else {
        phase = switch (error) {
          ApiException(statusCode: 403) => AnimalHomePhase.forbidden,
          ApiException(statusCode: 404) => AnimalHomePhase.notFound,
          _ => AnimalHomePhase.uncertain,
        };
      }
    } finally {
      if (!_disposed && generation == _generation) {
        _token = null;
        notifyListeners();
      }
    }
  }

  void acceptChecked() {
    if (!_active || phase != AnimalHomePhase.reviewed) return;
    selected = checked;
    phase = AnimalHomePhase.editing;
    notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    _generation++;
    _token?.cancel(
      'Home setting screen disposed; write result may be unknown.',
    );
    list.removeListener(_scopeChanged);
    super.dispose();
  }
}
