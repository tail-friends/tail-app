import 'dart:async';
import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import '../../../core/network/api_exception.dart';
import '../data/animal_repository.dart';
import '../data/animal_update_request.dart';
import '../domain/animal_detail.dart';
import 'animal_list_controller.dart';

enum AnimalUpdatePhase {
  editing,
  saving,
  saved,
  invalid,
  forbidden,
  notFound,
  uncertain,
  checking,
  reviewed,
  signedOut,
}

/// One edit intent. Unknown write results require a GET and explicit review.
class AnimalUpdateController extends ChangeNotifier {
  AnimalUpdateController(this.repository, this.list, this.original)
    : _session = list.sessionIdentity {
    list.addListener(_sessionChanged);
  }
  final AnimalRepository repository;
  final AnimalListController list;
  AnimalDetail original;
  final Object? _session;
  AnimalUpdatePhase phase = AnimalUpdatePhase.editing;
  AnimalDetail? result, checked;
  bool attempted = false, _disposed = false;
  int _generation = 0;
  CancelToken? _token;
  bool get busy =>
      phase == AnimalUpdatePhase.saving || phase == AnimalUpdatePhase.checking;
  bool get canSubmit =>
      !list.isRemoved(original.id) &&
      !busy &&
      phase != AnimalUpdatePhase.uncertain &&
      phase != AnimalUpdatePhase.reviewed &&
      phase != AnimalUpdatePhase.signedOut &&
      phase != AnimalUpdatePhase.notFound &&
      phase != AnimalUpdatePhase.forbidden &&
      phase != AnimalUpdatePhase.saved;
  bool get _active =>
      !_disposed &&
      _session != null &&
      identical(_session, list.sessionIdentity) &&
      repository.canUpdate;
  void _sessionChanged() {
    if (_disposed) return;
    if (identical(_session, list.sessionIdentity)) {
      if (list.isRemoved(original.id)) {
        _generation++;
        _token?.cancel('Animal no longer accessible.');
        result = checked = null;
        phase = AnimalUpdatePhase.notFound;
        notifyListeners();
      }
      return;
    }
    _generation++;
    _token?.cancel('Edit session changed.');
    result = checked = null;
    phase = AnimalUpdatePhase.signedOut;
    notifyListeners();
  }

  void _signedOut() {
    if (list.sessionIdentity != null) list.setSession(null);
    phase = AnimalUpdatePhase.signedOut;
    result = checked = null;
  }

  Future<void> save(AnimalUpdateRequest request) async {
    if (!canSubmit || request.isEmpty || _disposed) return;
    if (!_active) {
      _signedOut();
      notifyListeners();
      return;
    }
    final generation = ++_generation;
    final token = CancelToken();
    _token = token;
    attempted = true;
    phase = AnimalUpdatePhase.saving;
    notifyListeners();
    try {
      final value = await repository.update(
        original.id,
        request,
        cancelToken: token,
      );
      if (_disposed || generation != _generation) return;
      if (!_active) {
        _signedOut();
        return;
      }
      if (value.id != original.id) {
        throw const ApiException(ApiFailureKind.invalidResponse);
      }
      result = value;
      phase = AnimalUpdatePhase.saved;
      list.updated(value, session: _session!);
      // The list owns this refresh; leaving the edit form does not cancel it.
      // Its generation discards GETs started before the PATCH response.
      unawaited(list.load(refresh: true));
    } catch (error) {
      if (_disposed || generation != _generation) return;
      if (!_active ||
          error is AnimalAuthenticationRequired ||
          (error is ApiException && error.isUnauthorized)) {
        _signedOut();
      } else {
        phase = switch (error) {
          ApiException(statusCode: 400) => AnimalUpdatePhase.invalid,
          ApiException(statusCode: 403) => AnimalUpdatePhase.forbidden,
          ApiException(statusCode: 404) => AnimalUpdatePhase.notFound,
          // A transport/5xx/malformed response can follow a committed write.
          _ => AnimalUpdatePhase.uncertain,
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
    if (_disposed || phase != AnimalUpdatePhase.uncertain) return;
    if (!_active) {
      _signedOut();
      notifyListeners();
      return;
    }
    final generation = ++_generation;
    final token = CancelToken();
    _token = token;
    phase = AnimalUpdatePhase.checking;
    notifyListeners();
    try {
      final value = await repository.detail(original.id, cancelToken: token);
      if (_disposed || generation != _generation) return;
      if (!_active) {
        _signedOut();
        return;
      }
      if (value.id != original.id) {
        throw const FormatException('Wrong animal ID.');
      }
      checked = value;
      list.updated(value, session: _session!);
      unawaited(list.load(refresh: true));
      phase = AnimalUpdatePhase.reviewed;
    } catch (error) {
      if (_disposed || generation != _generation) return;
      if (!_active ||
          error is AnimalAuthenticationRequired ||
          (error is ApiException && error.isUnauthorized)) {
        _signedOut();
      } else {
        phase = switch (error) {
          ApiException(statusCode: 403) => AnimalUpdatePhase.forbidden,
          ApiException(statusCode: 404) => AnimalUpdatePhase.notFound,
          _ => AnimalUpdatePhase.uncertain,
        };
      }
    } finally {
      if (!_disposed && generation == _generation) {
        _token = null;
        notifyListeners();
      }
    }
  }

  /// UI displays the fetched values first; user chooses whether to keep editing.
  void acceptChecked() {
    if (!_active || phase != AnimalUpdatePhase.reviewed || checked == null) {
      return;
    }
    original = checked!;
    checked = null;
    phase = AnimalUpdatePhase.editing;
    notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    _generation++;
    _token?.cancel('Edit form disposed; write result may be unknown.');
    list.removeListener(_sessionChanged);
    super.dispose();
  }
}
