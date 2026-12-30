import 'package:flutter/foundation.dart';
import '../../../core/auth/auth_runtime.dart';
import '../../../core/network/api_exception.dart';
import '../data/auth_dto.dart';
import '../data/oauth_gateway.dart';

enum AuthPhase {
  restoring,
  signedOut,
  signingIn,
  consent,
  ready,
  error,
  signingOut,
}

class AuthController extends ChangeNotifier {
  AuthController(this.runtime, this.gateway) {
    runtime.onExpired = _expired;
  }
  final AuthRuntime runtime;
  final OAuthGateway gateway;
  AuthPhase phase = AuthPhase.restoring;
  CurrentUser? user;
  bool? isNewUser;
  String? message;
  Object? sessionIdentity;
  int _generation = 0;
  bool _disposed = false, _consentBusy = false;
  bool cleanupRequired = false;
  bool get consentBusy => _consentBusy;
  bool get busy =>
      phase == AuthPhase.restoring ||
      phase == AuthPhase.signingIn ||
      phase == AuthPhase.signingOut;
  bool get canUseApis =>
      phase == AuthPhase.ready && user != null && sessionIdentity != null;
  bool _current(int generation) => !_disposed && generation == _generation;
  void _emit() {
    if (!_disposed) notifyListeners();
  }

  void _redact() {
    user = null;
    isNewUser = null;
    sessionIdentity = null;
  }

  void _expired() {
    if (_disposed) return;
    // A failed refresh during remote logout must not reopen login mid-cleanup.
    if (phase == AuthPhase.signingOut) {
      _redact();
      _emit();
      return;
    }
    _generation++;
    _redact();
    phase = AuthPhase.signedOut;
    message = '로그인 세션이 만료되었습니다. 다시 로그인해 주세요.';
    _emit();
  }

  Future<void> restore() async {
    if (cleanupRequired) return;
    if (_disposed ||
        phase == AuthPhase.signingIn ||
        phase == AuthPhase.signingOut) {
      return;
    }
    final generation = ++_generation;
    _redact();
    phase = AuthPhase.restoring;
    message = null;
    _emit();
    try {
      final restored = await runtime.restore();
      if (!_current(generation)) return;
      if (restored == null) {
        phase = AuthPhase.signedOut;
      } else {
        user = restored.user;
        sessionIdentity = Object();
        phase = restored.consents.requiredAccepted
            ? AuthPhase.ready
            : AuthPhase.consent;
      }
    } catch (error) {
      if (!_current(generation)) return;
      phase = AuthPhase.error;
      message = _errorMessage(error);
    } finally {
      if (_current(generation)) _emit();
    }
  }

  Future<void> login(OAuthProvider provider) async {
    if (cleanupRequired) return;
    if (_disposed ||
        busy ||
        phase == AuthPhase.ready ||
        phase == AuthPhase.consent) {
      return;
    }
    final generation = ++_generation;
    _redact();
    phase = AuthPhase.signingIn;
    message = null;
    _emit();
    try {
      final authorization = await gateway.authorize(provider);
      if (!_current(generation)) return;
      if (authorization.provider != provider) {
        throw const ApiException(ApiFailureKind.invalidResponse);
      }
      // Backend #217 accepts native Google serverAuthCode without redirectUri.
      // Other providers retain their existing redirect URI requirement.
      final result = await runtime.repository.login(
        OAuthLoginRequest(
          provider: provider,
          code: authorization.code,
          redirectUri:
              provider == OAuthProvider.google &&
                  authorization.redirectUri.isEmpty
              ? null
              : authorization.redirectUri,
        ),
      );
      if (!_current(generation)) return;
      await runtime.session.install(result.tokens);
      if (!_current(generation)) return;
      final restored = await runtime.restore();
      if (!_current(generation)) return;
      if (restored == null || restored.user.id != result.userId) {
        await runtime.session.logout();
        throw const ApiException(ApiFailureKind.invalidResponse);
      }
      user = restored.user;
      isNewUser = result.isNewUser;
      sessionIdentity = Object();
      phase = restored.consents.requiredAccepted
          ? AuthPhase.ready
          : AuthPhase.consent;
    } on OAuthCancelled {
      if (_current(generation)) {
        phase = AuthPhase.signedOut;
        message = '로그인을 취소했습니다.';
      }
    } catch (error) {
      if (_current(generation)) {
        phase = AuthPhase.error;
        message = _errorMessage(error);
      }
    } finally {
      if (_current(generation)) _emit();
    }
  }

  Future<void> saveConsents(ConsentSubmission submission) async {
    if (_disposed || phase != AuthPhase.consent || _consentBusy) return;
    final generation = _generation;
    _consentBusy = true;
    message = null;
    _emit();
    try {
      final value = await runtime.repository.saveConsents(submission);
      if (_current(generation)) {
        if (!value.requiredAccepted) {
          throw const ApiException(ApiFailureKind.invalidResponse);
        }
        phase = AuthPhase.ready;
      }
    } catch (error) {
      if (_current(generation)) message = _errorMessage(error);
    } finally {
      _consentBusy = false;
      if (_current(generation)) _emit();
    }
  }

  Future<void> logout() async {
    if (_disposed || phase == AuthPhase.signingOut) return;
    final generation = ++_generation;
    _redact();
    phase = AuthPhase.signingOut;
    message = null;
    _emit();
    Object? failure;
    try {
      final snapshot = await runtime.session.snapshot();
      if (snapshot.tokens != null) {
        await runtime.repository.logout(snapshot.tokens!.refreshToken);
      }
    } catch (error) {
      failure = error;
    }
    try {
      await runtime.session.logout();
      cleanupRequired = false;
    } catch (error) {
      failure = error;
      cleanupRequired = true;
    }
    try {
      await gateway.signOut();
    } catch (_) {
      /* Local session is already revoked. */
    }
    if (!_current(generation)) return;
    phase = AuthPhase.signedOut;
    if (failure != null) {
      message = cleanupRequired
          ? '보안 저장소에서 세션을 지우지 못했습니다. 세션 정리를 다시 시도해 주세요.'
          : '기기에서는 로그아웃했습니다. 서버 로그아웃은 확인하지 못했습니다.';
    }
    _emit();
  }

  String _errorMessage(Object error) => error is OAuthConfigurationRequired
      ? error.message
      : error is ApiException && error.kind == ApiFailureKind.secureStorage
      ? '보안 저장소에 접근하지 못했습니다. 세션을 다시 확인해 주세요.'
      : '인증 요청을 완료하지 못했습니다. 연결 상태를 확인하고 다시 시도해 주세요.';
  @override
  void dispose() {
    _disposed = true;
    _generation++;
    runtime.onExpired = null;
    super.dispose();
  }
}
