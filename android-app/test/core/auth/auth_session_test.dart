import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:tail_friends/core/auth/token_store.dart';
import 'package:tail_friends/core/auth/auth_session.dart';
import 'package:tail_friends/core/auth/auth_interceptor.dart';
import 'package:tail_friends/core/network/api_configuration.dart';
import 'package:tail_friends/core/network/api_exception.dart';

TokenPair pair(String prefix) => TokenPair(
  accessToken: '$prefix-access-fixture',
  refreshToken: '$prefix-refresh-fixture',
);

class MemoryStore implements TokenStore {
  TokenPair? value;
  int reads = 0, writes = 0, clears = 0;
  Completer<void>? writeGate;
  @override
  Future<TokenPair?> read() async {
    reads++;
    return value;
  }

  @override
  Future<void> write(TokenPair tokens) async {
    writes++;
    await writeGate?.future;
    value = tokens;
  }

  @override
  Future<void> clear() async {
    clears++;
    value = null;
  }
}

class AuthAdapter implements HttpClientAdapter {
  AuthAdapter(this.reply);
  final FutureOr<ResponseBody> Function(RequestOptions options) reply;
  final calls = <RequestOptions>[];
  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? stream,
    Future<void>? cancel,
  ) async {
    calls.add(options);
    return reply(options);
  }

  @override
  void close({bool force = false}) {}
}

