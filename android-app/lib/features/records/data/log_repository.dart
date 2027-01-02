import 'package:dio/dio.dart';

import '../../../core/network/api_client.dart';
import '../../../core/network/api_exception.dart';
import 'log_create_request.dart';
import 'log_list_response.dart';
import 'log_feed_update.dart';

class LogAuthenticationRequired implements Exception {
  const LogAuthenticationRequired();
}

abstract interface class LogRepository {
  bool get canCreate;
  bool get canRead;
  Future<void> deleteLog(int logId, {CancelToken? cancelToken});
  Future<LogRecord> updateFeed(
    int logId,
    LogFeedUpdate request, {
    CancelToken? cancelToken,
  });
  Future<LogCreateResult> createFeed(
    LogCreateRequest request, {
    CancelToken? cancelToken,
  });
  Future<LogListPage> loadLogs({
    required int animalId,
    LogRecordType? type,
    int? cursor,
    int size = 20,
    CancelToken? cancelToken,
  });
}

final class ApiLogRepository implements LogRepository {
  ApiLogRepository(
    this.client, {
    required this.isAuthenticated,
    this.sessionIdentity,
  });

  final ApiClient client;
  final bool Function() isAuthenticated;
  final Object? Function()? sessionIdentity;
  final _uncertainRequests = <String, LogCreateRequest>{};
  Object? _requestSession;
  bool _hasRequestSession = false;

  @override
  bool get canCreate => isAuthenticated();

  @override
  bool get canRead => isAuthenticated();

  @override
  Future<LogRecord> updateFeed(
    int logId,
    LogFeedUpdate request, {
    CancelToken? cancelToken,
  }) async {
    if (logId <= 0 || request.isEmpty) throw ArgumentError('Invalid update.');
    if (!canRead) throw const LogAuthenticationRequired();
    final session = sessionIdentity?.call();
    final response = await client.request<LogRecord>(
      '/api/v1/logs/$logId',
      method: 'PATCH',
      data: request.toJson(),
      expectedStatusCode: 200,
      cancelToken: cancelToken,
      decodeData: LogRecord.fromJson,
    );
    if (!canRead || !identical(session, sessionIdentity?.call())) {
      throw const LogAuthenticationRequired();
    }
    final record = response.data;
    if (record == null ||
        record.id != logId ||
        record.type != LogRecordType.feed) {
      throw const ApiException(ApiFailureKind.invalidResponse);
    }
    return record;
  }

  @override
  Future<void> deleteLog(int logId, {CancelToken? cancelToken}) async {
    if (logId <= 0) throw ArgumentError.value(logId, 'logId');
    if (!canRead) throw const LogAuthenticationRequired();
    final session = sessionIdentity?.call();
    await client.request<void>(
      '/api/v1/logs/$logId',
      method: 'DELETE',
      expectedStatusCode: 204,
      cancelToken: cancelToken,
      decodeData: (_) {},
    );
    if (!canRead || !identical(session, sessionIdentity?.call())) {
      throw const LogAuthenticationRequired();
    }
  }

  @override
  Future<LogListPage> loadLogs({
    required int animalId,
    LogRecordType? type,
    int? cursor,
    int size = 20,
    CancelToken? cancelToken,
  }) async {
    if (animalId <= 0 ||
        size < 1 ||
        size > 100 ||
        (cursor != null && cursor <= 0)) {
      throw ArgumentError('Invalid log list query.');
    }
    if (!canRead) throw const LogAuthenticationRequired();
    final response = await client.request<LogListPage>(
      '/api/v1/logs',
      queryParameters: {
        'animalId': animalId,
        if (type case final selectedType?) 'type': selectedType.serverValue,
        ...?(cursor == null ? null : {'cursor': cursor}),
        'size': size,
      },
      cancelToken: cancelToken,
      decodeData: LogListPage.fromJson,
    );
    if (!canRead) throw const LogAuthenticationRequired();
    if (response.data == null) {
      throw const ApiException(ApiFailureKind.invalidResponse);
    }
    return response.data!;
  }

  @override
  Future<LogCreateResult> createFeed(
    LogCreateRequest request, {
    CancelToken? cancelToken,
  }) async {
    if (!canCreate) throw const LogAuthenticationRequired();
    final currentSession = sessionIdentity?.call();
    if (!_hasRequestSession || !identical(currentSession, _requestSession)) {
      _uncertainRequests.clear();
      _requestSession = currentSession;
      _hasRequestSession = true;
    }
    final requestToSend = _uncertainRequests.putIfAbsent(
      request.contentKey,
      () => request,
    );
    try {
      final response = await client.request<LogCreateResult>(
        '/api/v1/logs',
        method: 'POST',
        data: requestToSend.toJson(),
        expectedStatusCode: 201,
        cancelToken: cancelToken,
        decodeData: LogCreateResult.fromJson,
      );
      if (!canCreate) throw const LogAuthenticationRequired();
      if (response.data == null) {
        throw const ApiException(ApiFailureKind.invalidResponse);
      }
      _uncertainRequests.remove(request.contentKey);
      return response.data!;
    } on ApiException catch (error) {
      // The backend returns the original ID for repeated requests using the
      // same clientId. The screen retains that ID while an outcome is unclear.
      final details = error.serverError?.details;
      if (error.statusCode == 409 &&
          error.serverError?.code == 'DUPLICATE_CLIENT_ID' &&
          details is Map<String, dynamic> &&
          details['id'] is int &&
          (details['id'] as int) > 0) {
        _uncertainRequests.remove(request.contentKey);
        return LogCreateResult(id: details['id'] as int);
      }
      rethrow;
    }
  }
}
