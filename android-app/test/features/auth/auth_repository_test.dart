import 'dart:convert';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tail_friends/core/auth/auth_runtime.dart';
import 'package:tail_friends/core/network/api_client.dart';
import 'package:tail_friends/core/network/api_exception.dart';
import 'package:tail_friends/features/auth/data/auth_dto.dart';
import '../../core/auth/auth_session_test.dart'
    show AuthAdapter, MemoryStore, configuration, pair;

ResponseBody ok(Object? data) => ResponseBody.fromString(
  jsonEncode({'success': true, 'data': data, 'error': null}),
  200,
  headers: {
    Headers.contentTypeHeader: ['application/json'],
  },
);
final user = {
  'id': 12,
  'nickname': '합성 계정',
  'email': null,
  'points': 0,
  'animalCount': 0,
  'role': 'USER',
};
final consent = {
  'privacy': true,
  'photoAnalysis': true,
  'keepOriginal': false,
  'notification': false,
};

void main() {
  for (final status in [401, 503]) {
    test(
      'reissue HTTP $status distinguishes expiration from temporary failure',
      () async {
        final store = MemoryStore()..value = pair('old');
        final client = ApiClient(
          configuration: configuration,
          adapter: AuthAdapter(
            (_) => ResponseBody.fromString(
              jsonEncode({
                'success': false,
                'data': null,
                'error': {
                  'code': status == 401
                      ? 'INVALID_REFRESH_TOKEN'
                      : 'INTERNAL_ERROR',
                  'message': 'synthetic',
                },
              }),
              status,
              headers: {
                Headers.contentTypeHeader: ['application/json'],
              },
            ),
          ),
        );
        final privateAdapter = AuthAdapter(
          (_) => ResponseBody.fromString(
            jsonEncode({
              'success': false,
              'data': null,
              'error': {'code': 'UNAUTHORIZED', 'message': 'synthetic'},
            }),
            401,
            headers: {
              Headers.contentTypeHeader: ['application/json'],
            },
          ),
        );
        final runtime = AuthRuntime(
          configuration: configuration,
          publicClient: client,
          store: store,
          adapter: privateAdapter,
        );
        addTearDown(() {
          runtime.dispose();
          client.close();
        });
        await expectLater(
          runtime.repository.me(),
          throwsA(isA<ApiException>()),
        );
        expect(store.value == null, status == 401);
        expect(privateAdapter.calls.length, 1);
      },
    );
  }

  test(
    'mobile login sends code contract without bearer or WEB cookie mode',
    () async {
      final store = MemoryStore()..value = pair('old');
      final adapter = AuthAdapter((request) {
        expect(request.path, '/api/v1/auth/oauth/callback');
        expect(request.method, 'POST');
        expect(request.headers.containsKey('Authorization'), false);
        expect(request.headers.containsKey('X-Client-Type'), false);
        expect(request.data, {
          'provider': 'GOOGLE',
          'code': 'synthetic-code',
          'redirectUri': 'https://fixture.example.test/callback',
        });
        return ok({
          'accessToken': 'synthetic-access',
          'refreshToken': 'synthetic-refresh',
          'isNewUser': true,
          'user': {'id': 12, 'nickname': '합성 계정'},
        });
      });
      final client = ApiClient(configuration: configuration, adapter: adapter);
      final runtime = AuthRuntime(
        configuration: configuration,
        publicClient: client,
        store: store,
      );
      addTearDown(() {
        runtime.dispose();
        client.close();
      });
      final result = await runtime.repository.login(
        OAuthLoginRequest(
          provider: OAuthProvider.google,
          code: 'synthetic-code',
          redirectUri: 'https://fixture.example.test/callback',
        ),
      );
      expect(result.isNewUser, true);
      expect(store.value!.accessToken, 'old-access-fixture');
      expect(result.toString(), isNot(contains('synthetic-access')));
    },
  );

  test(
    'rotation uses public PUT and retries me with both new tokens persisted',
    () async {
      final store = MemoryStore()..value = pair('old');
      var rotations = 0;
      final publicAdapter = AuthAdapter((request) {
        rotations++;
        expect(request.path, '/api/v1/auth/reissue');
        expect(request.method, 'PUT');
        expect(request.data, {'refreshToken': 'old-refresh-fixture'});
        expect(request.headers.containsKey('Authorization'), false);
        return ok({
          'accessToken': 'rotated-access',
          'refreshToken': 'rotated-refresh',
        });
      });
      final privateAdapter = AuthAdapter((request) {
        if (request.headers['Authorization'] == 'Bearer old-access-fixture') {
          return ResponseBody.fromString(
            jsonEncode({
              'success': false,
              'data': null,
              'error': {'code': 'UNAUTHORIZED', 'message': 'synthetic'},
            }),
            401,
            headers: {
              Headers.contentTypeHeader: ['application/json'],
            },
          );
        }
        expect(request.headers['Authorization'], 'Bearer rotated-access');
        return ok(request.path.endsWith('/me') ? user : consent);
      });
      final client = ApiClient(
        configuration: configuration,
        adapter: publicAdapter,
      );
      final runtime = AuthRuntime(
        configuration: configuration,
        publicClient: client,
        store: store,
        adapter: privateAdapter,
      );
      addTearDown(() {
        runtime.dispose();
        client.close();
      });
      final restored = await runtime.restore();
      expect(restored!.user.id, 12);
      expect(restored.user.email, isNull);
      expect(restored.consents.requiredAccepted, true);
      expect(rotations, 1);
      expect(store.value!.refreshToken, 'rotated-refresh');
    },
  );

  test(
    'mobile token response rejects null refresh and malformed successful data',
    () async {
      for (final data in [
        null,
        {'accessToken': 'synthetic', 'refreshToken': null},
      ]) {
        final client = ApiClient(
          configuration: configuration,
          adapter: AuthAdapter((_) => ok(data)),
        );
        final runtime = AuthRuntime(
          configuration: configuration,
          publicClient: client,
          store: MemoryStore(),
        );
        await expectLater(
          runtime.repository.reissue('synthetic-refresh'),
          throwsA(
            isA<ApiException>().having(
              (e) => e.kind,
              'kind',
              ApiFailureKind.invalidResponse,
            ),
          ),
        );
        runtime.dispose();
        client.close();
      }
    },
  );

  test(
    'no session restore makes no request; Apple is blocked until Android contract approval',
    () async {
      final adapter = AuthAdapter(
        (_) => throw StateError('Unexpected request'),
      );
      final client = ApiClient(configuration: configuration, adapter: adapter);
      final runtime = AuthRuntime(
        configuration: configuration,
        publicClient: client,
        store: MemoryStore(),
      );
      addTearDown(() {
        runtime.dispose();
        client.close();
      });
      expect(await runtime.restore(), isNull);
      await expectLater(
        runtime.repository.login(
          OAuthLoginRequest(
            provider: OAuthProvider.apple,
            code: 'synthetic',
            redirectUri: 'https://fixture.example.test/callback',
          ),
        ),
        throwsUnsupportedError,
      );
      expect(adapter.calls, isEmpty);
    },
  );
}
