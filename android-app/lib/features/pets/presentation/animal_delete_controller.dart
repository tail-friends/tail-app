import 'dart:async';
import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import '../../../core/network/api_exception.dart';
import '../data/animal_repository.dart';
import '../domain/animal_detail.dart';
import 'animal_list_controller.dart';

enum AnimalDeletePhase {
  confirming,
  deleting,
  deleted,
  uncertain,
  checking,
  present,
  absent,
  forbidden,
  unavailable,
  failed,
  signedOut,
}

/// A deletion intent is confirmed only by 204. Readback absence is distinct.
class AnimalDeleteController extends ChangeNotifier {
  AnimalDeleteController(this.repository, this.list, this.detail)
    : _session = list.sessionIdentity {
    list.addListener(_sessionChanged);
  }
  final AnimalRepository repository;
  final AnimalListController list;
  final AnimalDetail detail;
  final Object? _session;
  AnimalDeletePhase phase = AnimalDeletePhase.confirming;
  bool attempted = false, _disposed = false;
  int _generation = 0;
  CancelToken? _token;
  bool get busy =>
      phase == AnimalDeletePhase.deleting ||
      phase == AnimalDeletePhase.checking;
  bool get canConfirm =>
      !list.isRemoved(detail.id) &&
      (phase == AnimalDeletePhase.confirming ||
          phase == AnimalDeletePhase.failed);
  bool get canRecheck =>
      phase == AnimalDeletePhase.uncertain ||
      phase == AnimalDeletePhase.unavailable ||
      phase == AnimalDeletePhase.forbidden;
  bool get _active =>
      !_disposed &&
      _session != null &&
      identical(_session, list.sessionIdentity) &&
      repository.canDelete;

  void _sessionChanged() {
    if (_disposed) return;
    if (identical(_session, list.sessionIdentity)) {
      if (!list.isRemoved(detail.id) ||
          phase == AnimalDeletePhase.deleted ||
          phase == AnimalDeletePhase.absent) {
        return;
      }
      phase = AnimalDeletePhase.absent;
    } else {
      phase = AnimalDeletePhase.signedOut;
    }
    _generation++;
    _token?.cancel(
      'Delete intent no longer belongs to an accessible animal/session.',
    );
    notifyListeners();
  }

  void _signedOut() {
    if (list.sessionIdentity != null) list.setSession(null);
    phase = AnimalDeletePhase.signedOut;
  }

  Future<void> confirm() async {
    if (_disposed || !canConfirm) return;
    if (!_active) {
      _signedOut();
      notifyListeners();
      return;
    }
    final generation = ++_generation;
    final token = CancelToken();
    _token = token;
    attempted = true;
    phase = AnimalDeletePhase.deleting;
    notifyListeners();
    try {
      await repository.delete(detail.id, cancelToken: token);
      if (_disposed || generation != _generation) return;
      if (!_active) {
        _signedOut();
        return;
      }
      phase = AnimalDeletePhase.deleted;
      list.removed(detail.id, session: _session!);
      unawaited(list.load(refresh: true));
    } catch (error) {
      if (_disposed || generation != _generation) return;
      if (!_active ||
          error is AnimalAuthenticationRequired ||
          (error is ApiException && error.isUnauthorized)) {
        _signedOut();
      } else {
        phase = switch (error) {
          ApiException(statusCode: 400) => AnimalDeletePhase.failed,
          ApiException(statusCode: 403) => AnimalDeletePhase.forbidden,
          ApiException(statusCode: 404) => AnimalDeletePhase.unavailable,
          _ => AnimalDeletePhase.uncertain,
        };
      }
    } finally {
      if (!_disposed && generation == _generation) {
        _token = null;
        notifyListeners();
      }
    }
  }

  /// Full, non-paginated AnimalListResponse is the current backend contract.
  /// Absence confirms only that this account can no longer list the animal.
  Future<void> recheck() async {
    if (_disposed || !canRecheck) return;
    if (!_active || !repository.canRead) {
      _signedOut();
      notifyListeners();
      return;
    }
    final generation = ++_generation, revision = list.mutationRevision;
    final readGeneration = list.readGeneration;
    final token = CancelToken();
    _token = token;
    phase = AnimalDeletePhase.checking;
    notifyListeners();
    try {
      final values = await repository.load(cancelToken: token);
      if (_disposed || generation != _generation) return;
      if (!_active || !repository.canRead) {
        _signedOut();
        return;
      }
      if (revision != list.mutationRevision ||
          readGeneration != list.readGeneration) {
        phase = AnimalDeletePhase.uncertain;
        return;
      }
      if (values.any((a) => a.id == detail.id)) {
        list.reconciled(
          values,
          session: _session!,
          revision: revision,
          readGeneration: readGeneration,
        );
        phase = AnimalDeletePhase.present;
      } else {
        phase = AnimalDeletePhase.absent;
        list.removed(detail.id, session: _session!, freshList: values);
      }
    } catch (error) {
      if (_disposed || generation != _generation) return;
      if (!_active ||
          error is AnimalAuthenticationRequired ||
          (error is ApiException && error.isUnauthorized)) {
        _signedOut();
      } else {
        // A failed read never proves deletion, including a GET 404.
        phase = AnimalDeletePhase.uncertain;
      }
    } finally {
      if (!_disposed && generation == _generation) {
        _token = null;
        notifyListeners();
      }
    }
  }

  void reviewAgain() {
    if (_active && phase == AnimalDeletePhase.present) {
      phase = AnimalDeletePhase.confirming;
      notifyListeners();
    }
  }

  @override
  void dispose() {
    _disposed = true;
    _generation++;
    _token?.cancel('Delete screen disposed; server result may be unknown.');
    list.removeListener(_sessionChanged);
    super.dispose();
  }
}
