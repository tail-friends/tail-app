import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import '../../../core/network/api_exception.dart';
import '../data/log_repository.dart';

enum RecordDeleteOutcome { success, failed, uncertain, expired, ignored }

/// A timeout is never automatically retried as a second DELETE.
class RecordDeleteController extends ChangeNotifier {
  RecordDeleteController(this.repository);
  final LogRepository repository;
  Object? _session;
  CancelToken? _token;
  bool _disposed = false;
  final Set<int> uncertainIds = {};
  bool get busy => _token != null;

  void setSession(Object? identity) {
    if (identical(identity, _session)) return;
    _token?.cancel();
    _token = null;
    _session = identity;
    uncertainIds.clear();
  }

  Future<RecordDeleteOutcome> delete(int id) async {
    if (busy || _disposed || uncertainIds.contains(id)) {
      return RecordDeleteOutcome.ignored;
    }
    final session = _session;
    if (session == null || !repository.canRead) {
      return RecordDeleteOutcome.expired;
    }
    final token = CancelToken();
    _token = token;
    notifyListeners();
    try {
      await repository.deleteLog(id, cancelToken: token);
      if (!_current(session, token)) return RecordDeleteOutcome.ignored;
      return RecordDeleteOutcome.success;
    } catch (error) {
      if (!_current(session, token)) return RecordDeleteOutcome.ignored;
      if (error is LogAuthenticationRequired ||
          error is ApiException && error.isUnauthorized) {
        return RecordDeleteOutcome.expired;
      }
      if (error is ApiException &&
              {
                ApiFailureKind.timeout,
                ApiFailureKind.connection,
                ApiFailureKind.cancelled,
                ApiFailureKind.invalidResponse,
                ApiFailureKind.unknown,
              }.contains(error.kind) ||
          error is ApiException && (error.statusCode ?? 0) >= 500) {
        uncertainIds.add(id);
        return RecordDeleteOutcome.uncertain;
      }
      return RecordDeleteOutcome.failed;
    } finally {
      if (_current(session, token)) {
        _token = null;
        notifyListeners();
      }
    }
  }

  bool _current(Object session, CancelToken token) =>
      !_disposed &&
      !token.isCancelled &&
      identical(session, _session) &&
      identical(token, _token);
  @override
  void dispose() {
    _disposed = true;
    _token?.cancel();
    super.dispose();
  }
}
