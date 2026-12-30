import '../../../core/auth/token_store.dart';

enum OAuthProvider { kakao, google, apple }

final class OAuthLoginRequest {
  OAuthLoginRequest({
    required this.provider,
    required this.code,
    this.redirectUri,
  }) {
    if (code.trim().isEmpty ||
        (provider != OAuthProvider.google &&
            (redirectUri == null || redirectUri!.trim().isEmpty))) {
      throw ArgumentError(
        'Authorization code and approved redirect URI required.',
      );
    }
  }
  final OAuthProvider provider;
  final String code;
  final String? redirectUri;
  Map<String, Object> toJson() => {
    'provider': provider.name.toUpperCase(),
    'code': code,
    'redirectUri': ?redirectUri,
  };
  @override
  String toString() => 'OAuthLoginRequest(redacted)';
}

Map<String, dynamic> authObject(Object? data) {
  if (data is! Map<String, dynamic>) {
    throw const FormatException('Invalid authentication data.');
  }
  return data;
}

String authText(Object? value) {
  if (value is! String || value.trim().isEmpty) {
    throw const FormatException('Invalid authentication field.');
  }
  return value;
}

int authId(Object? value) {
  if (value is! int || value <= 0) {
    throw const FormatException('Invalid identity.');
  }
  return value;
}

TokenPair decodeTokens(Object? data) {
  final json = authObject(data);
  return TokenPair(
    accessToken: authText(json['accessToken']),
    refreshToken: authText(json['refreshToken']),
  );
}

final class LoginResult {
  LoginResult.fromJson(Object? data) {
    final json = authObject(data);
    tokens = decodeTokens(json);
    if (json['isNewUser'] is! bool) {
      throw const FormatException('Invalid new-user flag.');
    }
    isNewUser = json['isNewUser'] as bool;
    final user = authObject(json['user']);
    userId = authId(user['id']);
    nickname = authText(user['nickname']);
  }
  late final TokenPair tokens;
  late final bool isNewUser;
  late final int userId;
  late final String nickname;
  @override
  String toString() => 'LoginResult(redacted)';
}

final class CurrentUser {
  CurrentUser.fromJson(Object? data) {
    final json = authObject(data);
    id = authId(json['id']);
    nickname = authText(json['nickname']);
    if (json['email'] != null && json['email'] is! String ||
        json['points'] is! int ||
        json['animalCount'] is! int) {
      throw const FormatException('Invalid user fields.');
    }
    email = json['email'] as String?;
    points = json['points'] as int;
    animalCount = json['animalCount'] as int;
    role = authText(json['role']);
  }
  late final int id, points, animalCount;
  late final String nickname, role;
  late final String? email;
  @override
  String toString() => 'CurrentUser(redacted)';
}

final class ConsentStatus {
  ConsentStatus.fromJson(Object? data) {
    final json = authObject(data);
    for (final key in [
      'privacy',
      'photoAnalysis',
      'keepOriginal',
      'notification',
    ]) {
      if (json[key] is! bool) {
        throw const FormatException('Invalid consent flags.');
      }
    }
    privacy = json['privacy'] as bool;
    photoAnalysis = json['photoAnalysis'] as bool;
    keepOriginal = json['keepOriginal'] as bool;
    notification = json['notification'] as bool;
  }
  late final bool privacy, photoAnalysis, keepOriginal, notification;
  bool get requiredAccepted => privacy && photoAnalysis;
}

final class ConsentSubmission {
  const ConsentSubmission({
    required this.privacy,
    required this.photoAnalysis,
    required this.keepOriginal,
    required this.notification,
  });
  final bool privacy, photoAnalysis, keepOriginal, notification;
  Map<String, bool> toJson() {
    if (!privacy || !photoAnalysis) {
      throw ArgumentError('Required consents missing.');
    }
    return {
      'privacy': privacy,
      'photoAnalysis': photoAnalysis,
      'keepOriginal': keepOriginal,
      'notification': notification,
    };
  }
}
