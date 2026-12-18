import 'package:google_sign_in/google_sign_in.dart';
import 'auth_dto.dart';

class OAuthCancelled implements Exception {
  const OAuthCancelled();
}

class OAuthConfigurationRequired implements Exception {
  const OAuthConfigurationRequired(this.message);
  final String message;
}

final class OAuthAuthorization {
  const OAuthAuthorization({
    required this.provider,
    required this.code,
    required this.redirectUri,
  });
  final OAuthProvider provider;
  final String code, redirectUri;
  @override
  String toString() => 'OAuthAuthorization(redacted)';
}

abstract interface class OAuthGateway {
  Future<OAuthAuthorization> authorize(OAuthProvider provider);
  Future<void> signOut();
}

/// The official native SDK owns account selection and OAuth protocol checks.
/// No WebView, manually built authorize URL, token-to-code conversion or fake URI.
final class AndroidOAuthGateway implements OAuthGateway {
  AndroidOAuthGateway({String? googleServerClientId})
    : googleServerClientId =
          googleServerClientId ??
          const String.fromEnvironment('TAIL_GOOGLE_SERVER_CLIENT_ID');
  final String googleServerClientId;
  Future<void>? _initializing;
  @override
  Future<OAuthAuthorization> authorize(OAuthProvider provider) async {
    if (provider != OAuthProvider.google) {
      throw const OAuthConfigurationRequired(
        '카카오 Android 인가 코드 전달 방식과 Redirect URI·키 해시 등록을 확인해야 합니다.',
      );
    }
    if (googleServerClientId.isEmpty) {
      throw const OAuthConfigurationRequired(
        'Google 서버 Client ID 실행 설정이 필요합니다.',
      );
    }
    final sdk = GoogleSignIn.instance;
    try {
      await (_initializing ??= sdk.initialize(
        serverClientId: googleServerClientId,
      ));
      final user = await sdk.authenticate(
        scopeHint: const ['email', 'profile'],
      );
      final authorization = await user.authorizationClient.authorizeServer(
        const ['email', 'profile'],
      );
      if (authorization == null || authorization.serverAuthCode.isEmpty) {
        throw const OAuthConfigurationRequired('Google 서버 인가 코드를 받지 못했습니다.');
      }
      return OAuthAuthorization(
        provider: provider,
        code: authorization.serverAuthCode,
        redirectUri: '',
      );
    } on GoogleSignInException catch (error) {
      if (error.code == GoogleSignInExceptionCode.canceled) {
        throw const OAuthCancelled();
      }
      throw const OAuthConfigurationRequired(
        'Google 로그인 설정 또는 기기 인증을 확인해 주세요.',
      );
    }
  }

  @override
  Future<void> signOut() async {
    if (_initializing != null) await GoogleSignIn.instance.signOut();
  }
}
