import '../network/api_exception.dart';
import 'token_store.dart';

typedef RefreshTokens = Future<TokenPair> Function(String refreshToken);
typedef SessionSnapshot = ({TokenPair? tokens, int identity, int version});

/// No refresh endpoint is guessed here. The injected implementation must use
/// an unauthenticated client and normalize failures with the existing ApiClient.
final class AuthSession {
  AuthSession({
    required this.store,
    required this.refreshTokens,
    this.onExpired,
  });
  final TokenStore store;
  final RefreshTokens refreshTokens;
  final void Function()? onExpired;
  int _identity = 0, _version = 0;
  bool _signedOut = false;
  Future<void> _queue = Future<void>.value();
  Future<TokenPair?>? _refreshing;
  bool ownsIdentity(int identity) => !_signedOut && identity == _identity;

  Future<T> _locked<T>(Future<T> Function() action) {
    final next = _queue.then((_) => action());
    _queue = next.then<void>(
      (_) {},
      onError: (Object error, StackTrace stack) {},
    );
    return next;
  }

  Future<SessionSnapshot> snapshot() => _locked(() async {
    final identity = _identity;
    final tokens = _signedOut ? null : await store.read();
    return (
      tokens: identity == _identity && !_signedOut ? tokens : null,
      identity: _identity,
      version: _version,
    );
  });

  Future<void> install(TokenPair tokens) {
    final identity = ++_identity;
    _version++;
    _signedOut = false;
    _refreshing = null;
    return _locked(() async {
      if (identity == _identity && !_signedOut) {
        try {
          await store.write(tokens);
        } catch (_) {
          _signedOut = true;
          throw const ApiException(ApiFailureKind.secureStorage);
        }
      }
    });
  }

  Future<void> logout() {
    _identity++;
    _version++;
    _signedOut = true;
    _refreshing = null;
    return _locked(store.clear);
  }

  Future<void> expire(int expectedIdentity) async {
    if (_identity != expectedIdentity || _signedOut) return;
    try {
      await logout();
    } finally {
      onExpired?.call();
    }
  }

  Future<TokenPair?> refreshFor({
    required int identity,
    required int version,
  }) async {
    final current = await snapshot();
    if (current.identity != identity || current.tokens == null) {
      throw const ApiException(ApiFailureKind.sessionExpired);
    }
    if (current.version != version) return current.tokens;
    final pending = _refreshing;
    if (pending != null) return pending;
    late final Future<TokenPair?> next;
    next = _refresh(current).whenComplete(() {
      if (identical(_refreshing, next)) _refreshing = null;
    });
    _refreshing = next;
    return next;
  }

  Future<TokenPair?> _refresh(SessionSnapshot current) async {
    try {
      final tokens = await refreshTokens(current.tokens!.refreshToken);
      return await _locked(() async {
        if (_identity != current.identity || _signedOut) return null;
        await store.write(tokens);
        if (_identity != current.identity || _signedOut) return null;
        _version++;
        return tokens;
      });
    } on ApiException catch (error) {
      if (error.isUnauthorized || error.kind == ApiFailureKind.secureStorage) {
        await expire(current.identity);
      }
      rethrow;
    } catch (_) {
      throw const ApiException(ApiFailureKind.unknown);
    }
  }
}
