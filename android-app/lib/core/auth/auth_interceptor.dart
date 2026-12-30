import 'dart:async';
import 'package:dio/dio.dart';
import '../network/api_client.dart';
import '../network/api_configuration.dart';
import '../network/api_exception.dart';
import 'auth_session.dart';

const skipAuthentication = 'tail.auth.skip';
const _identityKey = 'tail.auth.identity';
const _versionKey = 'tail.auth.version';
const _retriedKey = 'tail.auth.retried';

final class AuthInterceptor extends Interceptor {
  AuthInterceptor({required this.transport, required this.session});
  final Dio transport;
  final AuthSession session;

  @override
  void onResponse(Response response, ResponseInterceptorHandler handler) {
    final identity = response.requestOptions.extra[_identityKey];
    if (response.requestOptions.extra[skipAuthentication] != true &&
        identity is int &&
        !session.ownsIdentity(identity)) {
      handler.reject(
        DioException(
          requestOptions: response.requestOptions,
          error: const ApiException(ApiFailureKind.sessionExpired),
        ),
      );
      return;
    }
    handler.next(response);
  }

  @override
  void onRequest(
    RequestOptions options,
    RequestInterceptorHandler handler,
  ) async {
    if (options.extra[skipAuthentication] == true) {
      options.headers.removeWhere(
        (key, value) => key.toLowerCase() == 'authorization',
      );
      handler.next(options);
      return;
    }
    try {
      final snapshot = await session.snapshot();
      if (options.extra[_retriedKey] == true &&
          options.extra[_identityKey] != snapshot.identity) {
        throw const ApiException(ApiFailureKind.sessionExpired);
      }
      final tokens = snapshot.tokens;
      if (tokens == null) {
        throw const ApiException(ApiFailureKind.authenticationRequired);
      }
      options.headers['Authorization'] = 'Bearer ${tokens.accessToken}';
      options.extra[_identityKey] = snapshot.identity;
      options.extra[_versionKey] = snapshot.version;
      handler.next(options);
    } on ApiException catch (error) {
      handler.reject(DioException(requestOptions: options, error: error));
    } catch (_) {
      handler.reject(
        DioException(
          requestOptions: options,
          error: const ApiException(ApiFailureKind.secureStorage),
        ),
      );
    }
  }

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) async {
    final error = err;
    final request = error.requestOptions;
    final requestIdentity = request.extra[_identityKey];
    if (request.extra[skipAuthentication] != true &&
        requestIdentity is int &&
        !session.ownsIdentity(requestIdentity)) {
      handler.reject(
        error.copyWith(
          error: const ApiException(ApiFailureKind.sessionExpired),
        ),
      );
      return;
    }
    if (error.response?.statusCode != 401 ||
        request.extra[skipAuthentication] == true) {
      handler.next(error);
      return;
    }
    final identity = request.extra[_identityKey];
    final version = request.extra[_versionKey];
    if (identity is! int || version is! int) {
      handler.next(error);
      return;
    }
    try {
      if (request.extra[_retriedKey] == true) {
        await session.expire(identity);
        handler.next(error);
        return;
      }
      final tokens = await session.refreshFor(
        identity: identity,
        version: version,
      );
      if (tokens == null) {
        throw const ApiException(ApiFailureKind.sessionExpired);
      }
      if (request.cancelToken?.isCancelled == true) {
        throw const ApiException(ApiFailureKind.cancelled);
      }
      // File streams/FormData must be reconstructed by their repository.
      if (request.data is Stream || request.data is FormData) {
        handler.next(error);
        return;
      }
      final response = await transport.fetch<Object?>(
        request.copyWith(
          extra: {...request.extra, _retriedKey: true},
          // Reissue rotates refresh tokens. Revoke the rotated token on logout.
          data: request.path == '/api/v1/auth/logout'
              ? {'refreshToken': tokens.refreshToken}
              : request.data,
        ),
      );
      handler.resolve(response);
    } on ApiException catch (failure) {
      handler.reject(error.copyWith(error: failure));
    } on DioException catch (failure) {
      handler.reject(failure);
    } catch (_) {
      handler.reject(
        error.copyWith(error: const ApiException(ApiFailureKind.unknown)),
      );
    }
  }
}

ApiClient createAuthenticatedApiClient({
  required ApiConfiguration configuration,
  required AuthSession session,
  HttpClientAdapter? adapter,
}) => ApiClient(
  configuration: configuration,
  adapter: adapter,
  interceptorFactory: (transport) => [
    AuthInterceptor(transport: transport, session: session),
  ],
);
