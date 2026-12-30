import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tail_friends/core/design_system/design_system.dart';
import 'package:tail_friends/core/network/api_client.dart';
import 'package:tail_friends/core/network/api_configuration.dart';
import 'package:tail_friends/core/network/api_exception.dart';
import 'package:tail_friends/core/network/app_api_scope.dart';
import 'package:tail_friends/features/pets/data/animal_repository.dart';
import 'package:tail_friends/features/pets/data/animal_update_request.dart';
import 'package:tail_friends/features/pets/data/animal_home_dto.dart';
import 'package:tail_friends/features/pets/data/animal_cooling_dto.dart';
import 'package:tail_friends/features/pets/domain/animal_home_selection.dart';
import 'package:tail_friends/features/pets/data/species_repository.dart';
import 'package:tail_friends/features/pets/domain/species.dart';
import 'package:tail_friends/features/pets/domain/animal_summary.dart';
import 'package:tail_friends/features/pets/domain/animal_detail.dart';
import 'package:tail_friends/features/pets/presentation/pet_registration_screen.dart';

const species = Species(
  id: 6,
  name: '테스트 종',
  shape: 'gecko',
  category: 'reptile',
);
AnimalCreateRequest request({
  int days = 4,
  SpeciesSelection? selection,
  DateTime? date,
  DateTime? now,
  String name = '테스트',
}) => AnimalCreateRequest(
  name: name,
  species: selection ?? SpeciesSelection.server(species),
  feedIntervalDays: days,
  hatchDate: date,
  now: now,
);

class Adapter implements HttpClientAdapter {
  Adapter(this.data, {this.status = 201});
  final Object? data;
  final int status;
  RequestOptions? sent;
  int calls = 0;
  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? body,
    Future<void>? cancel,
  ) async {
    calls++;
    sent = options;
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

class SpeciesRepo implements SpeciesRepository {
  @override
  Future<List<Species>> load({CancelToken? cancelToken}) async => [species];
}

class Animals implements AnimalRepository {
  @override
  bool get canChangeCooling => canCreate;
  @override
  Future<AnimalCooling?> changeCooling(
    int animalId,
    AnimalCoolingRequest request, {
    CancelToken? cancelToken,
  }) async => throw UnsupportedError('Not used in registration tests.');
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
  }) async => throw UnsupportedError('Not used in create tests.');
  @override
  Future<void> delete(int id, {CancelToken? cancelToken}) async =>
      throw UnsupportedError('Not used in create tests.');
  @override
  Future<AnimalDetail> update(
    int id,
    AnimalUpdateRequest request, {
    CancelToken? cancelToken,
  }) async => throw UnsupportedError('Not used in create tests.');
  @override
  Future<AnimalDetail> detail(int animalId, {CancelToken? cancelToken}) async =>
      throw UnsupportedError('Not used in create tests.');
  @override
  bool get canRead => canCreate;
  @override
  Future<List<AnimalSummary>> load({CancelToken? cancelToken}) async =>
      const [];
  @override
  bool canCreate = true;
  int calls = 0;
  AnimalCreateRequest? sent;
  CancelToken? token;
  Object? failure;
  Completer<AnimalCreateResponse>? pending;
  @override
  Future<AnimalCreateResponse> create(
    AnimalCreateRequest request, {
    CancelToken? cancelToken,
  }) async {
    calls++;
    sent = request;
    token = cancelToken;
    if (failure != null) throw failure!;
    return pending == null ? const AnimalCreateResponse(42) : pending!.future;
  }
}

Finder field(String key) => find.descendant(
  of: find.byKey(ValueKey(key)),
  matching: find.byType(TextFormField),
);
Finder get save => find.byKey(const ValueKey('pet_registration_save_button'));

Future<void> host(
  WidgetTester tester,
  Animals repo, {
  Size size = const Size(390, 844),
  double scale = 1,
  bool preview = false,
}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
  await tester.pumpWidget(
    AppApiScope(
      speciesRepository: SpeciesRepo(),
      animalRepository: repo,
      child: MaterialApp(
        theme: AppTheme.mist,
        home: Builder(
          builder: (context) => MediaQuery(
            data: MediaQuery.of(
              context,
            ).copyWith(textScaler: TextScaler.linear(scale)),
            child: preview
                ? const PetRegistrationScreen.preview()
                : const PetRegistrationScreen(),
          ),
        ),
      ),
    ),
  );
}

