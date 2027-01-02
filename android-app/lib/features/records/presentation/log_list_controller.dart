import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';

import '../../../core/network/api_exception.dart';
import '../data/log_list_response.dart';
import '../data/log_repository.dart';

enum LogListPhase {
  signedOut,
  idle,
  loading,
  ready,
  error,
  loadingMore,
  moreError,
}

/// Owns one animal/filter query and drops responses from prior sessions/queries.
class LogListController extends ChangeNotifier {
  LogListController(this.repository);

  final LogRepository repository;
  Object? _session;
  int? _animalId;
  LogRecordType? _type;
  int _generation = 0;
  CancelToken? _token;
  Future<void>? _initialRequest;
  Future<void>? _moreRequest;
  bool _disposed = false;

  LogListPhase phase = LogListPhase.signedOut;
  List<LogRecord> logs = const [];
  int? nextCursor;
  ApiException? error;
  ApiException? moreError;
  int? get animalId => _animalId;
  LogRecordType? get type => _type;
  bool get hasMore => nextCursor != null;

  void setSession(Object? identity) {
    if (identical(identity, _session)) return;
    _invalidate();
    _session = identity;
    logs = const [];
    nextCursor = null;
    error = null;
    moreError = null;
    phase = identity == null ? LogListPhase.signedOut : LogListPhase.idle;
    _emit();
  }

  Future<void> setQuery({required int animalId, LogRecordType? type}) {
    if (animalId <= 0) throw ArgumentError('A server animal ID is required.');
    if (_animalId == animalId && _type == type) {
      return phase == LogListPhase.idle ? load() : Future.value();
    }
    _animalId = animalId;
    _type = type;
    logs = const [];
    nextCursor = null;
    error = null;
    moreError = null;
    _invalidate();
    phase = _session == null || !repository.canRead
        ? LogListPhase.signedOut
        : LogListPhase.idle;
    _emit();
    return load();
  }

  Future<void> load({bool refresh = false}) {
    if (_disposed) return Future.value();
    final animalId = _animalId;
    final type = _type;
    final session = _session;
    if (animalId == null || session == null || !repository.canRead) {
      _invalidate();
      logs = const [];
      nextCursor = null;
      phase = LogListPhase.signedOut;
      _emit();
      return Future.value();
    }
    if (_initialRequest != null && !refresh) return _initialRequest!;
    _invalidate();
    final generation = _generation;
    final token = CancelToken();
    _token = token;
    phase = LogListPhase.loading;
    error = null;
    moreError = null;
    if (refresh) {
      logs = const [];
      nextCursor = null;
    }
    final future = Future<void>.microtask(() async {
      try {
        final page = await repository.loadLogs(
          animalId: animalId,
          type: type,
          cancelToken: token,
        );
        if (!_current(generation, session, animalId, token)) return;
        logs = page.logs;
        nextCursor = page.nextCursor;
        phase = LogListPhase.ready;
      } catch (value) {
        if (!_current(generation, session, animalId, token)) return;
        if (value is LogAuthenticationRequired ||
            (value is ApiException && value.isUnauthorized)) {
          setSession(null);
          return;
        }
        error = value is ApiException
            ? value
            : const ApiException(ApiFailureKind.unknown);
        phase = LogListPhase.error;
      } finally {
        if (_current(generation, session, animalId, token)) {
          _token = null;
          _initialRequest = null;
          _emit();
        }
      }
    });
    _initialRequest = future;
    _emit();
    return future;
  }

  Future<void> loadMore() {
    if (_disposed ||
        phase != LogListPhase.ready && phase != LogListPhase.moreError ||
        _moreRequest != null) {
      return _moreRequest ?? Future.value();
    }
    final animalId = _animalId;
    final type = _type;
    final cursor = nextCursor;
    final session = _session;
    if (animalId == null || cursor == null || session == null) {
      return Future.value();
    }
    if (!repository.canRead) {
      setSession(null);
      return Future.value();
    }
    final generation = _generation;
    final token = CancelToken();
    _token = token;
    phase = LogListPhase.loadingMore;
    moreError = null;
    final future = Future<void>.microtask(() async {
      try {
        final page = await repository.loadLogs(
          animalId: animalId,
          type: type,
          cursor: cursor,
          cancelToken: token,
        );
        if (!_current(generation, session, animalId, token)) return;
        final known = logs.map((item) => item.id).toSet();
        logs = List.unmodifiable([
          ...logs,
          ...page.logs.where((item) => !known.contains(item.id)),
        ]);
        // A server repeating its cursor would otherwise let a user loop forever.
        nextCursor = page.nextCursor == cursor ? null : page.nextCursor;
        phase = LogListPhase.ready;
      } catch (value) {
        if (!_current(generation, session, animalId, token)) return;
        if (value is LogAuthenticationRequired ||
            (value is ApiException && value.isUnauthorized)) {
          setSession(null);
          return;
        }
        moreError = value is ApiException
            ? value
            : const ApiException(ApiFailureKind.unknown);
        phase = LogListPhase.moreError;
      } finally {
        if (_current(generation, session, animalId, token)) {
          _token = null;
          _moreRequest = null;
          _emit();
        }
      }
    });
    _moreRequest = future;
    _emit();
    return future;
  }

  void _invalidate() {
    _generation++;
    _token?.cancel('Log list query superseded.');
    _token = null;
    _initialRequest = null;
    _moreRequest = null;
  }

  bool _current(
    int generation,
    Object session,
    int animalId,
    CancelToken token,
  ) =>
      !_disposed &&
      generation == _generation &&
      identical(session, _session) &&
      animalId == _animalId &&
      !token.isCancelled;

  void _emit() {
    if (!_disposed) notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    _invalidate();
    super.dispose();
  }
}
