import 'dart:convert';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import '../network/api_exception.dart';

final class TokenPair {
  TokenPair({required this.accessToken, required this.refreshToken}) {
    if (accessToken.trim().isEmpty || refreshToken.trim().isEmpty) {
      throw ArgumentError('Both tokens are required.');
    }
  }
  final String accessToken, refreshToken;
  @override
  String toString() => 'TokenPair(redacted)';
}

abstract interface class TokenStore {
  Future<TokenPair?> read();
  Future<void> write(TokenPair tokens);
  Future<void> clear();
}

/// One encrypted value prevents half-written access/refresh rotations.
final class SecureTokenStore implements TokenStore {
  SecureTokenStore({FlutterSecureStorage? storage})
    : _storage = storage ?? const FlutterSecureStorage();
  final FlutterSecureStorage _storage;
  static const key = 'tail.auth.tokens.v1';

  @override
  Future<TokenPair?> read() async {
    try {
      final encoded = await _storage.read(key: key);
      if (encoded == null) return null;
      final json = jsonDecode(encoded);
      if (json is! Map<String, dynamic> ||
          json['accessToken'] is! String ||
          json['refreshToken'] is! String) {
        throw const FormatException('Invalid stored session.');
      }
      return TokenPair(
        accessToken: json['accessToken'] as String,
        refreshToken: json['refreshToken'] as String,
      );
    } catch (_) {
      // Do not fall back to SharedPreferences, memory tokens or raw logs.
      throw const ApiException(ApiFailureKind.secureStorage);
    }
  }

  @override
  Future<void> write(TokenPair tokens) async {
    try {
      await _storage.write(
        key: key,
        value: jsonEncode({
          'accessToken': tokens.accessToken,
          'refreshToken': tokens.refreshToken,
        }),
      );
    } catch (_) {
      throw const ApiException(ApiFailureKind.secureStorage);
    }
  }

  @override
  Future<void> clear() async {
    try {
      await _storage.delete(key: key);
    } catch (_) {
      throw const ApiException(ApiFailureKind.secureStorage);
    }
  }
}
