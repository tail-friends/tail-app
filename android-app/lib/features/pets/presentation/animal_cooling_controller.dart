import 'dart:async';
import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import '../../../core/network/api_exception.dart';
import '../data/animal_cooling_dto.dart';
import '../data/animal_repository.dart';
import '../domain/animal_detail.dart';
import 'animal_list_controller.dart';

enum AnimalCoolingPhase {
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

class AnimalCoolingController extends ChangeNotifier {
  AnimalCoolingController(this.repository, this.list, this.detail)
    : _session = list.sessionIdentity {
    _fromDetail();
    list.addListener(_scopeChanged);
  }
  final AnimalRepository repository;
  final AnimalListController list;
  AnimalDetail detail;
  final Object? _session;
  AnimalCoolingPhase phase = AnimalCoolingPhase.editing;
  bool enabled = false;
  String? startDate, endDate;
  bool _disposed = false;
  int _generation = 0;
  CancelToken? _token;
  bool get busy =>
      phase == AnimalCoolingPhase.saving ||
      phase == AnimalCoolingPhase.checking;
  bool get _active =>
      !_disposed &&
      _session != null &&
      identical(_session, list.sessionIdentity) &&
      repository.canChangeCooling &&
      !list.isRemoved(detail.id);
  bool get canEdit =>
      _active &&
      (phase == AnimalCoolingPhase.editing ||
          phase == AnimalCoolingPhase.invalid);
  bool get canSave {
    if (!canEdit || (enabled && startDate == null)) return false;
    try {
      final v = request;
      return v.startDate != detail.cooling?.startDate ||
          v.endDate != detail.cooling?.endDate;
    } catch (_) {
      return false;
    }
  }

  AnimalCoolingRequest get request => AnimalCoolingRequest(
    startDate: enabled ? startDate : null,
    endDate: enabled ? endDate : null,
  );
  void _fromDetail() {
    enabled = detail.cooling != null;
    startDate = detail.cooling?.startDate;
    endDate = detail.cooling?.endDate;
  }

  void setEnabled(bool value) {
    if (!canEdit) return;
    enabled = value;
    phase = AnimalCoolingPhase.editing;
    notifyListeners();
  }

  void setDate({required bool start, String? value}) {
    if (!canEdit || !enabled) return;
    if (value != null) coolingDate(value);
    if (start) {
      startDate = value;
    } else {
      endDate = value;
    }
    phase = AnimalCoolingPhase.editing;
    notifyListeners();
  }

  void _scopeChanged() {
    if (_disposed ||
        (identical(_session, list.sessionIdentity) &&
            !list.isRemoved(detail.id))) {
      return;
    }
    _generation++;
    _token?.cancel('Cooling session/animal changed.');
    startDate = endDate = null;
    enabled = false;
    phase = list.isRemoved(detail.id)
        ? AnimalCoolingPhase.notFound
        : AnimalCoolingPhase.signedOut;
    notifyListeners();
  }

  void _signedOut() {
    if (list.sessionIdentity != null) list.setSession(null);
    startDate = endDate = null;
    enabled = false;
    phase = AnimalCoolingPhase.signedOut;
  }

  Future<void> save() async {
    if (_disposed || busy) return;
    if (!_active) {
      _signedOut();
      notifyListeners();
      return;
    }
    if (!canSave) return;
    final sent = request, generation = ++_generation;
    final token = CancelToken();
    _token = token;
    phase = AnimalCoolingPhase.saving;
    notifyListeners();
    try {
      final value = await repository.changeCooling(
        detail.id,
        sent,
        cancelToken: token,
      );
      if (_disposed || generation != _generation) return;
      if (!_active) {
        _signedOut();
        return;
      }
      if (value?.startDate != sent.startDate ||
          value?.endDate != sent.endDate) {
        throw const ApiException(ApiFailureKind.invalidResponse);
      }
      phase = AnimalCoolingPhase.saved;
      list.coolingChanged(detail.id, session: _session!);
      unawaited(list.load(refresh: true));
    } catch (error) {
      if (_disposed || generation != _generation) return;
      _failure(error);
    } finally {
      if (!_disposed && generation == _generation) {
        _token = null;
        notifyListeners();
      }
    }
  }

  void _failure(Object error) {
    if (!_active ||
        error is AnimalAuthenticationRequired ||
        (error is ApiException && error.isUnauthorized)) {
      _signedOut();
      return;
    }
    if (phase == AnimalCoolingPhase.checking &&
        error is ApiException &&
        error.statusCode == 400) {
      phase = AnimalCoolingPhase.uncertain;
      return;
    }
    phase = switch (error) {
      ApiException(statusCode: 400) => AnimalCoolingPhase.invalid,
      ApiException(statusCode: 403) => AnimalCoolingPhase.forbidden,
      ApiException(statusCode: 404) => AnimalCoolingPhase.notFound,
      _ => AnimalCoolingPhase.uncertain,
    };
  }

  Future<void> recheck() async {
    if (_disposed ||
        phase != AnimalCoolingPhase.uncertain ||
        !repository.canRead) {
      return;
    }
    if (!_active) {
      _signedOut();
      notifyListeners();
      return;
    }
    final generation = ++_generation,
        revision = list.mutationRevision,
        reads = list.readGeneration;
    final token = CancelToken();
    _token = token;
    phase = AnimalCoolingPhase.checking;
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
        phase = AnimalCoolingPhase.uncertain;
        return;
      }
      detail = value;
      list.updated(value, session: _session!);
      phase = AnimalCoolingPhase.reviewed;
    } catch (error) {
      if (_disposed || generation != _generation) return;
      _failure(error);
    } finally {
      if (!_disposed && generation == _generation) {
        _token = null;
        notifyListeners();
      }
    }
  }

  void acceptChecked() {
    if (!_active || phase != AnimalCoolingPhase.reviewed) return;
    _fromDetail();
    phase = AnimalCoolingPhase.editing;
    notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    _generation++;
    _token?.cancel('Cooling screen closed; write outcome may be unknown.');
    list.removeListener(_scopeChanged);
    super.dispose();
  }
}
