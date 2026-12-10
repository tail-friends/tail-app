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
import 'package:tail_friends/features/pets/data/animal_detail_dto.dart';
import 'package:tail_friends/features/pets/data/animal_repository.dart';
import 'package:tail_friends/features/pets/domain/animal_detail.dart';
import 'package:tail_friends/features/pets/presentation/animal_detail_controller.dart';
import 'package:tail_friends/features/pets/presentation/animal_detail_screen.dart';
import 'package:tail_friends/features/pets/presentation/animal_list_controller.dart';
import 'package:tail_friends/features/pets/presentation/animal_list_screen.dart';
import 'package:tail_friends/features/pets/presentation/pet_detail_main_screen.dart';
import 'package:tail_friends/features/home/presentation/home_screen.dart';
import 'package:tail_friends/features/guide/data/species_guide_repository.dart';
import 'package:tail_friends/features/guide/presentation/husbandry_guide_screen.dart';
import 'animal_list_api_test.dart' as list_test;

Map<String, dynamic> envelope() =>
    jsonDecode(
          File('test/fixtures/animals/detail-contract.json').readAsStringSync(),
        )
        as Map<String, dynamic>;
Map<String, dynamic> full() {
  final d = envelope()['data'] as Map<String, dynamic>;
  d['sex'] = 'MALE';
  d['hatchDate'] = '2024-07-12';
  d['feed'] = {
    'status': 'UPCOMING',
    'lastDate': '2026-12-08',
    'nextDate': '2026-12-12',
    'daysLeft': 3,
  };
  d['shed'] = {
    'lastDate': '2026-12-01',
    'complete': true,
    'avgIntervalDays': 21,
    'predictedDate': '2026-12-22',
    'inBluePhase': false,
  };
  d['weight'] = {'latest': 61.2, 'diff': -1.2};
  d['cooling'] = {'startDate': '2026-12-20', 'endDate': null};
  d['character'] = {
    'shape': 'gecko',
    'patternType': 'spots',
    'colors': {
      'body': '#123456',
      'pattern': '#234567',
      'belly': '#345678',
      'eye': '#456789',
    },
    'home': 'forest',
    'enclosureId': null,
  };
  d['alerts'] = [
    {
      'id': 4,
      'animalId': 11,
      'type': 'REFUSAL_ALERT',
      'message': '합성 경고 메시지',
      'status': 'OPEN',
      'createdAt': '2026-12-09T00:00:00Z',
    },
  ];
  d['mood'] = 'UNWELL';
  return d;
}

AnimalDetail model(int id) {
  final d = full();
  d['id'] = id;
  d['name'] = '상세 $id';
  d['alerts'][0]['animalId'] = id;
  return AnimalDetailDto.fromJson(d).toDomain();
}

class Repo extends list_test.Repo {
  int details = 0;
  final ids = <int>[];
  final detailTokens = <CancelToken?>[];
  final requestsById = <Completer<AnimalDetail>>[];
  bool pendingDetails = false;
  @override
  Future<AnimalDetail> detail(int animalId, {CancelToken? cancelToken}) async {
    details++;
    ids.add(animalId);
    detailTokens.add(cancelToken);
    if (error != null) throw error!;
    if (!pendingDetails) return model(animalId);
    final c = Completer<AnimalDetail>();
    requestsById.add(c);
    return c.future;
  }
}

