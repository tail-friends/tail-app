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
import 'package:tail_friends/features/home/presentation/home_screen.dart';
import 'package:tail_friends/features/pets/data/animal_list_dto.dart';
import 'package:tail_friends/features/pets/data/animal_repository.dart';
import 'package:tail_friends/features/pets/data/animal_update_request.dart';
import 'package:tail_friends/features/pets/data/animal_home_dto.dart';
import 'package:tail_friends/features/pets/data/animal_cooling_dto.dart';
import 'package:tail_friends/features/pets/domain/animal_home_selection.dart';
import 'package:tail_friends/features/pets/data/species_repository.dart';
import 'package:tail_friends/features/pets/domain/animal_summary.dart';
import 'package:tail_friends/features/pets/domain/animal_detail.dart';
import 'package:tail_friends/features/pets/domain/species.dart';
import 'package:tail_friends/features/pets/presentation/animal_list_controller.dart';
import 'package:tail_friends/features/pets/presentation/animal_list_screen.dart';
import 'package:tail_friends/features/pets/presentation/pet_list_overview_screen.dart';
import 'package:tail_friends/features/pets/presentation/pet_registration_screen.dart';

Map<String, dynamic> fixture() =>
    jsonDecode(
          File('test/fixtures/animals/list-contract.json').readAsStringSync(),
        )
        as Map<String, dynamic>;
List<AnimalSummary> rows() =>
    AnimalListResponse.fromJson(fixture()['data']).animals;

