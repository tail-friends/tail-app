import 'dart:async';
import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import '../../../core/network/api_exception.dart';
import '../data/animal_repository.dart';
import '../domain/animal_detail.dart';
import 'animal_list_controller.dart';

enum AnimalDetailPhase {
  idle,
  signedOut,
  loading,
  ready,
  forbidden,
  notFound,
  error,
}

/// Screen-owned detail data, separate from the app-owned list summary.
class AnimalDetailController extends ChangeNotifier {
  AnimalDetailController(this.repository, this.list)
    : _session = list.sessionIdentity,
      _mutationRevision = list.mutationRevision {
    list.addListener(_sessionChanged);
  }
  final AnimalRepository repository;
  final AnimalListController list;
  Object? _session;
  int _mutationRevision;
  AnimalDetailPhase phase = AnimalDetailPhase.idle;
  AnimalDetail? data;
  int? animalId;
  int _generation = 0;
  bool _disposed = false;
  CancelToken? _token;
  Future<void>? _pending;

  void _cancel() {
    _generation++;
    _token?.cancel('Animal detail request invalidated.');
    _token = null;
    _pending = null;
  }

  void _sessionChanged() {
    if (identical(_session, list.sessionIdentity)) {
      if (animalId != null && list.isRemoved(animalId!)) {
        _cancel();
        data = null;
        phase = AnimalDetailPhase.notFound;
        notifyListeners();
        return;
      }
      if (_mutationRevision != list.mutationRevision) {
        _mutationRevision = list.mutationRevision;
        if (animalId != null &&
            (list.lastHomeChangedId == animalId ||
                list.lastCoolingChangedId == animalId)) {
          _cancel();
          if (list.lastCoolingChangedId == animalId) {
            data = null;
            phase = AnimalDetailPhase.loading;
          }
          final generation = _generation, id = animalId!;
          final session = _session;
          scheduleMicrotask(() {
            if (!_disposed &&
                generation == _generation &&
                identical(session, list.sessionIdentity) &&
                !list.isRemoved(id)) {
              unawaited(load(id, refresh: true));
            }
          });
          notifyListeners();
          return;
        }
        final value = list.lastUpdatedDetail;
        if (value?.id == animalId) {
          _cancel();
          data = value;
          phase = AnimalDetailPhase.ready;
          notifyListeners();
        }
      }
      return;
    }
    _cancel();
    _session = list.sessionIdentity;
    data = null;
    animalId = null;
    phase = _session == null
        ? AnimalDetailPhase.signedOut
        : AnimalDetailPhase.idle;
    notifyListeners();
  }

  /// Future mutation callers can invalidate, refresh the list and reload by ID.
  void invalidate() {
    _cancel();
    data = null;
    phase = _session == null
        ? AnimalDetailPhase.signedOut
        : AnimalDetailPhase.idle;
    notifyListeners();
  }

  Future<void> load(int id, {bool refresh = false}) {
    if (id <= 0) throw ArgumentError('A server animal ID is required.');
    if (_disposed) return Future.value();
    if (list.isRemoved(id)) {
      _cancel();
      animalId = id;
      data = null;
      phase = AnimalDetailPhase.notFound;
      notifyListeners();
      return Future.value();
    }
    if (list.sessionIdentity != null && !repository.canRead) {
      list.setSession(null);
    }
    if (list.sessionIdentity == null || !repository.canRead) {
      _cancel();
      data = null;
      animalId = null;
      phase = AnimalDetailPhase.signedOut;
      notifyListeners();
      return Future.value();
    }
    if (animalId == id && !refresh) {
      if (_pending != null) return _pending!;
      if (phase == AnimalDetailPhase.ready) return Future.value();
    }
    _cancel();
    _session = list.sessionIdentity;
    final session = _session, generation = _generation;
    final token = CancelToken();
    _token = token;
    animalId = id;
    data = null;
    phase = AnimalDetailPhase.loading;
    bool current() =>
        !_disposed &&
        generation == _generation &&
        !token.isCancelled &&
        identical(session, list.sessionIdentity);
    final future = Future<void>.microtask(() async {
      try {
        if (!current()) return;
        final value = await repository.detail(id, cancelToken: token);
        if (!current()) return;
        if (!repository.canRead) {
          list.setSession(null);
          return;
        }
        if (value.id != id) {
          throw const ApiException(ApiFailureKind.invalidResponse);
        }
        data = value;
        list.observedDetail(value, session: session!);
        phase = AnimalDetailPhase.ready;
      } catch (error) {
        if (!current()) return;
        data = null;
        if (error is AnimalAuthenticationRequired ||
            (error is ApiException && error.isUnauthorized)) {
          list.setSession(null);
          return;
        }
        phase = switch (error) {
          ApiException(statusCode: 403) => AnimalDetailPhase.forbidden,
          ApiException(statusCode: 404) => AnimalDetailPhase.notFound,
          _ => AnimalDetailPhase.error,
        };
      } finally {
        if (current()) {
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

  @override
  void dispose() {
    _disposed = true;
    list.removeListener(_sessionChanged);
    _cancel();
    super.dispose();
  }
}
