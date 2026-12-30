import 'package:dio/dio.dart';

import '../../../core/network/api_client.dart';
import '../../../core/network/api_exception.dart';
import 'log_create_request.dart';

class LogAuthenticationRequired implements Exception {
  const LogAuthenticationRequired();
}

abstract interface class LogRepository {
  bool get canCreate;
  Future<LogCreateResult> createFeed(
    LogCreateRequest request, {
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
