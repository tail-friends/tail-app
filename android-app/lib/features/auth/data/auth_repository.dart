import 'package:dio/dio.dart';
import '../../../core/auth/token_store.dart';
import '../../../core/network/api_client.dart';
import '../../../core/network/api_exception.dart';
import 'auth_dto.dart';

/// Public exchange/rotation must never use the authenticated retry client.
final class AuthRepository {
  AuthRepository({
    required this.publicClient,
    required this.authenticatedClient,
  });
  final ApiClient publicClient, authenticatedClient;

  Future<ConsentStatus> saveConsents(ConsentSubmission submission) async {
    final response = await authenticatedClient.request<ConsentStatus>(
      '/api/v1/auth/consents',
      method: 'PUT',
      data: submission.toJson(),
      expectedStatusCode: 200,
      decodeData: ConsentStatus.fromJson,
    );
    return response.data ??
        (throw const ApiException(ApiFailureKind.invalidResponse));
  }

  Future<void> logout(String refreshToken) async {
    if (refreshToken.trim().isEmpty) {
      throw ArgumentError('Refresh token required.');
    }
    await authenticatedClient.request<void>(
      '/api/v1/auth/logout',
      method: 'POST',
      data: {'refreshToken': refreshToken},
      expectedStatusCode: 204,
      decodeData: (_) => throw const FormatException('Expected no content.'),
    );
  }

  Future<LoginResult> login(
    OAuthLoginRequest request, {
    CancelToken? cancelToken,
  }) async {
    if (request.provider == OAuthProvider.apple) {
      throw UnsupportedError(
        'Android Apple authorization-code contract needs backend approval.',
      );
    }
    final response = await publicClient.request<LoginResult>(
      '/api/v1/auth/oauth/callback',
      method: 'POST',
      expectedStatusCode: 200,
      data: request.toJson(),
      cancelToken: cancelToken,
      decodeData: LoginResult.fromJson,
    );
    return response.data ??
        (throw const ApiException(ApiFailureKind.invalidResponse));
  }

  Future<TokenPair> reissue(String refreshToken) async {
    if (refreshToken.trim().isEmpty) {
      throw ArgumentError('Refresh token required.');
    }
    final response = await publicClient.request<TokenPair>(
      '/api/v1/auth/reissue',
      method: 'PUT',
      expectedStatusCode: 200,
      data: {'refreshToken': refreshToken},
      decodeData: decodeTokens,
    );
    return response.data ??
        (throw const ApiException(ApiFailureKind.invalidResponse));
  }

  Future<CurrentUser> me() async {
    final response = await authenticatedClient.request<CurrentUser>(
      '/api/v1/auth/me',
      expectedStatusCode: 200,
      decodeData: CurrentUser.fromJson,
    );
    return response.data ??
        (throw const ApiException(ApiFailureKind.invalidResponse));
  }

  Future<ConsentStatus> consents() async {
    final response = await authenticatedClient.request<ConsentStatus>(
      '/api/v1/auth/consents',
      decodeData: ConsentStatus.fromJson,
      expectedStatusCode: 200,
    );
    return response.data ??
        (throw const ApiException(ApiFailureKind.invalidResponse));
  }
}