ResponseBody accepted() => ResponseBody.fromString(
  jsonEncode({'success': true, 'data': 'synthetic', 'error': null}),
  200,
  headers: {
    Headers.contentTypeHeader: ['application/json'],
  },
);
ResponseBody denied() => ResponseBody.fromString(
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
final configuration = ApiConfiguration(
  environment: ApiEnvironment.development,
  baseUrl: Uri.parse('https://fixture.example.test'),
);

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  test('secure store uses one value and deletes only its own key', () async {
    FlutterSecureStorage.setMockInitialValues({'unrelated': 'keep'});
    final store = SecureTokenStore();
    await store.write(pair('one'));
    final values = await const FlutterSecureStorage().readAll();
    expect(values.keys, containsAll([SecureTokenStore.key, 'unrelated']));
    expect(values.length, 2);
    expect((await store.read())?.accessToken, pair('one').accessToken);
    await store.clear();
    expect(await const FlutterSecureStorage().read(key: 'unrelated'), 'keep');
    expect(await store.read(), isNull);
    expect(pair('one').toString(), isNot(contains('one-access')));
  });
  test(
    'corrupt storage fails closed without logging or plaintext fallback',
    () async {
      FlutterSecureStorage.setMockInitialValues({
        SecureTokenStore.key: '{corrupt',
      });
      await expectLater(
        SecureTokenStore().read(),
        throwsA(
          isA<ApiException>().having(
            (e) => e.kind,
            'kind',
            ApiFailureKind.secureStorage,
          ),
        ),
      );
    },
  );
  test('empty tokens are rejected', () {
    expect(
      () => TokenPair(accessToken: '', refreshToken: 'fixture'),
      throwsArgumentError,
    );
  });

  test(
    'concurrent 401s share one refresh and replay each request once',
    () async {
      final store = MemoryStore();
      var refreshes = 0;
      final fresh = Completer<TokenPair>();
      final allOld = Completer<void>();
      var oldCalls = 0;
      final session = AuthSession(
        store: store,
        refreshTokens: (_) {
          refreshes++;
          return fresh.future;
        },
      );
      await session.install(pair('old'));
      final adapter = AuthAdapter((options) {
        if (options.headers['Authorization'] ==
            'Bearer ${pair('old').accessToken}') {
          if (++oldCalls == 8) allOld.complete();
          return denied();
        }
        return accepted();
      });
      final client = createAuthenticatedApiClient(
        configuration: configuration,
        session: session,
        adapter: adapter,
      );
      addTearDown(() => client.close(force: true));
      final requests = Future.wait(
        List.generate(
          8,
          (_) => client.request<String>(
            '/fixture',
            decodeData: (v) => v as String,
          ),
        ),
      );
      await allOld.future;
      fresh.complete(pair('new'));
      expect(await requests, hasLength(8));
      expect(refreshes, 1);
      expect(adapter.calls, hasLength(16));
      expect(store.value?.refreshToken, pair('new').refreshToken);
    },
  );
  test(
    'a late old 401 reuses the rotated tokens without a second refresh',
    () async {
      final store = MemoryStore();
      var refreshes = 0;
      final session = AuthSession(
        store: store,
        refreshTokens: (_) async {
          refreshes++;
          return pair('new');
        },
      );
      await session.install(pair('old'));
      final slow = Completer<void>(), started = Completer<void>();
      final adapter = AuthAdapter((options) async {
        if (options.path == '/slow' &&
            options.headers['Authorization'] ==
                'Bearer ${pair('old').accessToken}') {
          started.complete();
          await slow.future;
          return denied();
        }
        return options.headers['Authorization'] ==
                'Bearer ${pair('old').accessToken}'
            ? denied()
            : accepted();
      });
      final client = createAuthenticatedApiClient(
        configuration: configuration,
        session: session,
        adapter: adapter,
      );
      addTearDown(() => client.close(force: true));
      final pending = client.request<String>(
        '/slow',
        decodeData: (v) => v as String,
      );
      await started.future;
      await client.request<String>('/fast', decodeData: (v) => v as String);
      slow.complete();
      await pending;
      expect(refreshes, 1);
    },
  );
  for (final action in ['logout', 'new-account']) {
    test('$action during refresh cannot restore or cross identities', () async {
      final store = MemoryStore();
      final refreshed = Completer<TokenPair>(), started = Completer<void>();
      final session = AuthSession(
        store: store,
        refreshTokens: (_) {
          started.complete();
          return refreshed.future;
        },
      );
      await session.install(pair('old'));
      final adapter = AuthAdapter((_) => denied());
      final client = createAuthenticatedApiClient(
        configuration: configuration,
        session: session,
        adapter: adapter,
      );
      addTearDown(() => client.close(force: true));
      final pending = expectLater(
        client.request<Object?>('/fixture', decodeData: (v) => v),
        throwsA(isA<ApiException>()),
      );
      await started.future;
      await session.logout();
      if (action == 'new-account') await session.install(pair('other'));
      refreshed.complete(pair('stale'));
      await pending;
      expect(
        store.value?.accessToken,
        action == 'logout' ? null : pair('other').accessToken,
      );
      expect(adapter.calls, hasLength(1));
    });
  }
  test(
    'refresh failure 401 expires once, transient failure preserves tokens',
    () async {
      for (final status in [401, 503]) {
        final store = MemoryStore();
        var expired = 0;
        final session = AuthSession(
          store: store,
          onExpired: () => expired++,
          refreshTokens: (_) async =>
              throw ApiException(ApiFailureKind.server, statusCode: status),
        );
        await session.install(pair('old'));
        final client = createAuthenticatedApiClient(
          configuration: configuration,
          session: session,
          adapter: AuthAdapter((_) => denied()),
        );
        await expectLater(
          client.request<Object?>('/fixture', decodeData: (v) => v),
          throwsA(isA<ApiException>()),
        );
        expect(expired, status == 401 ? 1 : 0);
        expect(store.value == null, status == 401);
        client.close(force: true);
      }
    },
  );
  test('second 401 stops the retry loop and clears the session', () async {
    final store = MemoryStore();
    var refreshed = 0, expired = 0;
    final session = AuthSession(
      store: store,
      onExpired: () => expired++,
      refreshTokens: (_) async {
        refreshed++;
        return pair('new');
      },
    );
    await session.install(pair('old'));
    final adapter = AuthAdapter((_) => denied());
    final client = createAuthenticatedApiClient(
      configuration: configuration,
      session: session,
      adapter: adapter,
    );
    addTearDown(() => client.close(force: true));
    await expectLater(
      client.request<Object?>('/fixture', decodeData: (v) => v),
      throwsA(isA<ApiException>()),
    );
    expect(adapter.calls, hasLength(2));
    expect(refreshed, 1);
    expect(expired, 1);
    expect(store.value, isNull);
  });
  test(
    'no session does not send a protected request; public requests skip storage',
    () async {
      final store = MemoryStore();
      final session = AuthSession(
        store: store,
        refreshTokens: (_) async => pair('unused'),
      );
      final adapter = AuthAdapter((_) => accepted());
      final client = createAuthenticatedApiClient(
        configuration: configuration,
        session: session,
        adapter: adapter,
      );
      addTearDown(() => client.close(force: true));
      await expectLater(
        client.request<Object?>('/fixture', decodeData: (v) => v),
        throwsA(
          isA<ApiException>().having(
            (e) => e.kind,
            'kind',
            ApiFailureKind.authenticationRequired,
          ),
        ),
      );
      expect(adapter.calls, isEmpty);
      final reads = store.reads;
      await client.request<Object?>(
        '/fixture',
        extra: {skipAuthentication: true},
        decodeData: (v) => v,
      );
      expect(store.reads, reads);
      expect(
        adapter.calls.single.headers.containsKey('Authorization'),
        isFalse,
      );
    },
  );
  test('late successful data is discarded after logout', () async {
    final store = MemoryStore();
    final session = AuthSession(
      store: store,
      refreshTokens: (_) async => pair('unused'),
    );
    await session.install(pair('old'));
    final gate = Completer<void>(), started = Completer<void>();
    final adapter = AuthAdapter((_) async {
      started.complete();
      await gate.future;
      return accepted();
    });
    final client = createAuthenticatedApiClient(
      configuration: configuration,
      session: session,
      adapter: adapter,
    );
    addTearDown(() => client.close(force: true));
    var decoded = false;
    final pending = expectLater(
      client.request<Object?>(
        '/fixture',
        decodeData: (v) {
          decoded = true;
          return v;
        },
      ),
      throwsA(
        isA<ApiException>().having(
          (e) => e.kind,
          'kind',
          ApiFailureKind.sessionExpired,
        ),
      ),
    );
    await started.future;
    await session.logout();
    gate.complete();
    await pending;
    expect(decoded, isFalse);
  });
  test('logout is ordered after an in-flight secure write', () async {
    final store = MemoryStore();
    final started = Completer<void>();
    final session = AuthSession(
      store: store,
      refreshTokens: (_) async {
        started.complete();
        return pair('new');
      },
    );
    await session.install(pair('old'));
    store.writeGate = Completer<void>();
    final snapshot = await session.snapshot();
    final refresh = session.refreshFor(
      identity: snapshot.identity,
      version: snapshot.version,
    );
    await started.future;
    await Future<void>.delayed(Duration.zero);
    final cleared = session.logout();
    store.writeGate!.complete();
    await refresh;
    await cleared;
    expect(store.value, isNull);
  });
}