class Adapter implements HttpClientAdapter {
  Adapter(this.data, {this.status = 200});
  final Object? data;
  final int status;
  int calls = 0;
  RequestOptions? request;
  @override
  Future<ResponseBody> fetch(
    RequestOptions o,
    Stream<Uint8List>? s,
    Future<void>? c,
  ) async {
    calls++;
    request = o;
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

class Guide implements SpeciesGuideRepository {
  final ids = <int>[];
  @override
  Future<SpeciesGuide> load(
    int speciesId, {
    GuideSection? section,
    CancelToken? cancelToken,
  }) async {
    ids.add(speciesId);
    return SpeciesGuide.fromJson({
      'speciesId': speciesId,
      'name': '선택된 계약 종',
      'sections': [],
    });
  }
}

Future<void> host(
  WidgetTester t,
  Repo r,
  AnimalListController list, {
  Widget? home,
  Guide? guide,
  Size size = const Size(390, 844),
  double scale = 1,
}) async {
  t.view.physicalSize = size;
  t.view.devicePixelRatio = 1;
  addTearDown(t.view.resetPhysicalSize);
  addTearDown(t.view.resetDevicePixelRatio);
  await t.pumpWidget(
    AppApiScope(
      speciesRepository: list_test.SpeciesRepo(),
      animalRepository: r,
      animalListController: list,
      guideRepository: guide,
      child: MaterialApp(
        theme: AppTheme.mist,
        home: Builder(
          builder: (c) => MediaQuery(
            data: MediaQuery.of(
              c,
            ).copyWith(textScaler: TextScaler.linear(scale)),
            child: home ?? const AnimalDetailScreen(animalId: 11),
          ),
        ),
      ),
    ),
  );
  if (r.pendingDetails) {
    await t.pump();
    await t.pump();
  } else {
    await t.pumpAndSettle();
  }
}

AnimalListController listController(Repo r, {bool signedIn = true}) {
  final c = AnimalListController(r);
  if (signedIn) c.setSession(Object());
  addTearDown(c.dispose);
  return c;
}

AnimalDetailController controller(Repo r, AnimalListController list) {
  final c = AnimalDetailController(r, list);
  addTearDown(c.dispose);
  return c;
}

void main() {
  test('parses nullable detail and leaves absent data unmanufactured', () {
    final d = AnimalDetailDto.fromJson(envelope()['data']).toDomain();
    expect(d.id, 11);
    expect(d.morph, isNull);
    expect(d.character, isNull);
    expect(d.cooling, isNull);
    expect(d.weight.latest, isNull);
    expect(d.shed.lastDate, isNull);
    expect(d.alerts, isEmpty);
    expect(d.sex, AnimalSex.unknown);
    expect(d.mood, AnimalMood.normal);
  });
  test('parses all nested response values, enums and decimals', () {
    final d = AnimalDetailDto.fromJson(full()).toDomain();
    expect(d.weight.latest, 61.2);
    expect(d.weight.diff, -1.2);
    expect(d.feed.nextDate, '2026-12-12');
    expect(d.shed.predictedDate, '2026-12-22');
    expect(d.character!.shape, CharacterShape.gecko);
    expect(d.character!.home, AnimalHome.forest);
    expect(d.cooling!.endDate, isNull);
    expect(d.alerts.single.createdAt.isUtc, isTrue);
    expect(() => d.alerts.add(d.alerts.first), throwsUnsupportedError);
    expect(() => d.character!.colors['body'] = 'x', throwsUnsupportedError);
  });
  for (final entry in <String, Object?>{
    'id': 0,
    'name': null,
    'species': ' ',
    'sex': 'ALIEN',
    'mood': 'GUESS',
    'feedIntervalDays': 61,
    'hatchDate': '2026-02-30',
    'memo': 2,
    'feed': null,
    'shed': null,
    'weight': null,
    'alerts': null,
  }.entries) {
    test('rejects invalid detail ${entry.key}', () {
      final d = full();
      d[entry.key] = entry.value;
      expect(() => AnimalDetailDto.fromJson(d), throwsFormatException);
    });
  }
  test('rejects nested IDs/enums/dates and unknown shape', () {
    var d = full();
    d['alerts'][0]['animalId'] = 29;
    expect(() => AnimalDetailDto.fromJson(d), throwsFormatException);
    d = full();
    d['alerts'][0]['type'] = 'GUESS';
    expect(() => AnimalDetailDto.fromJson(d), throwsFormatException);
    d = full();
    d['alerts'][0]['createdAt'] = 'not-a-time';
    expect(() => AnimalDetailDto.fromJson(d), throwsFormatException);
    d = full();
    d['alerts'].add(d['alerts'][0]);
    expect(() => AnimalDetailDto.fromJson(d), throwsFormatException);
    d = full();
    d['character']['shape'] = 'dragon';
    expect(() => AnimalDetailDto.fromJson(d), throwsFormatException);
    d = full();
    d['cooling']['startDate'] = null;
    expect(() => AnimalDetailDto.fromJson(d), throwsFormatException);
  });
  test('nullable sex, memo and saved photo enclosure are preserved', () {
    final d = full();
    d['sex'] = null;
    d['memo'] = null;
    d['character']['home'] = null;
    d['character']['enclosureId'] = 37;
    final v = AnimalDetailDto.fromJson(d).toDomain();
    expect(v.sex, isNull);
    expect(v.memo, isNull);
    expect(v.character!.home, isNull);
    expect(v.character!.enclosureId, 37);
  });
  test(
    'repository uses exact real ID path without body or invented query',
    () async {
      final a = Adapter({'success': true, 'data': full(), 'error': null});
      final client = ApiClient(
        configuration: ApiConfiguration(
          environment: ApiEnvironment.development,
          baseUrl: Uri.parse('https://fixture.example.test'),
        ),
        adapter: a,
      );
      addTearDown(client.close);
      expect(
        (await ApiAnimalRepository(
          client,
          isAuthenticated: () => true,
        ).detail(11)).id,
        11,
      );
      expect(a.request!.path, '/api/v1/animals/11');
      expect(a.request!.method, 'GET');
      expect(a.request!.data, isNull);
      expect(a.request!.queryParameters, isEmpty);
    },
  );
  test('no auth and invalid ID never send request', () async {
    final a = Adapter(null);
    final client = ApiClient(
      configuration: ApiConfiguration(
        environment: ApiEnvironment.development,
        baseUrl: Uri.parse('https://fixture.example.test'),
      ),
      adapter: a,
    );
    addTearDown(client.close);
    final repo = ApiAnimalRepository(client, isAuthenticated: () => false);
    await expectLater(
      repo.detail(11),
      throwsA(isA<AnimalAuthenticationRequired>()),
    );
    await expectLater(repo.detail(0), throwsArgumentError);
    expect(a.calls, 0);
  });
  for (final status in [401, 403, 404, 503]) {
    test('preserves HTTP $status and never retries implicitly', () async {
      final a = Adapter({
        'success': false,
        'data': null,
        'error': {'code': 'ANIMAL_NOT_FOUND', 'message': 'synthetic'},
      }, status: status);
      final client = ApiClient(
        configuration: ApiConfiguration(
          environment: ApiEnvironment.development,
          baseUrl: Uri.parse('https://fixture.example.test'),
        ),
        adapter: a,
      );
      addTearDown(client.close);
      await expectLater(
        ApiAnimalRepository(client, isAuthenticated: () => true).detail(11),
        throwsA(
          isA<ApiException>().having((e) => e.statusCode, 'status', status),
        ),
      );
      expect(a.calls, 1);
    });
  }
  for (final data in [null, full()..['id'] = 29]) {
    test('null or mismatched success cannot display wrong animal', () async {
      final client = ApiClient(
        configuration: ApiConfiguration(
          environment: ApiEnvironment.development,
          baseUrl: Uri.parse('https://fixture.example.test'),
        ),
        adapter: Adapter({'success': true, 'data': data, 'error': null}),
      );
      addTearDown(client.close);
      await expectLater(
        ApiAnimalRepository(client, isAuthenticated: () => true).detail(11),
        throwsA(isA<ApiException>()),
      );
    });
  }
  test('deduplicates same ID and ignores late previous animal', () async {
    final r = Repo()..pendingDetails = true;
    final list = listController(r);
    final c = controller(r, list);
    final a = c.load(11), duplicate = c.load(11);
    expect(identical(a, duplicate), isTrue);
    await Future<void>.delayed(Duration.zero);
    final b = c.load(29);
    await Future<void>.delayed(Duration.zero);
    expect(r.detailTokens.first!.isCancelled, isTrue);
    r.requestsById[1].complete(model(29));
    await b;
    r.requestsById[0].complete(model(11));
    await a;
    expect(c.data!.id, 29);
    expect(r.ids, [11, 29]);
  });
  test(
    'session switch clears detail and ignores earlier user response',
    () async {
      final r = Repo()..pendingDetails = true;
      final list = listController(r);
      final c = controller(r, list);
      final f = c.load(11);
      await Future<void>.delayed(Duration.zero);
      list.setSession(Object());
      expect(c.data, isNull);
      expect(c.animalId, isNull);
      expect(r.detailTokens.single!.isCancelled, isTrue);
      r.requestsById.single.complete(model(11));
      await f;
      expect(c.data, isNull);
      expect(c.phase, AnimalDetailPhase.idle);
    },
  );
  test('timeout retry, 401 cleanup and forbidden/notfound states', () async {
    final r = Repo();
    final list = listController(r);
    final c = controller(r, list);
    await list.load();
    await c.load(11);
    r.error = const ApiException(ApiFailureKind.timeout);
    await c.load(11, refresh: true);
    expect(c.phase, AnimalDetailPhase.error);
    expect(c.data, isNull);
    r.error = null;
    await c.load(11);
    expect(c.phase, AnimalDetailPhase.ready);
    for (final status in [403, 404]) {
      r.error = ApiException(ApiFailureKind.http, statusCode: status);
      await c.load(11, refresh: true);
      expect(
        c.phase,
        status == 403
            ? AnimalDetailPhase.forbidden
            : AnimalDetailPhase.notFound,
      );
      expect(c.data, isNull);
    }
    r.error = const ApiException(ApiFailureKind.http, statusCode: 401);
    await c.load(11, refresh: true);
    expect(c.phase, AnimalDetailPhase.signedOut);
    expect(list.sessionIdentity, isNull);
    expect(list.animals, isEmpty);
  });
  testWidgets('auth unavailable blocks actual route request', (t) async {
    final r = Repo()..canCreate = false;
    final list = listController(r, signedIn: false);
    await host(t, r, list);
    expect(r.details, 0);
    expect(
      find.byKey(const ValueKey('animal_detail_signedOut')),
      findsOneWidget,
    );
  });
  testWidgets('home hero passes selected real animal ID to detail', (t) async {
    final r = Repo();
    final list = listController(r);
    await host(t, r, list, home: const HomeScreen());
    await t.tap(find.byKey(const ValueKey('home_hero_card')));
    await t.pumpAndSettle();
    expect(r.ids, [11]);
    expect(find.text('상세 11'), findsOneWidget);
    expect(find.text('61.2g'), findsOneWidget);
    expect(find.text('53.4g'), findsNothing);
  });
  testWidgets(
    'ordinary list selection opens detail while chooser still returns selection',
    (t) async {
      final r = Repo();
      final list = listController(r);
      await host(t, r, list, home: const AnimalListScreen());
      await t.tap(find.byKey(const ValueKey('animal_29')));
      await t.pumpAndSettle();
      expect(r.ids, [29]);
      await t.tap(find.byKey(const ValueKey('detail_choose_animal')));
      await t.pumpAndSettle();
      await t.tap(find.byKey(const ValueKey('animal_11')));
      await t.pumpAndSettle();
      expect(r.ids, [29, 11]);
      expect(find.text('상세 11'), findsOneWidget);
    },
  );
  testWidgets('loading retry and deleted/forbidden presentations', (t) async {
    final r = Repo()..pendingDetails = true;
    final list = listController(r);
    await host(t, r, list);
    expect(find.byKey(const ValueKey('animal_detail_loading')), findsOneWidget);
    r.requestsById.single.completeError(
      const ApiException(ApiFailureKind.connection),
    );
    await t.pumpAndSettle();
    expect(find.text('다시 시도'), findsOneWidget);
    r.pendingDetails = false;
    r.error = const ApiException(ApiFailureKind.http, statusCode: 404);
    await t.tap(find.text('다시 시도'));
    await t.pumpAndSettle();
    expect(
      find.byKey(const ValueKey('animal_detail_notFound')),
      findsOneWidget,
    );
  });
  testWidgets(
    'screen departure cancels pending request and ignores completion',
    (t) async {
      final r = Repo()..pendingDetails = true;
      final list = listController(r);
      await host(t, r, list);
      await t.pumpWidget(const SizedBox());
      expect(r.detailTokens.single!.isCancelled, isTrue);
      r.requestsById.single.complete(model(11));
      await t.pumpAndSettle();
      expect(t.takeException(), isNull);
    },
  );
  testWidgets('logout removes visible details immediately', (t) async {
    final r = Repo();
    final list = listController(r);
    await host(t, r, list);
    list.setSession(null);
    await t.pumpAndSettle();
    expect(find.text('상세 11'), findsNothing);
    expect(find.text('합성 테스트 메모'), findsNothing);
  });
  testWidgets(
    'guide never guesses missing species ID and uses explicit server selection',
    (t) async {
      final r = Repo();
      final list = listController(r);
      final guide = Guide();
      await host(t, r, list, guide: guide);
      expect(guide.ids, isEmpty);
      expect(find.textContaining('종 ID가 없어'), findsOneWidget);
      final button = find.byKey(const ValueKey('detail_manual_guide'));
      await t.ensureVisible(button);
      await t.tap(button);
      await t.pumpAndSettle();
      expect(find.byType(HusbandryGuideScreen), findsOneWidget);
      expect(guide.ids, isEmpty);
      // Existing public guide picker owns the explicit species selection.
      final picker = find.byKey(const ValueKey('guide_species_select'));
      await t.tap(picker);
      await t.pumpAndSettle();
      await t.tap(find.byKey(const ValueKey('pet_species_option_계약 종')));
      await t.pumpAndSettle();
      await t.tap(find.byKey(const ValueKey('pet_species_confirm_button')));
      await t.pumpAndSettle();
      expect(guide.ids, [6]);
      expect(find.text('선택된 계약 종'), findsOneWidget);
    },
  );
  for (final status in [401, 403, 404]) {
    testWidgets('HTTP $status shows its distinct state without old data', (
      t,
    ) async {
      final r = Repo()
        ..error = ApiException(ApiFailureKind.http, statusCode: status);
      final list = listController(r);
      await host(t, r, list);
      final state = {
        401: 'signedOut',
        403: 'forbidden',
        404: 'notFound',
      }[status];
      expect(find.byKey(ValueKey('animal_detail_$state')), findsOneWidget);
      expect(find.text('상세 11'), findsNothing);
    });
  }
  test('pre-cancelled detail never reaches the adapter', () async {
    final a = Adapter(envelope());
    final client = ApiClient(
      configuration: ApiConfiguration(
        environment: ApiEnvironment.development,
        baseUrl: Uri.parse('https://fixture.example.test'),
      ),
      adapter: a,
    );
    addTearDown(client.close);
    await expectLater(
      ApiAnimalRepository(
        client,
        isAuthenticated: () => true,
      ).detail(11, cancelToken: CancelToken()..cancel()),
      throwsA(
        isA<ApiException>().having(
          (e) => e.kind,
          'kind',
          ApiFailureKind.cancelled,
        ),
      ),
    );
    expect(a.calls, 0);
  });
  test(
    'invalidation prepares later mutation refresh without implementing a write',
    () async {
      final r = Repo();
      final list = listController(r);
      final c = controller(r, list);
      await c.load(11);
      c.invalidate();
      expect(c.data, isNull);
      await c.load(11);
      expect(r.details, 2);
      expect(r.creates, 0);
      r.canCreate = false;
      await c.load(11);
      expect(list.sessionIdentity, isNull);
      expect(c.data, isNull);
    },
  );
  testWidgets(
    'changing the widget animal ID discards an in-flight old response',
    (t) async {
      final r = Repo()..pendingDetails = true;
      final list = listController(r);
      await host(t, r, list);
      await host(t, r, list, home: const AnimalDetailScreen(animalId: 29));
      expect(r.ids, [11, 29]);
      r.requestsById[1].complete(model(29));
      await t.pumpAndSettle();
      r.requestsById[0].complete(model(11));
      await t.pumpAndSettle();
      expect(find.text('상세 29'), findsOneWidget);
      expect(find.text('상세 11'), findsNothing);
    },
  );
  testWidgets(
    'removing authenticated scope dependencies cannot retain previous detail',
    (t) async {
      final r = Repo();
      final list = listController(r);
      await host(t, r, list);
      await t.pumpWidget(
        AppApiScope(
          speciesRepository: list_test.SpeciesRepo(),
          child: MaterialApp(
            theme: AppTheme.mist,
            home: Builder(
              builder: (c) => MediaQuery(
                data: MediaQuery.of(c),
                child: const AnimalDetailScreen(animalId: 11),
              ),
            ),
          ),
        ),
      );
      await t.pumpAndSettle();
      expect(find.text('상세 11'), findsNothing);
      expect(
        find.byKey(const ValueKey('animal_detail_signedOut')),
        findsOneWidget,
      );
    },
  );
  testWidgets('preview stays static and sends no detail GET', (t) async {
    final r = Repo();
    final list = listController(r);
    await host(t, r, list, home: const PetDetailMainScreen.preview());
    expect(r.details, 0);
    expect(find.text('욱이'), findsOneWidget);
  });
  for (final size in [
    const Size(390, 844),
    const Size(360, 800),
    const Size(320, 640),
  ]) {
    for (final scale in [1.0, 1.5, 2.0]) {
      testWidgets('detail overflow $size scale $scale', (t) async {
        final r = Repo();
        final list = listController(r);
        await host(t, r, list, size: size, scale: scale);
        await t.ensureVisible(find.text('관리'));
        await t.pumpAndSettle();
        expect(t.takeException(), isNull);
      });
    }
  }
}
