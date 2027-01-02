import 'dart:async';
import 'dart:convert';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tail_friends/core/auth/auth_runtime.dart';
import 'package:tail_friends/core/network/api_client.dart';
import 'package:tail_friends/core/network/api_exception.dart';
import 'package:tail_friends/core/network/app_api_scope.dart';
import 'package:tail_friends/core/design_system/design_system.dart';
import 'package:tail_friends/features/auth/data/auth_dto.dart';
import 'package:tail_friends/features/auth/data/oauth_gateway.dart';
import 'package:tail_friends/features/auth/presentation/auth_controller.dart';
import 'package:tail_friends/features/auth/presentation/auth_gate.dart';
import 'package:tail_friends/features/auth/presentation/login_screen.dart';
import 'package:tail_friends/features/auth/presentation/privacy_consent_sheet.dart';
import 'package:tail_friends/features/home/presentation/home_screen.dart';
import 'package:tail_friends/features/pets/presentation/animal_list_controller.dart';
import 'package:tail_friends/features/pets/domain/animal_summary.dart';
import 'package:tail_friends/features/records/data/log_create_request.dart';
import 'package:tail_friends/features/records/data/log_list_response.dart';
import 'package:tail_friends/features/records/data/log_repository.dart';
import 'package:tail_friends/features/records/data/log_feed_update.dart';
import 'package:tail_friends/features/records/presentation/records_list_screen.dart';
import 'package:tail_friends/features/profile/presentation/account_management_screen.dart';
import '../../core/auth/auth_session_test.dart' as foundation;
import '../pets/animal_list_api_test.dart' as animals;

// Synthetic accounts, codes and tokens are confined to test adapters.
final user = {
  'id': 12,
  'nickname': '합성 계정',
  'email': null,
  'points': 0,
  'animalCount': 0,
  'role': 'KEEPER',
};
Map<String, Object> consent(bool accepted) => {
  'privacy': accepted,
  'photoAnalysis': accepted,
  'keepOriginal': false,
  'notification': false,
};
ResponseBody ok(Object? data) => ResponseBody.fromString(
  jsonEncode({'success': true, 'data': data, 'error': null}),
  200,
  headers: {
    Headers.contentTypeHeader: ['application/json'],
  },
);

class Gateway implements OAuthGateway {
  int calls = 0, signsOut = 0;
  Object? error;
  Completer<OAuthAuthorization>? pending;
  String redirectUri = 'https://approved.example.test/callback';
  @override
  Future<OAuthAuthorization> authorize(OAuthProvider provider) async {
    calls++;
    if (error != null) throw error!;
    return pending?.future ??
        Future.value(
          OAuthAuthorization(
            provider: provider,
            code: 'synthetic-server-code',
            redirectUri: redirectUri,
          ),
        );
  }

  @override
  Future<void> signOut() async {
    signsOut++;
  }
}

class Store extends foundation.MemoryStore {
  bool failClear = false;
  @override
  Future<void> clear() async {
    if (failClear) throw const ApiException(ApiFailureKind.secureStorage);
    await super.clear();
  }
}

class Harness {
  Harness({bool stored = false}) {
    if (stored) store.value = foundation.pair('stored');
    public = ApiClient(
      configuration: foundation.configuration,
      adapter: publicAdapter,
    );
    runtime = AuthRuntime(
      configuration: foundation.configuration,
      publicClient: public,
      store: store,
      adapter: privateAdapter,
    );
    controller = AuthController(runtime, gateway);
    addTearDown(() {
      controller.dispose();
      runtime.dispose();
      public.close();
    });
  }
  final store = Store(), gateway = Gateway();
  bool requiredAccepted = true, newUser = false;
  bool logoutFails = false;
  bool rejectLogoutAndRefresh = false;
  Object? profileError;
  Completer<ResponseBody>? pendingMe, pendingConsents;
  final consentStarted = Completer<void>();
  late final publicAdapter = foundation.AuthAdapter(
    (o) => switch (o.path) {
      '/api/v1/auth/oauth/callback' => ok({
        'accessToken': 'synthetic-access',
        'refreshToken': 'synthetic-refresh',
        'isNewUser': newUser,
        'user': {'id': 12, 'nickname': '합성 계정'},
      }),
      '/api/v1/auth/reissue' =>
        rejectLogoutAndRefresh
            ? foundation.denied()
            : ok({
                'accessToken': 'rotated-access',
                'refreshToken': 'rotated-refresh',
              }),
      _ => throw StateError('Unexpected public path'),
    },
  );
  late final privateAdapter = foundation.AuthAdapter((o) {
    if (profileError != null) throw profileError!;
    switch (o.path) {
      case '/api/v1/auth/me':
        return pendingMe?.future ?? ok(user);
      case '/api/v1/auth/consents':
        if (o.method == 'PUT') {
          if (!consentStarted.isCompleted) consentStarted.complete();
          requiredAccepted = true;
          return pendingConsents?.future ?? ok(o.data);
        }
        return ok(consent(requiredAccepted));
      case '/api/v1/auth/logout':
        if (rejectLogoutAndRefresh) return foundation.denied();
        if (logoutFails) {
          throw DioException(
            requestOptions: o,
            type: DioExceptionType.connectionError,
          );
        }
        return ResponseBody.fromString('', 204);
      default:
        throw StateError('Unexpected private path');
    }
  });
  late final ApiClient public;
  late final AuthRuntime runtime;
  late final AuthController controller;
}

