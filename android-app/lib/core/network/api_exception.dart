import 'api_response.dart';

enum ApiFailureKind {
  timeout,
  cancelled,
  connection,
  certificate,
  http,
  server,
  invalidResponse,
  unknown,
  authenticationRequired,
  sessionExpired,
  secureStorage,
}

final class ApiException implements Exception {
  const ApiException(this.kind, {this.statusCode, this.serverError});

  final ApiFailureKind kind;
  final int? statusCode;
  final ServerApiError? serverError;

  bool get isUnauthorized => statusCode == 401;

  /// Never include request headers, bodies, URLs or server-controlled messages.
  @override
  String toString() => 'ApiException(${kind.name}, status: $statusCode)';
}
