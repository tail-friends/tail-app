import 'dart:async';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tail_friends/core/network/app_api_scope.dart';
import 'package:tail_friends/features/auth/data/auth_dto.dart';
import 'package:tail_friends/features/auth/presentation/auth_controller.dart';
import 'package:tail_friends/features/habitat/data/enclosure_repository.dart';
import 'package:tail_friends/features/habitat/presentation/enclosure_list_screen.dart';
import 'package:tail_friends/features/pets/data/animal_repository.dart';
import 'package:tail_friends/features/auth/presentation/login_screen.dart';
import '../../core/auth/auth_session_test.dart' as foundation;
import '../pets/animal_list_api_test.dart' as animals;
import '../habitat/enclosure_list_api_test.dart' as enclosures;
import 'oauth_app_flow_test.dart' as flow;

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('Google permits omitted/empty redirect; Kakao keeps its contract', () {
    for (final uri in <String?>[null, '']) {
      final request = OAuthLoginRequest(
        provider: OAuthProvider.google,
        code: 'synthetic-server-code',
        redirectUri: uri,
      );
      expect(request.toJson().containsKey('redirectUri'), uri != null);
      if (uri != null) expect(request.toJson()['redirectUri'], '');
      expect(
        () => OAuthLoginRequest(
          provider: OAuthProvider.kakao,
          code: 'synthetic-server-code',
          redirectUri: uri,
        ),
        throwsArgumentError,
      );
    }
    expect(
      () => OAuthLoginRequest(provider: OAuthProvider.google, code: ' '),
      throwsArgumentError,
    );
  });

  test(
    'app DI gates both repositories, uses bearer, clears both on logout',
    () async {
      final store = foundation.MemoryStore();
      final gateway = flow.Gateway()..redirectUri = '';
      final public = foundation.AuthAdapter((o) {
        expect(o.path, '/api/v1/auth/oauth/callback');
        expect(o.data, {'provider': 'GOOGLE', 'code': 'synthetic-server-code'});
        expect(o.headers.containsKey('Authorization'), isFalse);
        expect(o.headers.containsKey('X-Client-Type'), isFalse);
        return flow.ok({
          'accessToken': 'synthetic-access',
          'refreshToken': 'synthetic-refresh',
          'isNewUser': false,
          'user': {'id': 12, 'nickname': '합성 계정'},
        });
      });
      final private = foundation.AuthAdapter((o) {
        expect(o.headers['Authorization'], 'Bearer synthetic-access');
        return switch (o.path) {
          '/api/v1/auth/me' => flow.ok(flow.user),
          '/api/v1/auth/consents' => flow.ok(flow.consent(true)),
          '/api/v1/animals' => flow.ok(animals.fixture()['data']),
          '/api/v1/enclosures' => flow.ok({
            'enclosures': [enclosures.builtIn(), enclosures.photo()],
          }),
          '/api/v1/auth/logout' => ResponseBody.fromString('', 204),
          _ => throw StateError('Unexpected contract path'),
        };
      });
      final app = AppApiDependencies(
        configuration: foundation.configuration,
        tokenStore: store,
        oauthGateway: gateway,
        publicAdapter: public,
        authenticatedAdapter: private,
      );
      addTearDown(app.dispose);
      final list = app.animalListController;
      final habitats = app.enclosureListController!;
      await app.auth!.restore();
      await expectLater(
        app.animalRepository!.load(),
        throwsA(isA<AnimalAuthenticationRequired>()),
      );
      await expectLater(
        app.enclosureRepository!.load(),
        throwsA(isA<EnclosureAuthenticationRequired>()),
      );
      expect(private.calls, isEmpty);
      await app.auth!.login(OAuthProvider.google);
      expect(app.auth!.canUseApis, isTrue);
      expect(identical(habitats.sessionIdentity, list.sessionIdentity), isTrue);
      await list.load();
      await habitats.load();
      expect(list.animals.map((a) => a.id), [11, 29]);
      expect(habitats.items.map((a) => a.id), [101, 207]);
      await app.auth!.logout();
      expect(store.value, isNull);
      expect(list.animals, isEmpty);
      expect(list.sessionIdentity, isNull);
      expect(habitats.items, isEmpty);
      expect(habitats.sessionIdentity, isNull);
      expect(gateway.signsOut, 1);
      final before = private.calls.length;
      await list.load();
      await habitats.load();
      expect(private.calls.length, before);
    },
  );

  testWidgets('Google button uses native code and enters existing home', (
    t,
  ) async {
    final h = flow.Harness();
    h.gateway.redirectUri = '';
    await flow.host(t, h);
    final button = find.byKey(const ValueKey('login_google_button'));
    await t.ensureVisible(button);
    await t.tap(button);
    await t.pumpAndSettle();
    expect(h.gateway.calls, 1);
    expect(h.controller.canUseApis, isTrue);
    expect(find.byType(LoginScreen), findsNothing);
    expect(h.publicAdapter.calls.single.data, isNot(contains('redirectUri')));
  });

  test(
    'callback rejection leaves no session; explicit login retry can recover',
    () async {
      var rejected = true;
      final store = foundation.MemoryStore();
      final public = foundation.AuthAdapter(
        (_) => rejected
            ? ResponseBody.fromString(
                '{"success":false,"data":null,"error":{"code":"INVALID_INPUT","message":"synthetic"}}',
                400,
                headers: {
                  Headers.contentTypeHeader: ['application/json'],
                },
              )
            : flow.ok({
                'accessToken': 'synthetic-access',
                'refreshToken': 'synthetic-refresh',
                'isNewUser': false,
                'user': {'id': 12, 'nickname': '합성 계정'},
              }),
      );
      final private = foundation.AuthAdapter(
        (o) => flow.ok(o.path.endsWith('/me') ? flow.user : flow.consent(true)),
      );
      final app = AppApiDependencies(
        configuration: foundation.configuration,
        tokenStore: store,
        oauthGateway: flow.Gateway()..redirectUri = '',
        publicAdapter: public,
        authenticatedAdapter: private,
      );
      addTearDown(app.dispose);
      await app.auth!.restore();
      await app.auth!.login(OAuthProvider.google);
      expect(app.auth!.phase, AuthPhase.error);
      expect(store.value, isNull);
      expect(private.calls, isEmpty);
      expect(app.animalRepository!.canRead, isFalse);
      expect(app.enclosureRepository!.canRead, isFalse);
      rejected = false;
      await app.auth!.login(OAuthProvider.google);
      expect(public.calls.length, 2);
      expect(app.auth!.canUseApis, isTrue);
    },
  );

  testWidgets(
    'enclosure named route stays inside the revocable session navigator',
    (t) async {
      final h = flow.Harness(stored: true);
      await flow.host(t, h);
      final home = find.text('마이');
      unawaited(Navigator.of(t.element(home)).pushNamed<void>('/enclosures'));
      await t.pumpAndSettle();
      expect(find.byType(EnclosureListScreen), findsOneWidget);
      unawaited(h.controller.logout());
      await t.pumpAndSettle();
      expect(find.byType(EnclosureListScreen), findsNothing);
      expect(find.byType(LoginScreen), findsOneWidget);
      await t.binding.handlePopRoute();
      await t.pumpAndSettle();
      expect(find.byType(EnclosureListScreen), findsNothing);
    },
  );
}