Future<void> fill(WidgetTester tester) async {
  await tester.enterText(field('pet_name_field'), '테스트');
  final picker = find.byKey(const ValueKey('pet_species_field'));
  await tester.ensureVisible(picker);
  await tester.tap(find.descendant(of: picker, matching: find.byType(InkWell)));
  await tester.pumpAndSettle();
  await tester.tap(find.byKey(const ValueKey('pet_species_option_테스트 종')));
  await tester.pumpAndSettle();
  await tester.tap(find.byKey(const ValueKey('pet_species_confirm_button')));
  await tester.pumpAndSettle();
  await tester.ensureVisible(field('pet_feeding_cycle_field'));
  await tester.enterText(field('pet_feeding_cycle_field'), '4');
  await tester.ensureVisible(field('pet_memo_field'));
  await tester.enterText(field('pet_memo_field'), '유지되는 메모');
  await tester.ensureVisible(save);
  await tester.pumpAndSettle();
}

void main() {
  test(
    'app dependency composition never enables registration without real auth',
    () {
      final configured = AppApiDependencies(
        configuration: ApiConfiguration(
          environment: ApiEnvironment.development,
          baseUrl: Uri.parse('https://fixture.example.test'),
        ),
      );
      addTearDown(configured.dispose);
      expect(configured.animalRepository!.canCreate, isFalse);
      final unconfigured = AppApiDependencies.fromEnvironment();
      addTearDown(unconfigured.dispose);
      expect(unconfigured.animalRepository!.canCreate, isFalse);
    },
  );
  test('pre-cancelled request never reaches HTTP adapter', () async {
    final adapter = Adapter(null);
    final client = ApiClient(
      configuration: ApiConfiguration(
        environment: ApiEnvironment.development,
        baseUrl: Uri.parse('https://fixture.example.test'),
      ),
      adapter: adapter,
    );
    addTearDown(client.close);
    final token = CancelToken()..cancel();
    await expectLater(
      ApiAnimalRepository(
        client,
        isAuthenticated: () => true,
      ).create(request(), cancelToken: token),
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
  test(
    'server ID and custom species use mutually exclusive contract fields',
    () {
      expect(request().toJson()['speciesId'], 6);
      expect(request().toJson().containsKey('speciesName'), isFalse);
      final custom = request(
        selection: SpeciesSelection.custom('직접 입력'),
      ).toJson();
      expect(custom['speciesName'], '직접 입력');
      expect(custom.containsKey('speciesId'), isFalse);
      expect(custom['sex'], 'UNKNOWN');
      expect(custom.containsKey('hatchDate'), isFalse);
    },
  );
  for (final days in [0, 61]) {
    test(
      'rejects feed interval $days',
      () => expect(() => request(days: days), throwsArgumentError),
    );
  }
  test(
    'KST date boundary and LocalDate serialization do not use UTC conversion',
    () {
      final now = DateTime.utc(2026, 12, 8, 15);
      expect(
        request(date: DateTime(2026, 12, 9), now: now).toJson()['hatchDate'],
        '2026-12-09',
      );
      expect(
        () => request(date: DateTime(2026, 12, 10), now: now),
        throwsArgumentError,
      );
      expect(() => request(name: ' '), throwsArgumentError);
      expect(() => request(name: 'x' * 31), throwsArgumentError);
    },
  );
  test('request fields keep optional limits and all sex values', () {
    for (final sex in AnimalSex.values) {
      final value = AnimalCreateRequest(
        name: '테스트',
        species: SpeciesSelection.server(species),
        feedIntervalDays: 60,
        sex: sex,
        morph: 'm' * 40,
        memo: 'n' * 300,
      );
      expect(value.toJson()['sex'], sex.name.toUpperCase());
    }
    expect(
      () => AnimalCreateRequest(
        name: 'n',
        species: SpeciesSelection.server(species),
        feedIntervalDays: 1,
        memo: 'n' * 301,
      ),
      throwsArgumentError,
    );
  });
  test('anonymous repository never sends POST', () async {
    final adapter = Adapter(null);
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
        isAuthenticated: () => false,
      ).create(request()),
      throwsA(isA<AnimalAuthenticationRequired>()),
    );
    expect(adapter.calls, 0);
  });
  test('POST uses exact JSON and parses created server ID', () async {
    final adapter = Adapter({
      'success': true,
      'data': {'id': 123},
      'error': null,
    });
    final client = ApiClient(
      configuration: ApiConfiguration(
        environment: ApiEnvironment.development,
        baseUrl: Uri.parse('https://fixture.example.test'),
      ),
      adapter: adapter,
    );
    addTearDown(client.close);
    expect(
      (await ApiAnimalRepository(
        client,
        isAuthenticated: () => true,
      ).create(request())).id,
      123,
    );
    expect(adapter.sent!.method, 'POST');
    expect(adapter.sent!.path, '/api/v1/animals');
    expect(adapter.sent!.data, request().toJson());
    expect(adapter.calls, 1);
  });
  for (final data in [
    null,
    <String, dynamic>{},
    {'id': 0},
    {'id': '1'},
  ]) {
    test('rejects malformed success data $data', () async {
      final adapter = Adapter({'success': true, 'data': data, 'error': null});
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
        ).create(request()),
        throwsA(
          isA<ApiException>().having(
            (e) => e.kind,
            'kind',
            ApiFailureKind.invalidResponse,
          ),
        ),
      );
    });
  }
  for (final status in [400, 401, 500]) {
    test(
      'preserves server rejection $status without automatic POST retry',
      () async {
        final adapter = Adapter({
          'success': false,
          'data': null,
          'error': {'code': 'INVALID_INPUT', 'message': 'synthetic'},
        }, status: status);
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
          ).create(request()),
          throwsA(
            isA<ApiException>().having((e) => e.statusCode, 'status', status),
          ),
        );
        expect(adapter.calls, 1);
      },
    );
  }
  testWidgets('unimplemented login blocks create and preserves form', (
    tester,
  ) async {
    final repo = Animals()..canCreate = false;
    await host(tester, repo);
    await fill(tester);
    await tester.tap(save);
    await tester.pumpAndSettle();
    expect(repo.calls, 0);
    expect(find.textContaining('로그인 연결 후'), findsOneWidget);
    expect(
      tester.widget<TextFormField>(field('pet_memo_field')).controller!.text,
      '유지되는 메모',
    );
  });
  testWidgets('loading prevents duplicate POST and success locks form save', (
    tester,
  ) async {
    final repo = Animals()..pending = Completer<AnimalCreateResponse>();
    await host(tester, repo);
    await fill(tester);
    await tester.tap(save);
    await tester.pump();
    await tester.tap(save);
    await tester.pump();
    expect(repo.calls, 1);
    expect(repo.sent!.species.serverId, 6);
    expect(repo.sent!.memo, '유지되는 메모');
    repo.pending!.complete(const AnimalCreateResponse(42));
    await tester.pumpAndSettle();
    expect(find.textContaining('개체가 등록되었습니다'), findsOneWidget);
    expect(tester.widget<AppButton>(save).onPressed, isNull);
  });
  testWidgets(
    'definitive rejection permits explicit retry with inputs retained',
    (tester) async {
      final repo = Animals()
        ..failure = const ApiException(ApiFailureKind.http, statusCode: 400);
      await host(tester, repo);
      await fill(tester);
      await tester.tap(save);
      await tester.pumpAndSettle();
      expect(repo.calls, 1);
      repo.failure = null;
      ScaffoldMessenger.of(tester.element(save)).hideCurrentSnackBar();
      await tester.pumpAndSettle();
      await tester.tap(save);
      await tester.pumpAndSettle();
      expect(repo.calls, 2);
      expect(repo.sent!.memo, '유지되는 메모');
    },
  );
  testWidgets('ambiguous timeout blocks unsafe second POST', (tester) async {
    final repo = Animals()
      ..failure = const ApiException(ApiFailureKind.timeout);
    await host(tester, repo);
    await fill(tester);
    await tester.tap(save);
    await tester.pumpAndSettle();
    expect(repo.calls, 1);
    expect(tester.widget<AppButton>(save).onPressed, isNull);
    expect(find.textContaining('등록 여부를 확인'), findsOneWidget);
  });
  testWidgets('disposal cancels request and ignores a late success', (
    tester,
  ) async {
    final repo = Animals()..pending = Completer<AnimalCreateResponse>();
    await host(tester, repo);
    await fill(tester);
    await tester.tap(save);
    await tester.pump();
    await tester.pumpWidget(const SizedBox());
    expect(repo.token!.isCancelled, isTrue);
    repo.pending!.complete(const AnimalCreateResponse(42));
    await tester.pump();
    expect(tester.takeException(), isNull);
  });
  for (final size in [
    const Size(390, 844),
    const Size(360, 800),
    const Size(320, 640),
  ]) {
    for (final scale in [1.0, 1.5, 2.0]) {
      testWidgets('registration renders $size scale $scale', (tester) async {
        await host(tester, Animals(), size: size, scale: scale);
        await tester.ensureVisible(save);
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
      });
    }
  }
}