Future<void> host(
  WidgetTester t,
  Harness h, {
  Size size = const Size(390, 844),
  double scale = 1,
  List<AnimalSummary> animalRows = const [],
  LogRepository? logs,
}) async {
  await t.binding.setSurfaceSize(size);
  addTearDown(() => t.binding.setSurfaceSize(null));
  final list = AnimalListController(animals.Repo()..values = animalRows);
  addTearDown(list.dispose);
  void sync() => list.setSession(
    h.controller.canUseApis ? h.controller.sessionIdentity : null,
  );
  h.controller.addListener(sync);
  addTearDown(() => h.controller.removeListener(sync));
  await t.pumpWidget(
    AppApiScope(
      speciesRepository: animals.SpeciesRepo(),
      auth: h.controller,
      animalRepository: list.repository,
      animalListController: list,
      logRepository: logs,
      child: MaterialApp(
        theme: AppTheme.mist,
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(
            context,
          ).copyWith(textScaler: TextScaler.linear(scale)),
          child: child!,
        ),
        home: const AuthGate(),
      ),
    ),
  );
  await t.pumpAndSettle();
}

class TestLogRepository implements LogRepository {
  final deleted = <int>[];
  @override
  Future<void> deleteLog(int logId, {CancelToken? cancelToken}) async {
    deleted.add(logId);
  }

  @override
  Future<LogRecord> updateFeed(
    int logId,
    LogFeedUpdate request, {
    CancelToken? cancelToken,
  }) async => throw UnimplementedError();
  @override
  bool get canCreate => true;
  @override
  bool get canRead => true;
  final calls = <(int, LogRecordType?, int?)>[];

  @override
  Future<LogCreateResult> createFeed(
    LogCreateRequest request, {
    CancelToken? cancelToken,
  }) async => const LogCreateResult(id: 1);

