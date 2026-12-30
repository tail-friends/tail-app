import 'package:dio/dio.dart';
import '../../features/auth/data/auth_dto.dart';
import '../../features/auth/data/auth_repository.dart';
import '../network/api_client.dart';
import '../network/api_configuration.dart';
import '../network/api_exception.dart';
import 'auth_interceptor.dart';
import 'auth_session.dart';
import 'token_store.dart';

/// Reuses the session fences; no OAuth SDK, consent submission or navigation.
final class AuthRuntime {
  AuthRuntime({
    required ApiConfiguration configuration,
    required ApiClient publicClient,
    TokenStore? store,
    HttpClientAdapter? adapter,
  }) {
    session = AuthSession(
      store: store ?? SecureTokenStore(),
      refreshTokens: (token) => repository.reissue(token),
      onExpired: () => onExpired?.call(),
    );
    _authenticated = createAuthenticatedApiClient(
      configuration: configuration,
      session: session,
      adapter: adapter,
    );
    repository = AuthRepository(
      publicClient: publicClient,
      authenticatedClient: _authenticated,
    );
  }
  late final AuthSession session;
  late final AuthRepository repository;
  late final ApiClient _authenticated;
  ApiClient get authenticatedClient => _authenticated;
  void Function()? onExpired;

  /// Only real stored tokens are used. Consent status must gate future routing.
  Future<({CurrentUser user, ConsentStatus consents})?> restore() async {
    final snapshot = await session.snapshot();
    if (snapshot.tokens == null) return null;
    final user = await repository.me();
    final consents = await repository.consents();
    if (!session.ownsIdentity(snapshot.identity)) {
      throw const ApiException(ApiFailureKind.sessionExpired);
    }
    return (user: user, consents: consents);
  }

  void dispose() => _authenticated.close(force: true);
}
