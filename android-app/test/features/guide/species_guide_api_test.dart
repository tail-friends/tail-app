import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tail_friends/core/design_system/design_system.dart';
import 'package:tail_friends/core/network/api_client.dart';
import 'package:tail_friends/core/network/api_configuration.dart';
import 'package:tail_friends/core/network/api_exception.dart';
import 'package:tail_friends/core/network/app_api_scope.dart';
import 'package:tail_friends/features/pets/data/species_repository.dart';
import 'package:tail_friends/features/pets/domain/species.dart';
import 'package:tail_friends/features/auth/presentation/login_screen.dart';
import 'package:tail_friends/features/guide/data/species_guide_repository.dart';
import 'package:tail_friends/features/guide/presentation/husbandry_guide_screen.dart';

class _Adapter implements HttpClientAdapter {
  _Adapter(this.data, {this.status = 200});
  final Object? data;
  final int status;
  RequestOptions? request;
  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? stream,
    Future<void>? cancel,
  ) async {
    request = options;
    return ResponseBody.fromString(
      jsonEncode(data),
      status,
      headers: {
        Headers.contentTypeHeader: ['application/json'],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}

class _Repo implements SpeciesGuideRepository {
  _Repo(this.value);
  SpeciesGuide value;
  bool fail = false;
  Completer<SpeciesGuide>? pending;
  CancelToken? token;
  int calls = 0;
  final ids = <int>[];
  @override
  Future<SpeciesGuide> load(
    int id, {
    GuideSection? section,
    CancelToken? cancelToken,
  }) async {
    calls++;
    ids.add(id);
    token = cancelToken;
    if (fail) throw StateError('synthetic');
    return pending == null ? value : pending!.future;
  }
}

class _Species implements SpeciesRepository {
  @override
  Future<List<Species>> load({CancelToken? cancelToken}) async => const [
    Species(id: 1, name: '레오파드 게코', shape: 'gecko', category: 'reptile'),
  ];
}

void main() {
  test('server missing-species error keeps its status and ErrorCode', () async {
    final client = ApiClient(
      configuration: ApiConfiguration(
        environment: ApiEnvironment.development,
        baseUrl: Uri.parse('https://fixture.example.test'),
      ),
      adapter: _Adapter({
        'success': false,
        'data': null,
        'error': {'code': 'SPECIES_NOT_FOUND', 'message': 'synthetic'},
      }, status: 404),
    );
    addTearDown(client.close);
    await expectLater(
      ApiSpeciesGuideRepository(client).load(1),
      throwsA(
        isA<ApiException>()
            .having((e) => e.statusCode, 'status', 404)
            .having((e) => e.serverError?.code, 'code', 'SPECIES_NOT_FOUND'),
      ),
    );
  });
  late Map<String, dynamic> fixture;
  setUp(() {
    fixture =
        jsonDecode(
              File(
                'test/fixtures/species/guide-development-20261209.json',
              ).readAsStringSync(),
            )
            as Map<String, dynamic>;
  });
  testWidgets(
    'public guide route selects server species ID, keeps login and returns safely',
    (tester) async {
      final repo = _Repo(SpeciesGuide.fromJson(fixture['data']));
      final nav = GlobalKey<NavigatorState>();
      await tester.pumpWidget(
        AppApiScope(
          speciesRepository: _Species(),
          guideRepository: repo,
          child: MaterialApp(
            navigatorKey: nav,
            theme: AppTheme.mist,
            home: const LoginScreen(),
            routes: {
              '/species-guide': (_) => const HusbandryGuideScreen.service(),
            },
          ),
        ),
      );
      nav.currentState!.pushNamed('/species-guide');
      await tester.pumpAndSettle();
      expect(repo.calls, 0);
      await tester.tap(find.byKey(const ValueKey('guide_species_select')));
      await tester.pumpAndSettle();
      await tester.tap(
        find.byKey(const ValueKey('pet_species_option_레오파드 게코')),
      );
      await tester.pumpAndSettle();
      final confirm = find.byKey(const ValueKey('pet_species_confirm_button'));
      await tester.ensureVisible(confirm);
      await tester.tap(confirm);
      await tester.pumpAndSettle();
      expect(repo.ids, [1]);
      expect(find.text('고기'), findsOneWidget);
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(find.byType(LoginScreen), findsOneWidget);
    },
  );
  test(
    'captured public response parses exact identity, dates, original text and sections',
    () {
      final guide = SpeciesGuide.fromJson(fixture['data']);
      expect(guide.speciesId, 1);
      expect(guide.name, '레오파드 게코');
      expect(guide.sections.map((s) => s.key), GuideSection.values);
      expect(
        guide.sections.first.body,
        (fixture['data']['sections'] as List).first['body'],
      );
    },
  );
  test(
    'GET uses server ID and exact section enum; null and wrong IDs rejected',
    () async {
      for (final payload in [
        fixture,
        {'success': true, 'data': null, 'error': null},
        {
          'success': true,
          'data': {...fixture['data'] as Map<String, dynamic>, 'speciesId': 2},
          'error': null,
        },
      ]) {
        final adapter = _Adapter(payload);
        final client = ApiClient(
          configuration: ApiConfiguration(
            environment: ApiEnvironment.development,
            baseUrl: Uri.parse('https://fixture.example.test'),
          ),
          adapter: adapter,
        );
        final repo = ApiSpeciesGuideRepository(client);
        if (identical(payload, fixture)) {
          expect((await repo.load(1, section: GuideSection.feed)).speciesId, 1);
          expect(adapter.request!.method, 'GET');
          expect(adapter.request!.path, '/api/v1/species/1/guide');
          expect(adapter.request!.queryParameters, {'section': 'FEED'});
          expect(adapter.request!.headers.containsKey('Authorization'), false);
        } else {
          await expectLater(repo.load(1), throwsA(isA<ApiException>()));
        }
        await expectLater(repo.load(0), throwsArgumentError);
        client.close();
      }
    },
  );
  test(
    'malformed dates and duplicate sections are not shown as valid data',
    () {
      final data = fixture['data'] as Map<String, dynamic>;
      final section = (data['sections'] as List).first as Map<String, dynamic>;
      for (final sections in [
        [section, section],
        [
          {...section, 'updatedAt': '2026-02-30'},
        ],
      ]) {
        expect(
          () => SpeciesGuide.fromJson({...data, 'sections': sections}),
          throwsFormatException,
        );
      }
    },
  );
  Future<void> open(WidgetTester tester, _Repo repo, {double scale = 1}) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.mist,
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(
            context,
          ).copyWith(textScaler: TextScaler.linear(scale)),
          child: child!,
        ),
        home: HusbandryGuideScreen.service(speciesId: 1, repository: repo),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 50));
  }

  testWidgets(
    'service shows server text and date without Preview author/sample copy',
    (tester) async {
      await open(tester, _Repo(SpeciesGuide.fromJson(fixture['data'])));
      expect(find.text('레오파드 게코'), findsOneWidget);
      expect(find.text('2026.12.08 수정'), findsOneWidget);
      expect(find.textContaining('관리자 작성'), findsNothing);
      expect(find.text('고기'), findsOneWidget);
      expect(find.byKey(const ValueKey('guide_3')), findsOneWidget);
    },
  );
  testWidgets(
    'failure and retry; empty guide does not fall back to Figma sample',
    (tester) async {
      final repo = _Repo(
        SpeciesGuide.fromJson({
          ...fixture['data'] as Map<String, dynamic>,
          'sections': [],
        }),
      )..fail = true;
      await open(tester, repo);
      expect(find.byKey(const ValueKey('guide_error')), findsOneWidget);
      expect(find.byKey(const ValueKey('guide_0')), findsNothing);
      repo.fail = false;
      await tester.tap(find.byKey(const ValueKey('guide_retry')));
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('guide_empty')), findsOneWidget);
      expect(repo.calls, 2);
    },
  );
  testWidgets(
    'loading is cancellable when screen is removed and late response is ignored',
    (tester) async {
      final repo = _Repo(SpeciesGuide.fromJson(fixture['data']))
        ..pending = Completer<SpeciesGuide>();
      await open(tester, repo);
      expect(find.byKey(const ValueKey('guide_loading')), findsOneWidget);
      await tester.pumpWidget(const SizedBox());
      expect(repo.token!.isCancelled, true);
      repo.pending!.complete(repo.value);
      await tester.pump();
      expect(tester.takeException(), isNull);
    },
  );
  for (final size in [
    const Size(390, 844),
    const Size(360, 800),
    const Size(320, 640),
  ]) {
    for (final scale in [1.0, 1.5, 2.0]) {
      testWidgets('service scroll $size / $scale', (tester) async {
        tester.view.physicalSize = size;
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);
        await open(
          tester,
          _Repo(SpeciesGuide.fromJson(fixture['data'])),
          scale: scale,
        );
        await tester.drag(
          find.byKey(const ValueKey('content_scroll')),
          const Offset(0, -1000),
        );
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
      });
    }
  }
}