  @override
  Future<LogListPage> loadLogs({
    required int animalId,
    LogRecordType? type,
    int? cursor,
    int size = 20,
    CancelToken? cancelToken,
  }) async {
    calls.add((animalId, type, cursor));
    if ((type == null || type == LogRecordType.feed) &&
        animalId == 42 &&
        !deleted.contains(105)) {
      return LogListPage(
        logs: [
          LogRecord(
            id: 105,
            type: LogRecordType.feed,
            date: '2026-12-30',
            food: '귀뚜라미',
            count: 5,
            refused: false,
            dusted: false,
            memo: '',
          ),
        ],
        nextCursor: null,
      );
    }
    return const LogListPage(logs: [], nextCursor: null);
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  test(
    'missing Google config and unconfirmed Kakao never initialize a provider',
    () async {
      final g = AndroidOAuthGateway(googleServerClientId: '');
      await expectLater(
        g.authorize(OAuthProvider.google),
        throwsA(isA<OAuthConfigurationRequired>()),
      );
      await expectLater(
        g.authorize(OAuthProvider.kakao),
        throwsA(isA<OAuthConfigurationRequired>()),
      );
    },
  );
  test(
    'native Google code is exchanged without redirectUri after backend 217',
    () async {
      final h = Harness();
      await h.controller.restore();
      h.gateway.redirectUri = '';
      await h.controller.login(OAuthProvider.google);
      expect(h.controller.phase, AuthPhase.ready);
      expect(h.publicAdapter.calls.single.data, {
        'provider': 'GOOGLE',
        'code': 'synthetic-server-code',
      });
      expect(h.store.value, isNotNull);
    },
  );
  for (final p in [OAuthProvider.google, OAuthProvider.kakao]) {
    test(
      'approved code exchange $p uses code, stores tokens and fetches profile/consents',
      () async {
        final h = Harness();
        await h.controller.restore();
        await h.controller.login(p);
        expect(h.controller.canUseApis, isTrue);
        expect(h.controller.isNewUser, isFalse);
        final request = h.publicAdapter.calls.single;
        expect(request.data, {
          'provider': p.name.toUpperCase(),
          'code': 'synthetic-server-code',
          'redirectUri': 'https://approved.example.test/callback',
        });
        expect(request.headers.containsKey('Authorization'), isFalse);
        expect(h.privateAdapter.calls.map((o) => o.path), [
          '/api/v1/auth/me',
          '/api/v1/auth/consents',
        ]);
        expect(h.store.value, isNotNull);
        expect(h.controller.user!.id, 12);
      },
    );
  }
  test('new user remains gated until explicit consent PUT succeeds', () async {
    final h = Harness()..requiredAccepted = false;
    h.newUser = true;
    await h.controller.restore();
    await h.controller.login(OAuthProvider.google);
    expect(h.controller.isNewUser, isTrue);
    expect(h.controller.canUseApis, isFalse);
    expect(h.controller.phase, AuthPhase.consent);
    await h.controller.saveConsents(
      const ConsentSubmission(
        privacy: true,
        photoAnalysis: true,
        keepOriginal: false,
        notification: false,
      ),
    );
    final request = h.privateAdapter.calls.last;
    expect(request.method, 'PUT');
    expect(request.data, consent(true));
    expect(h.controller.canUseApis, isTrue);
  });
  test('invalid required consents send no PUT', () async {
    final h = Harness()..requiredAccepted = false;
    await h.controller.restore();
    await h.controller.login(OAuthProvider.google);
    await h.controller.saveConsents(
      const ConsentSubmission(
        privacy: false,
        photoAnalysis: true,
        keepOriginal: false,
        notification: false,
      ),
    );
    expect(h.controller.phase, AuthPhase.consent);
    expect(h.privateAdapter.calls.where((o) => o.method == 'PUT'), isEmpty);
  });
  test('duplicate consent submission shares a single UI operation', () async {
    final h = Harness()..requiredAccepted = false;
    h.pendingConsents = Completer<ResponseBody>();
    await h.controller.restore();
    await h.controller.login(OAuthProvider.google);
    const v = ConsentSubmission(
      privacy: true,
      photoAnalysis: true,
      keepOriginal: false,
      notification: false,
    );
    final first = h.controller.saveConsents(v);
    await h.controller.saveConsents(v);
    await h.consentStarted.future;
    expect(h.privateAdapter.calls.where((o) => o.method == 'PUT').length, 1);
    h.pendingConsents!.complete(ok(consent(true)));
    await first;
    expect(h.controller.canUseApis, isTrue);
  });
  test('empty store does not send profile or protected requests', () async {
    final h = Harness();
    await h.controller.restore();
    expect(h.controller.phase, AuthPhase.signedOut);
    expect(h.privateAdapter.calls, isEmpty);
  });
  test(
    'stored session restores actual profile/consent contract and fresh opaque identity',
    () async {
      final h = Harness(stored: true);
      await h.controller.restore();
      expect(h.controller.user!.nickname, '합성 계정');
      final old = h.controller.sessionIdentity;
      await h.controller.restore();
      expect(identical(old, h.controller.sessionIdentity), isFalse);
    },
  );
  test(
    'profile transport failure keeps tokens for explicit retry, never claims expiration',
    () async {
      final h = Harness(stored: true);
      h.profileError = const ApiException(ApiFailureKind.connection);
      await h.controller.restore();
      expect(h.controller.phase, AuthPhase.error);
      expect(h.store.value, isNotNull);
      expect(h.controller.user, isNull);
      h.profileError = null;
      await h.controller.restore();
      expect(h.controller.canUseApis, isTrue);
    },
  );
  test('cancel and sanitized provider failure do not call callback', () async {
    final h = Harness();
    await h.controller.restore();
    h.gateway.error = const OAuthCancelled();
    await h.controller.login(OAuthProvider.google);
    expect(h.controller.phase, AuthPhase.signedOut);
    h.gateway.error = StateError('must-not-leak');
    await h.controller.login(OAuthProvider.google);
    expect(h.controller.message, isNot(contains('must-not-leak')));
    expect(h.publicAdapter.calls, isEmpty);
  });
  test(
    'duplicate login and logout during provider flow reject late authorization',
    () async {
      final h = Harness();
      await h.controller.restore();
      h.gateway.pending = Completer<OAuthAuthorization>();
      final first = h.controller.login(OAuthProvider.google);
      await h.controller.login(OAuthProvider.google);
      expect(h.gateway.calls, 1);
      await h.controller.logout();
      h.gateway.pending!.complete(
        const OAuthAuthorization(
          provider: OAuthProvider.google,
          code: 'synthetic-late',
          redirectUri: 'https://approved.example.test/callback',
        ),
      );
      await first;
      expect(h.publicAdapter.calls, isEmpty);
      expect(h.store.value, isNull);
    },
  );
  test(
    'logout clears local session and provider even when server request fails',
    () async {
      final h = Harness(stored: true);
      await h.controller.restore();
      h.logoutFails = true;
      await h.controller.logout();
      expect(h.store.value, isNull);
      expect(h.controller.sessionIdentity, isNull);
      expect(h.controller.user, isNull);
      expect(h.gateway.signsOut, 1);
      expect(h.controller.message, contains('서버 로그아웃은 확인하지 못했습니다'));
    },
  );
  test(
    'secure deletion failure blocks sign-in until explicit cleanup succeeds',
    () async {
      final h = Harness(stored: true);
      await h.controller.restore();
      h.store.failClear = true;
      await h.controller.logout();
      expect(h.controller.cleanupRequired, isTrue);
      await h.controller.login(OAuthProvider.google);
      expect(h.gateway.calls, 0);
      h.store.failClear = false;
      await h.controller.logout();
      expect(h.controller.cleanupRequired, isFalse);
      expect(h.store.value, isNull);
    },
  );
  test(
    'late profile completion after logout cannot restore the prior user',
    () async {
      final h = Harness(stored: true);
      h.pendingMe = Completer<ResponseBody>();
      final p = h.controller.restore();
      await Future<void>.delayed(Duration.zero);
      await h.controller.logout();
      h.pendingMe!.complete(ok(user));
      await p;
      expect(h.controller.user, isNull);
      expect(h.controller.canUseApis, isFalse);
    },
  );
  test('OAuth objects redact transient code', () {
    const a = OAuthAuthorization(
      provider: OAuthProvider.google,
      code: 'never-print',
      redirectUri: '',
    );
    expect(a.toString(), isNot(contains('never-print')));
  });
  test(
    'expiry inside logout does not permit a new login before local cleanup',
    () async {
      final h = Harness(stored: true);
      await h.controller.restore();
      h.rejectLogoutAndRefresh = true;
      var sawPrematureSignIn = false;
      final expired = h.runtime.onExpired!;
      h.runtime.onExpired = () {
        expired();
        expect(h.controller.phase, AuthPhase.signingOut);
        unawaited(h.controller.login(OAuthProvider.google));
        sawPrematureSignIn = h.gateway.calls > 0;
      };
      await h.controller.logout();
      expect(sawPrematureSignIn, isFalse);
      expect(h.controller.phase, AuthPhase.signedOut);
      expect(h.store.value, isNull);
    },
  );
  test(
    'logout after 401 revokes the newly rotated refresh token, not the old one',
    () async {
      final store = Store()..value = foundation.pair('old');
      final publicAdapter = foundation.AuthAdapter(
        (_) => ok({
          'accessToken': 'synthetic-new-access',
          'refreshToken': 'synthetic-new-refresh',
        }),
      );
      final public = ApiClient(
        configuration: foundation.configuration,
        adapter: publicAdapter,
      );
      var attempts = 0;
      final private = foundation.AuthAdapter((o) {
        attempts++;
        if (attempts == 1) return foundation.denied();
        expect(o.data, {'refreshToken': 'synthetic-new-refresh'});
        return ResponseBody.fromString('', 204);
      });
      final runtime = AuthRuntime(
        configuration: foundation.configuration,
        publicClient: public,
        store: store,
        adapter: private,
      );
      addTearDown(() {
        public.close();
        runtime.dispose();
      });
      await runtime.repository.logout(store.value!.refreshToken);
      expect(attempts, 2);
      expect(publicAdapter.calls.length, 1);
    },
  );
  testWidgets(
    'ordinary app restores home and logout removes nested private routes',
    (t) async {
      final h = Harness(stored: true);
      await host(t, h);
      expect(find.byType(HomeScreen), findsWidgets);
      unawaited(h.controller.logout());
      await t.pumpAndSettle();
      expect(find.byType(LoginScreen), findsOneWidget);
      expect(find.byType(HomeScreen), findsNothing);
    },
  );
  testWidgets(
    'ordinary new-user app shows existing consent UI and enters home after PUT',
    (t) async {
      final h = Harness(stored: true)..requiredAccepted = false;
      await host(t, h);
      expect(find.byType(PrivacyConsentSheet), findsOneWidget);
      await t.tap(find.byKey(const ValueKey('consent_all')));
      await t.pumpAndSettle();
      await t.ensureVisible(find.byKey(const ValueKey('consent_continue')));
      await t.pumpAndSettle();
      await t.tap(find.byKey(const ValueKey('consent_continue')));
      await t.pumpAndSettle();
      expect(find.byType(HomeScreen), findsWidgets);
    },
  );
  testWidgets(
    'home My tab opens real account info without a sample provider or join date',
    (t) async {
      final h = Harness(stored: true);
      await host(t, h);
      await t.tap(find.text('마이'));
      await t.pumpAndSettle();
      expect(find.byType(AccountManagementScreen), findsOneWidget);
      expect(find.text('합성 계정'), findsOneWidget);
      expect(find.textContaining('2025년 9월 6일'), findsNothing);
      await t.binding.handlePopRoute();
      await t.pumpAndSettle();
      expect(find.byType(AccountManagementScreen), findsNothing);
      await t.tap(find.text('마이'));
      await t.pumpAndSettle();
      expect(find.byType(AccountManagementScreen), findsOneWidget);
      unawaited(h.controller.logout());
      await t.pumpAndSettle();
      expect(find.byType(AccountManagementScreen), findsNothing);
      expect(find.byType(LoginScreen), findsOneWidget);
      await t.binding.handlePopRoute();
      await t.pumpAndSettle();
      expect(find.byType(AccountManagementScreen), findsNothing);
    },
  );
  testWidgets(
    'ordinary Records tab opens authenticated server-backed list and filters actual pet',
    (t) async {
      final h = Harness(stored: true);
      final logs = TestLogRepository();
      const pets = [
        AnimalSummary(
          id: 42,
          name: '욱이',
          species: '레오파드 게코',
          feed: AnimalFeed(status: AnimalFeedStatus.upcoming),
          alertCount: 0,
        ),
        AnimalSummary(
          id: 43,
          name: '치토',
          species: '비어디드 드래곤',
          feed: AnimalFeed(status: AnimalFeedStatus.noRecord),
          alertCount: 0,
        ),
      ];
      await host(t, h, animalRows: pets, logs: logs);

      await t.tap(find.text('기록'));
      await t.pumpAndSettle();
      expect(find.byType(RecordsListScreen), findsOneWidget);
      expect(find.text('욱이'), findsOneWidget);
      expect(find.text('귀뚜라미 5마리'), findsOneWidget);
      expect(logs.calls.first, (42, null, null));

      await t.tap(find.text('귀뚜라미 5마리'));
      await t.pumpAndSettle();
      await t.tap(find.text('삭제'));
      await t.pumpAndSettle();
      expect(find.text('기록을 삭제할까요?'), findsOneWidget);
      await t.tap(find.text('취소'));
      await t.pumpAndSettle();
      expect(logs.deleted, isEmpty);
      await t.tap(find.text('귀뚜라미 5마리'));
      await t.pumpAndSettle();
      await t.tap(find.text('삭제'));
      await t.pumpAndSettle();
      await t.tap(find.text('삭제'));
      await t.pumpAndSettle();
      expect(logs.deleted, [105]);
      expect(find.text('귀뚜라미 5마리'), findsNothing);

      await t.tap(find.byKey(const ValueKey('records_filter_weight')));
      await t.pumpAndSettle();
      expect(logs.calls.last, (42, LogRecordType.weight, null));
      expect(find.text('아직 기록이 없어요'), findsOneWidget);

      await t.tap(find.byKey(const ValueKey('records_pet_filter')));
      await t.pumpAndSettle();
      await t.tap(find.byKey(const ValueKey('records_animal_option_43')));
      await t.pumpAndSettle();
      expect(logs.calls.last, (43, LogRecordType.weight, null));
      expect(find.text('치토'), findsOneWidget);
      expect(find.text('전체 친구'), findsNothing);
    },
  );
  for (final size in [
    const Size(390, 844),
    const Size(360, 800),
    const Size(320, 640),
  ]) {
    for (final scale in [1.0, 1.5, 2.0]) {
      testWidgets('login error layout $size text $scale', (t) async {
        final h = Harness();
        await host(t, h, size: size, scale: scale);
        h.gateway.error = const OAuthConfigurationRequired('로그인 설정을 확인해 주세요.');
        await h.controller.login(OAuthProvider.google);
        await t.pumpAndSettle();
        expect(t.takeException(), isNull);
      });
    }
  }
}