class Adapter implements HttpClientAdapter {
  Adapter(this.envelope, {this.status = 200, this.failure});
  final Object? envelope;
  final int status;
  final DioExceptionType? failure;
  int calls = 0;
  RequestOptions? sent;
  @override
  Future<ResponseBody> fetch(
    RequestOptions o,
    Stream<Uint8List>? stream,
    Future<void>? cancel,
  ) async {
    sent = o;
    calls++;
    if (failure != null) throw DioException(requestOptions: o, type: failure!);
    return ResponseBody.fromString(
      jsonEncode(envelope),
      status,
      headers: {
        Headers.contentTypeHeader: ['application/json'],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}

class Repo implements AnimalRepository {
  @override
  bool get canChangeCooling => canCreate;
  @override
  Future<AnimalCooling?> changeCooling(
    int animalId,
    AnimalCoolingRequest request, {
    CancelToken? cancelToken,
  }) async => throw UnsupportedError('Not used in list tests.');
  @override
  bool get canUpdate => canCreate;
  @override
  bool get canDelete => canCreate;
  @override
  bool get canChangeHome => canCreate;
  @override
  Future<AnimalHomeSelection> changeHome(
    int id,
    AnimalHomeRequest request, {
    CancelToken? cancelToken,
  }) async => throw UnsupportedError('Not used in list tests.');
  @override
  Future<void> delete(int id, {CancelToken? cancelToken}) async =>
      throw UnsupportedError('Not used in list tests.');
  @override
  Future<AnimalDetail> update(
    int id,
    AnimalUpdateRequest request, {
    CancelToken? cancelToken,
  }) async => throw UnsupportedError('Not used in list tests.');
  @override
  Future<AnimalDetail> detail(int animalId, {CancelToken? cancelToken}) async =>
      throw UnsupportedError('Not used in list tests.');
  @override
  bool get canRead => canCreate;
  @override
  bool canCreate = true;
  int calls = 0, creates = 0;
  Object? error;
  List<AnimalSummary> values = rows();
  bool pending = false;
  final requests = <Completer<List<AnimalSummary>>>[];
  final tokens = <CancelToken?>[];
  @override
  Future<List<AnimalSummary>> load({CancelToken? cancelToken}) async {
    calls++;
    tokens.add(cancelToken);
    if (error != null) throw error!;
    if (!pending) return values;
    final request = Completer<List<AnimalSummary>>();
    requests.add(request);
    return request.future;
  }

  @override
  Future<AnimalCreateResponse> create(
    AnimalCreateRequest request, {
    CancelToken? cancelToken,
  }) async {
    creates++;
    if (error != null) throw error!;
    return const AnimalCreateResponse(29);
  }
}

class SpeciesRepo implements SpeciesRepository {
  @override
  Future<List<Species>> load({CancelToken? cancelToken}) async => const [
    Species(id: 6, name: '계약 종', shape: 'gecko', category: 'reptile'),
  ];
}

AnimalListController controller(Repo repo, {bool signedIn = true}) {
  final result = AnimalListController(repo);
  if (signedIn) result.setSession(Object());
  addTearDown(result.dispose);
  return result;
}

Future<void> host(
  WidgetTester tester,
  AnimalListController c, {
  Widget home = const AnimalListScreen(),
  Size size = const Size(390, 844),
  double scale = 1,
}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
  await tester.pumpWidget(
    AppApiScope(
      speciesRepository: SpeciesRepo(),
      animalRepository: c.repository,
      animalListController: c,
      child: MaterialApp(
        theme: AppTheme.mist,
        home: Builder(
          builder: (context) => MediaQuery(
            data: MediaQuery.of(
              context,
            ).copyWith(textScaler: TextScaler.linear(scale)),
            child: home,
          ),
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

Future<void> fillRegistration(WidgetTester t) async {
  Finder field(String key) => find.descendant(
    of: find.byKey(ValueKey(key)),
    matching: find.byType(TextFormField),
  );
  await t.enterText(field('pet_name_field'), '테스트 등록');
  final species = find.byKey(const ValueKey('pet_species_field'));
  await t.ensureVisible(species);
  await t.tap(find.descendant(of: species, matching: find.byType(InkWell)));
  await t.pumpAndSettle();
  await t.tap(find.byKey(const ValueKey('pet_species_option_계약 종')));
  await t.pumpAndSettle();
  await t.tap(find.byKey(const ValueKey('pet_species_confirm_button')));
  await t.pumpAndSettle();
  await t.ensureVisible(field('pet_feeding_cycle_field'));
  await t.enterText(field('pet_feeding_cycle_field'), '4');
  await t.ensureVisible(
    find.byKey(const ValueKey('pet_registration_save_button')),
  );
  await t.pumpAndSettle();
}

void main() {
  test(
    'composition leaves read capability closed until real auth is connected',
    () {
      final dependencies = AppApiDependencies(
        configuration: ApiConfiguration(
          environment: ApiEnvironment.development,
          baseUrl: Uri.parse('https://fixture.example.test'),
        ),
      );
      addTearDown(dependencies.dispose);
      expect(dependencies.animalRepository!.canRead, isFalse);
      expect(dependencies.animalListController.sessionIdentity, isNull);
    },
  );
  test('repository accepts actual empty envelope and propagates 401', () async {
    for (final status in [200, 401]) {
      final adapter = Adapter(
        status == 200
            ? {
                'success': true,
                'data': {'animals': []},
                'error': null,
              }
            : {
                'success': false,
                'data': null,
                'error': {'code': 'UNAUTHORIZED', 'message': 'synthetic'},
              },
        status: status,
      );
      final client = ApiClient(
        configuration: ApiConfiguration(
          environment: ApiEnvironment.development,
          baseUrl: Uri.parse('https://fixture.example.test'),
        ),
        adapter: adapter,
      );
      addTearDown(client.close);
      final repo = ApiAnimalRepository(client, isAuthenticated: () => true);
      if (status == 200) {
        expect(await repo.load(), isEmpty);
      } else {
        await expectLater(
          repo.load(),
          throwsA(
            isA<ApiException>().having(
              (e) => e.isUnauthorized,
              'unauthorized',
              true,
            ),
          ),
        );
      }
    }
  });
  test('cancelled GET never sends network request', () async {
    final adapter = Adapter(fixture());
    final client = ApiClient(
      configuration: ApiConfiguration(
        environment: ApiEnvironment.development,
        baseUrl: Uri.parse('https://fixture.example.test'),
      ),
      adapter: adapter,
    );
    addTearDown(client.close);
    await expectLater(
      ApiAnimalRepository(
        client,
        isAuthenticated: () => true,
      ).load(cancelToken: CancelToken()..cancel()),
      throwsA(
        isA<ApiException>().having(
          (e) => e.kind,
          'kind',
          ApiFailureKind.cancelled,
        ),
      ),
    );
    expect(adapter.calls, 0);
  });
  testWidgets('registration success refreshes list and selects created ID', (
    t,
  ) async {
    final repo = Repo()..values = [rows()[0]];
    final c = controller(repo);
    await c.load();
    await host(t, c, home: const PetRegistrationScreen());
    await fillRegistration(t);
    repo.values = rows();
    await t.tap(find.byKey(const ValueKey('pet_registration_save_button')));
    await t.pumpAndSettle();
    expect(repo.creates, 1);
    expect(repo.calls, 2);
    expect(c.selectedId, 29);
    expect(c.animals.length, 2);
  });
  testWidgets(
    'uncertain creation exposes read-only list recovery without second POST',
    (t) async {
      final repo = Repo();
      final c = controller(repo);
      await c.load();
      await host(t, c, home: const PetRegistrationScreen());
      await fillRegistration(t);
      repo.error = const ApiException(ApiFailureKind.timeout);
      await t.tap(find.byKey(const ValueKey('pet_registration_save_button')));
      await t.pumpAndSettle();
      final check = find.byKey(const ValueKey('registration_check_list'));
      expect(check, findsOneWidget);
      ScaffoldMessenger.of(t.element(check)).hideCurrentSnackBar();
      await t.pumpAndSettle();
      repo.error = null;
      await t.ensureVisible(check);
      await t.tap(check);
      await t.pumpAndSettle();
      expect(find.byType(AnimalListScreen), findsOneWidget);
      expect(repo.calls, 2);
      expect(repo.creates, 1);
    },
  );
  testWidgets('last visible consumer removal cancels actual controller token', (
    t,
  ) async {
    final repo = Repo()..pending = true;
    final c = controller(repo);
    await host(t, c);
    await t.pumpWidget(const SizedBox());
    expect(repo.tokens.single!.isCancelled, isTrue);
    repo.requests.single.complete(rows());
    await t.pumpAndSettle();
    expect(c.animals, isEmpty);
  });
  test(
    'fixture follows animals envelope, nullable morph/dates and server ID',
    () {
      final animals = rows();
      expect(animals.map((a) => a.id), [11, 29]);
      expect(animals[0].name, animals[1].name);
      expect(animals[0].morph, isNull);
      expect(animals[0].feed.label, '오늘 급여');
      expect(animals[1].feed.label, '휴면 중');
      expect(animals[1].feed.nextDate, isNull);
      expect(() => animals.add(animals.first), throwsUnsupportedError);
    },
  );
  test('empty array is valid but missing/null data is invalid', () {
    expect(AnimalListResponse.fromJson({'animals': []}).animals, isEmpty);
    for (final data in [
      null,
      {},
      {'animals': null},
      {'animals': {}},
    ]) {
      expect(() => AnimalListResponse.fromJson(data), throwsFormatException);
    }
  });
  for (final change in <String, Object?>{
    'id': 0,
    'name': ' ',
    'species': null,
    'morph': 2,
    'feed': null,
    'alertCount': -1,
  }.entries) {
    test('rejects malformed ${change.key}', () {
      final value = fixture()['data']['animals'][0] as Map<String, dynamic>;
      value[change.key] = change.value;
      expect(() => AnimalSummaryDto.fromJson(value), throwsFormatException);
    });
  }
  test(
    'rejects duplicate IDs, unknown enum, malformed date and noninteger days',
    () {
      final value = fixture()['data'] as Map<String, dynamic>;
      value['animals'][1]['id'] = 11;
      expect(() => AnimalListResponse.fromJson(value), throwsFormatException);
      for (final entry in {
        'status': 'GUESS',
        'lastDate': '2026-02-30',
        'daysLeft': 2.5,
      }.entries) {
        final row = fixture()['data']['animals'][0] as Map<String, dynamic>;
        row['feed'][entry.key] = entry.value;
        expect(() => AnimalSummaryDto.fromJson(row), throwsFormatException);
      }
    },
  );
  for (final status in ['NO_RECORD', 'UPCOMING', 'DUE', 'OVERDUE', 'COOLING']) {
    test('parses server status $status without calculating a schedule', () {
      final row = fixture()['data']['animals'][0] as Map<String, dynamic>;
      row['feed']['status'] = status;
      row['feed']['daysLeft'] = -3;
      final value = AnimalSummaryDto.fromJson(row).toDomain();
      expect(value.feed.daysLeft, -3);
      expect(value.feed.nextDate, '2026-12-09');
    });
  }
  test(
    'repository GET has no body or invented query and preserves bearer client',
    () async {
      final adapter = Adapter(fixture());
      final client = ApiClient(
        configuration: ApiConfiguration(
          environment: ApiEnvironment.development,
          baseUrl: Uri.parse('https://fixture.example.test'),
        ),
        adapter: adapter,
        interceptors: [
          InterceptorsWrapper(
            onRequest: (o, h) {
              o.headers['Authorization'] = 'Bearer synthetic-test-only';
              h.next(o);
            },
          ),
        ],
      );
      addTearDown(client.close);
      final values = await ApiAnimalRepository(
        client,
        isAuthenticated: () => true,
      ).load();
      expect(values.length, 2);
      expect(adapter.sent!.method, 'GET');
      expect(adapter.sent!.path, '/api/v1/animals');
      expect(adapter.sent!.queryParameters, isEmpty);
      expect(adapter.sent!.data, isNull);
      expect(
        adapter.sent!.headers['Authorization'],
        'Bearer synthetic-test-only',
      );
    },
  );
  test('authentication capability blocks read before network', () async {
    final adapter = Adapter(fixture());
    final client = ApiClient(
      configuration: ApiConfiguration(
        environment: ApiEnvironment.development,
        baseUrl: Uri.parse('https://fixture.example.test'),
      ),
      adapter: adapter,
    );
    addTearDown(client.close);
    await expectLater(
      ApiAnimalRepository(client, isAuthenticated: () => false).load(),
      throwsA(isA<AnimalAuthenticationRequired>()),
    );
    expect(adapter.calls, 0);
  });
  for (final type in [
    DioExceptionType.connectionError,
    DioExceptionType.receiveTimeout,
  ]) {
    test('repository maps $type', () async {
      final adapter = Adapter(null, failure: type);
      final client = ApiClient(
        configuration: ApiConfiguration(
          environment: ApiEnvironment.development,
          baseUrl: Uri.parse('https://fixture.example.test'),
        ),
        adapter: adapter,
      );
      addTearDown(client.close);
      await expectLater(
        ApiAnimalRepository(client, isAuthenticated: () => true).load(),
        throwsA(isA<ApiException>()),
      );
    });
  }
  test('missing success data never becomes a fake empty list', () async {
    final client = ApiClient(
      configuration: ApiConfiguration(
        environment: ApiEnvironment.development,
        baseUrl: Uri.parse('https://fixture.example.test'),
      ),
      adapter: Adapter({'success': true, 'data': null, 'error': null}),
    );
    addTearDown(client.close);
    await expectLater(
      ApiAnimalRepository(client, isAuthenticated: () => true).load(),
      throwsA(isA<ApiException>()),
    );
  });
  test(
    'deduplicates concurrent reads and selects by ID rather than name',
    () async {
      final repo = Repo()..pending = true;
      final c = controller(repo);
      final a = c.load(), b = c.load();
      expect(identical(a, b), isTrue);
      await Future<void>.delayed(Duration.zero);
      expect(repo.calls, 1);
      repo.requests.single.complete(rows());
      await a;
      c.select(29);
      expect(c.selected!.species, '종 B');
      c.select(999);
      expect(c.selectedId, 29);
    },
  );
  test('new refresh wins over cancelled older response', () async {
    final repo = Repo()..pending = true;
    final c = controller(repo);
    final old = c.load();
    await Future<void>.delayed(Duration.zero);
    final latest = c.load(refresh: true);
    await Future<void>.delayed(Duration.zero);
    expect(repo.tokens.first!.isCancelled, isTrue);
    repo.requests[1].complete([rows()[1]]);
    await latest;
    repo.requests[0].complete([rows()[0]]);
    await old;
    expect(c.animals.single.id, 29);
  });
  test('account switch clears cache and ignores old account result', () async {
    final repo = Repo()..pending = true;
    final c = controller(repo);
    final a = c.load();
    await Future<void>.delayed(Duration.zero);
    c.setSession(Object());
    expect(c.animals, isEmpty);
    expect(c.selectedId, isNull);
    final b = c.load();
    await Future<void>.delayed(Duration.zero);
    repo.requests[0].complete(rows());
    await a;
    expect(c.animals, isEmpty);
    repo.requests[1].complete([]);
    await b;
    expect(c.phase, AnimalListPhase.ready);
    expect(c.animals, isEmpty);
  });
  test(
    'logout clears existing selected pet and prevents another call',
    () async {
      final repo = Repo();
      final c = controller(repo);
      await c.load();
      c.select(29);
      c.setSession(null);
      await c.load();
      expect(c.selected, isNull);
      expect(c.animals, isEmpty);
      expect(repo.calls, 1);
    },
  );
  test(
    '401 clears cache and session; ordinary network error is retryable',
    () async {
      final repo = Repo();
      final c = controller(repo);
      await c.load();
      repo.error = const ApiException(ApiFailureKind.timeout);
      await c.load(refresh: true);
      expect(c.phase, AnimalListPhase.error);
      repo.error = null;
      await c.load();
      expect(c.animals.length, 2);
      repo.error = const ApiException(ApiFailureKind.http, statusCode: 401);
      await c.load(refresh: true);
      expect(c.phase, AnimalListPhase.signedOut);
      expect(c.sessionIdentity, isNull);
      expect(c.animals, isEmpty);
    },
  );
  test(
    'last consumer departure cancels pending read and ignores completion',
    () async {
      final repo = Repo()..pending = true;
      final c = controller(repo);
      c.retain();
      final f = c.load();
      await Future<void>.delayed(Duration.zero);
      c.release();
      expect(repo.tokens.single!.isCancelled, isTrue);
      repo.requests.single.complete(rows());
      await f;
      expect(c.animals, isEmpty);
      expect(c.phase, AnimalListPhase.idle);
    },
  );
  test(
    'registration refresh selects returned ID but preserves session boundary',
    () async {
      final repo = Repo();
      final c = controller(repo);
      await c.load();
      final session = c.sessionIdentity;
      await c.registrationCreated(29, session: session);
      expect(repo.calls, 2);
      expect(c.selectedId, 29);
      c.setSession(Object());
      await c.registrationCreated(11, session: session);
      expect(repo.calls, 2);
      expect(c.animals, isEmpty);
    },
  );
  testWidgets(
    'signed-out list blocks request and never displays fake empty data',
    (t) async {
      final repo = Repo()..canCreate = false;
      final c = controller(repo, signedIn: false);
      await host(t, c);
      expect(repo.calls, 0);
      expect(
        find.byKey(const ValueKey('animal_list_auth_required')),
        findsOneWidget,
      );
      expect(find.text('등록순 · 0마리'), findsNothing);
    },
  );
  testWidgets('list loading, error retry and real empty presentation', (
    t,
  ) async {
    final repo = Repo()..pending = true;
    final c = controller(repo);
    await host(t, c);
    expect(
      find.byKey(const ValueKey('pet_list_loading_skeletons')),
      findsOneWidget,
    );
    repo.requests.single.completeError(
      const ApiException(ApiFailureKind.connection),
    );
    await t.pumpAndSettle();
    expect(find.text('목록을 불러오지 못했어요'), findsOneWidget);
    repo.pending = false;
    repo.values = [];
    await t.ensureVisible(find.text('다시 시도'));
    await t.tap(find.text('다시 시도'));
    await t.pumpAndSettle();
    expect(find.byKey(const ValueKey('pet_list_empty_screen')), findsOneWidget);
    expect(repo.calls, 2);
  });
  testWidgets('home and list share selection and cache across navigation', (
    t,
  ) async {
    final repo = Repo();
    final c = controller(repo);
    await host(t, c, home: const HomeScreen());
    expect(find.text('계약 예시의 하루'), findsOneWidget);
    expect(find.text('종 A'), findsOneWidget);
    expect(find.text('52'), findsNothing);
    await t.tap(find.byKey(const ValueKey('home_animal_picker')));
    await t.pumpAndSettle();
    expect(find.text('등록순 · 2마리'), findsOneWidget);
    expect(repo.calls, 1);
    await t.tap(find.byKey(const ValueKey('animal_29')));
    await t.pumpAndSettle();
    expect(find.text('종 B · 특징'), findsOneWidget);
    expect(c.selectedId, 29);
    expect(repo.calls, 1);
  });
  testWidgets(
    'account change removes displayed previous identity immediately',
    (t) async {
      final repo = Repo();
      final c = controller(repo);
      await host(t, c, home: const HomeScreen());
      c.setSession(null);
      await t.pumpAndSettle();
      expect(find.text('계약 예시의 하루'), findsNothing);
      expect(find.text('종 A'), findsNothing);
    },
  );
  testWidgets('design preview never consumes the service controller', (
    t,
  ) async {
    final repo = Repo();
    final c = controller(repo);
    await host(t, c, home: const PetListOverviewScreen.preview());
    expect(repo.calls, 0);
    expect(find.text('등록순 · 7마리'), findsOneWidget);
  });
  for (final size in [
    const Size(390, 844),
    const Size(360, 800),
    const Size(320, 640),
  ]) {
    for (final scale in [1.0, 1.5, 2.0]) {
      testWidgets('list and home overflow $size scale $scale', (t) async {
        final repo = Repo();
        final c = controller(repo);
        await host(t, c, size: size, scale: scale);
        expect(t.takeException(), isNull);
        await host(t, c, size: size, scale: scale, home: const HomeScreen());
        expect(t.takeException(), isNull);
      });
    }
  }
}
