import 'dart:async';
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
import 'package:tail_friends/features/pets/data/animal_update_request.dart';
import 'package:tail_friends/features/pets/domain/animal_detail.dart';
import 'package:tail_friends/features/pets/domain/animal_summary.dart';
import 'package:tail_friends/features/home/presentation/home_screen.dart';
import 'package:tail_friends/features/pets/domain/species.dart';
import 'package:tail_friends/features/pets/presentation/animal_detail_controller.dart';
import 'package:tail_friends/features/pets/presentation/animal_detail_screen.dart';
import 'package:tail_friends/features/pets/presentation/animal_list_controller.dart';
import 'package:tail_friends/features/pets/presentation/animal_update_controller.dart';
import 'package:tail_friends/features/pets/presentation/animal_update_screen.dart';
import 'package:tail_friends/features/pets/presentation/feeding_cycle_settings_screen.dart';
import 'animal_detail_api_test.dart' as detail_test;
import 'animal_list_api_test.dart' as list_test;

AnimalDetail value({String name = '수정된 이름', int id = 11}) {
  final json = detail_test.full();
  json['id'] = id;
  json['name'] = name;
  json['alerts'] = [];
  return AnimalDetailDto.fromJson(json).toDomain();
}

ApiConfiguration config() => ApiConfiguration(
  environment: ApiEnvironment.development,
  baseUrl: Uri.parse('https://example.test'),
);

class UpdateRepo extends detail_test.Repo {
  int writes = 0;
  AnimalUpdateRequest? sent;
  Object? writeError;
  Completer<AnimalDetail>? pendingWrite;
  CancelToken? writeToken;
  @override
  Future<AnimalDetail> update(
    int id,
    AnimalUpdateRequest request, {
    CancelToken? cancelToken,
  }) async {
    writes++;
    sent = request;
    writeToken = cancelToken;
    if (writeError != null) throw writeError!;
    if (pendingWrite != null) return pendingWrite!.future;
    final updated = value(id: id);
    values = [
      for (final a in values)
        if (a.id == id)
          AnimalSummary(
            id: id,
            name: updated.name,
            species: updated.species,
            morph: updated.morph,
            feed: updated.feed,
            alertCount: updated.alerts.length,
          )
        else
          a,
    ];
    return updated;
  }
}

AnimalUpdateController setup(UpdateRepo repo, {bool signedIn = true}) {
  final list = AnimalListController(repo);
  if (signedIn) list.setSession(Object());
  final controller = AnimalUpdateController(repo, list, detail_test.model(11));
  addTearDown(() {
    controller.dispose();
    list.dispose();
  });
  return controller;
}

Finder field(String label) => find.descendant(
  of: find.byKey(ValueKey('edit_$label')),
  matching: find.byType(TextFormField),
);
Future<void> tapVisible(WidgetTester t, Finder finder) async {
  FocusManager.instance.primaryFocus?.unfocus();
  await t.pump(const Duration(seconds: 5));
  await t.pumpAndSettle();
  await t.ensureVisible(finder);
  await t.pumpAndSettle();
  await t.tap(finder);
  await t.pumpAndSettle();
}

Future<void> host(
  WidgetTester t,
  UpdateRepo repo,
  AnimalListController list, {
  bool detail = false,
  Size size = const Size(390, 844),
  double scale = 1,
}) async {
  await t.binding.setSurfaceSize(size);
  addTearDown(() => t.binding.setSurfaceSize(null));
  await t.pumpWidget(
    AppApiScope(
      animalRepository: repo,
      animalListController: list,
      speciesRepository: list_test.SpeciesRepo(),
      child: MaterialApp(
        theme: AppTheme.mist,
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(
            context,
          ).copyWith(textScaler: TextScaler.linear(scale)),
          child: child!,
        ),
        home: Builder(
          builder: (context) => Scaffold(
            body: TextButton(
              onPressed: () => Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => detail
                      ? const AnimalDetailScreen(animalId: 11)
                      : AnimalUpdateScreen(detail: detail_test.model(11)),
                ),
              ),
              child: const Text('수정 열기'),
            ),
          ),
        ),
      ),
    ),
  );
  await t.tap(find.text('수정 열기'));
  await t.pumpAndSettle();
}

void main() {
  test('null and absent fields serialize to an empty PATCH', () {
    expect(AnimalUpdateRequest().toJson(), isEmpty);
    expect(AnimalUpdateRequest(memo: null, hatchDate: null).isEmpty, isTrue);
  });
  test(
    'empty morph/memo are explicit clears; name and custom species trim',
    () {
      expect(
        AnimalUpdateRequest(
          name: ' 새 이름 ',
          morph: '',
          memo: '',
          species: SpeciesSelection.custom(' 직접 종 '),
        ).toJson(),
        {'name': '새 이름', 'morph': '', 'memo': '', 'speciesName': '직접 종'},
      );
    },
  );
  test('server ID and enum/date fields use exact backend names', () {
    expect(
      AnimalUpdateRequest(
        species: SpeciesSelection.server(
          const Species(
            id: 6,
            name: '선택 종',
            shape: 'gecko',
            category: 'REPTILE',
          ),
        ),
        sex: AnimalSex.female,
        hatchDate: DateTime(2024, 7, 12),
        feedIntervalDays: 60,
      ).toJson(),
      {
        'speciesId': 6,
        'sex': 'FEMALE',
        'hatchDate': '2024-07-12',
        'feedIntervalDays': 60,
      },
    );
  });
  test('unchanged fields and unknown original species ID are omitted', () {
    final d = detail_test.model(11);
    expect(
      AnimalUpdateRequest.changes(
        original: d,
        name: d.name,
        morph: d.morph ?? '',
        memo: d.memo ?? '',
        feedIntervalDays: d.feedIntervalDays,
        sex: d.sex,
        hatchDate: DateTime.parse(d.hatchDate!),
      ).toJson(),
      isEmpty,
    );
  });
  for (final days in [0, -1, 61]) {
    test(
      'reject invalid feed interval $days',
      () => expect(
        () => AnimalUpdateRequest(feedIntervalDays: days),
        throwsArgumentError,
      ),
    );
  }
  for (final name in ['', '   ', 'x' * 31]) {
    test(
      'reject invalid name length ${name.length}',
      () => expect(() => AnimalUpdateRequest(name: name), throwsArgumentError),
    );
  }
  test('reject too long optional text and future KST hatch date', () {
    expect(() => AnimalUpdateRequest(morph: 'x' * 41), throwsArgumentError);
    expect(() => AnimalUpdateRequest(memo: 'x' * 301), throwsArgumentError);
    expect(
      () => AnimalUpdateRequest(
        hatchDate: DateTime(2026, 12, 12),
        now: DateTime.utc(2026, 12, 10),
      ),
      throwsArgumentError,
    );
    expect(
      AnimalUpdateRequest(
        hatchDate: DateTime(2026, 12, 11),
        now: DateTime.utc(2026, 12, 10, 15),
      ).toJson()['hatchDate'],
      '2026-12-11',
    );
  });
  test('PATCH path, method, selected animal ID and response DTO', () async {
    final adapter = detail_test.Adapter({
      'success': true,
      'data': detail_test.full(),
      'error': null,
    });
    final client = ApiClient(configuration: config(), adapter: adapter);
    addTearDown(client.close);
    final r = ApiAnimalRepository(client, isAuthenticated: () => true);
    final d = await r.update(11, AnimalUpdateRequest(memo: ''));
    expect(d.id, 11);
    expect(adapter.request!.method, 'PATCH');
    expect(adapter.request!.path, '/api/v1/animals/11');
    expect(adapter.request!.data, {'memo': ''});
  });
  test(
    'unauthenticated, invalid ID and no-change requests never reach adapter',
    () async {
      final adapter = detail_test.Adapter(null);
      final client = ApiClient(configuration: config(), adapter: adapter);
      addTearDown(client.close);
      var allowed = false;
      final r = ApiAnimalRepository(client, isAuthenticated: () => allowed);
      await expectLater(
        r.update(11, AnimalUpdateRequest(name: '이름')),
        throwsA(isA<AnimalAuthenticationRequired>()),
      );
      allowed = true;
      await expectLater(
        r.update(-1, AnimalUpdateRequest(name: '이름')),
        throwsArgumentError,
      );
      await expectLater(
        r.update(11, AnimalUpdateRequest()),
        throwsArgumentError,
      );
      expect(adapter.calls, 0);
    },
  );
  for (final data in [
    null,
    {'id': 12},
    {...detail_test.full(), 'id': 12, 'alerts': []},
  ]) {
    test('reject missing, malformed or other animal response $data', () async {
      final adapter = detail_test.Adapter({
        'success': true,
        'data': data,
        'error': null,
      });
      final client = ApiClient(configuration: config(), adapter: adapter);
      addTearDown(client.close);
      await expectLater(
        ApiAnimalRepository(
          client,
          isAuthenticated: () => true,
        ).update(11, AnimalUpdateRequest(memo: '')),
        throwsA(isA<ApiException>()),
      );
    });
  }
  test(
    'deduplicate pending PATCH and publish detail and selected summary',
    () async {
      final r = UpdateRepo()..pendingWrite = Completer<AnimalDetail>();
      final c = setup(r);
      await c.list.load();
      final detail = AnimalDetailController(r, c.list);
      addTearDown(detail.dispose);
      await detail.load(11);
      final saving = c.save(AnimalUpdateRequest(name: '수정된 이름'));
      await c.save(AnimalUpdateRequest(name: '중복'));
      expect(r.writes, 1);
      // Keep post-write refresh pending so the response snapshot is observable.
      r.pending = true;
      r.pendingWrite!.complete(value());
      await saving;
      expect(c.phase, AnimalUpdatePhase.saved);
      expect(detail.data!.name, '수정된 이름');
      expect(c.list.animals.firstWhere((a) => a.id == 11).name, '수정된 이름');
    },
  );
  test('late detail and list GETs cannot overwrite confirmed PATCH', () async {
    final r = UpdateRepo();
    final c = setup(r);
    await c.list.load();
    r.pending = r.pendingDetails = true;
    final d = AnimalDetailController(r, c.list);
    addTearDown(d.dispose);
    final oldDetail = d.load(11);
    final oldList = c.list.load(refresh: true);
    await Future<void>.delayed(Duration.zero);
    await c.save(AnimalUpdateRequest(name: '수정된 이름'));
    expect(r.detailTokens.first!.isCancelled, isTrue);
    r.requestsById.first.complete(detail_test.model(11));
    r.requests.first.complete(list_test.rows());
    await Future.wait([oldDetail, oldList]);
    expect(d.data!.name, '수정된 이름');
    expect(c.list.animals.firstWhere((a) => a.id == 11).name, '수정된 이름');
  });
  for (final entry in {
    400: AnimalUpdatePhase.invalid,
    401: AnimalUpdatePhase.signedOut,
    403: AnimalUpdatePhase.forbidden,
    404: AnimalUpdatePhase.notFound,
  }.entries) {
    test(
      'HTTP ${entry.key} preserves draft/server snapshot and maps safely',
      () async {
        final r = UpdateRepo()
          ..writeError = ApiException(
            ApiFailureKind.http,
            statusCode: entry.key,
          );
        final c = setup(r);
        await c.list.load();
        final before = c.list.animals;
        await c.save(AnimalUpdateRequest(memo: '입력 유지'));
        expect(c.phase, entry.value);
        expect(c.result, isNull);
        if (entry.key == 401) {
          expect(c.list.sessionIdentity, isNull);
        } else {
          expect(c.list.animals, before);
        }
        expect(r.writes, 1);
      },
    );
  }
  for (final kind in [
    ApiFailureKind.timeout,
    ApiFailureKind.connection,
    ApiFailureKind.invalidResponse,
    ApiFailureKind.cancelled,
  ]) {
    test(
      '$kind requires GET and explicit review without automatic retry',
      () async {
        final r = UpdateRepo()..writeError = ApiException(kind);
        final c = setup(r);
        await c.save(AnimalUpdateRequest(name: '변경'));
        expect(c.phase, AnimalUpdatePhase.uncertain);
        await c.save(AnimalUpdateRequest(name: '중복'));
        expect(r.writes, 1);
        await c.recheck();
        expect(c.phase, AnimalUpdatePhase.reviewed);
        expect(c.canSubmit, isFalse);
        c.acceptChecked();
        expect(c.original.name, '상세 11');
        expect(c.canSubmit, isTrue);
        expect(r.writes, 1);
      },
    );
  }
  test(
    'refresh failure preserves confirmed summary and failed recheck stays uncertain',
    () async {
      final r = UpdateRepo();
      final c = setup(r);
      await c.list.load();
      r.error = const ApiException(ApiFailureKind.connection);
      await c.save(AnimalUpdateRequest(name: '수정된 이름'));
      await Future<void>.delayed(Duration.zero);
      expect(c.list.animals.firstWhere((a) => a.id == 11).name, '수정된 이름');
      expect(c.list.phase, AnimalListPhase.error);
      // A separate edit intent encounters an uncertain write and failed GET.
      final other = AnimalUpdateController(r, c.list, value());
      addTearDown(other.dispose);
      r.writeError = const ApiException(ApiFailureKind.timeout);
      await other.save(AnimalUpdateRequest(memo: '변경'));
      await other.recheck();
      expect(other.phase, AnimalUpdatePhase.uncertain);
    },
  );
  test('session change cancels PATCH and discards late success', () async {
    final r = UpdateRepo()..pendingWrite = Completer<AnimalDetail>();
    final c = setup(r);
    final pending = c.save(AnimalUpdateRequest(name: '변경'));
    c.list.setSession(Object());
    r.pendingWrite!.complete(value());
    await pending;
    expect(r.writeToken!.isCancelled, isTrue);
    expect(c.phase, AnimalUpdatePhase.signedOut);
    expect(c.result, isNull);
    expect(c.list.animals, isEmpty);
  });
  test('signed out edit cannot dispatch PATCH', () async {
    final r = UpdateRepo();
    final c = setup(r, signedIn: false);
    await c.save(AnimalUpdateRequest(name: '변경'));
    expect(r.writes, 0);
    expect(c.phase, AnimalUpdatePhase.signedOut);
  });
  testWidgets(
    'actual detail edit route initializes actual fields and cancels without PATCH',
    (t) async {
      final r = UpdateRepo();
      final c = setup(r);
      await host(t, r, c.list, detail: true);
      await tapVisible(t, find.text('수정').first);
      expect(t.widget<TextFormField>(field('이름')).controller!.text, '상세 11');
      await t.enterText(field('이름'), '취소할 이름');
      await t.tap(find.byKey(const ValueKey('back')));
      await t.pumpAndSettle();
      expect(r.writes, 0);
      expect(find.text('상세 11'), findsWidgets);
    },
  );
  testWidgets('no changes, input validation, 400 and preserved form text', (
    t,
  ) async {
    final r = UpdateRepo();
    final c = setup(r);
    await host(t, r, c.list);
    await tapVisible(t, find.byKey(const ValueKey('save')));
    expect(find.text('변경된 내용이 없습니다.'), findsOneWidget);
    expect(r.writes, 0);
    await t.ensureVisible(field('이름'));
    await t.enterText(field('이름'), '');
    await tapVisible(t, find.byKey(const ValueKey('save')));
    expect(r.writes, 0);
    await t.ensureVisible(field('이름'));
    await t.enterText(field('이름'), '유지할 이름');
    r.writeError = const ApiException(ApiFailureKind.http, statusCode: 400);
    await tapVisible(t, find.byKey(const ValueKey('save')));
    expect(t.widget<TextFormField>(field('이름')).controller!.text, '유지할 이름');
    expect(r.sent!.toJson(), {'name': '유지할 이름'});
  });
  testWidgets(
    'save success returns from editor; ambiguous result blocks resubmission',
    (t) async {
      final r = UpdateRepo()
        ..writeError = const ApiException(ApiFailureKind.timeout);
      final c = setup(r);
      await host(t, r, c.list);
      await t.enterText(field('이름'), '변경');
      await tapVisible(t, find.byKey(const ValueKey('save')));
      expect(find.byKey(const ValueKey('update_status')), findsOneWidget);
      expect(r.writes, 1);
      await tapVisible(t, find.byKey(const ValueKey('update_recheck')));
      expect(find.byKey(const ValueKey('update_checked')), findsOneWidget);
      await tapVisible(t, find.byKey(const ValueKey('update_accept_checked')));
      expect(t.widget<TextFormField>(field('이름')).controller!.text, '상세 11');
      r.writeError = null;
      await t.ensureVisible(field('이름'));
      await t.enterText(field('이름'), '수정된 이름');
      await tapVisible(t, find.byKey(const ValueKey('save')));
      expect(find.text('수정 열기'), findsOneWidget);
      expect(r.writes, 2);
    },
  );
  testWidgets(
    'confirmed update returns to updated detail and shared home/list',
    (t) async {
      final r = UpdateRepo();
      final c = setup(r);
      await c.list.load();
      c.list.select(11);
      await host(t, r, c.list, detail: true);
      await tapVisible(t, find.text('수정').first);
      await t.enterText(field('이름'), '수정된 이름');
      await tapVisible(t, find.byKey(const ValueKey('save')));
      expect(find.byType(AnimalUpdateScreen), findsNothing);
      expect(find.text('수정된 이름'), findsWidgets);
      expect(c.list.selectedId, 11);
      expect(c.list.selected!.name, '수정된 이름');
      await list_test.host(t, c.list, home: const HomeScreen());
      expect(find.textContaining('수정된 이름'), findsWidgets);
      await list_test.host(t, c.list);
      expect(find.text('수정된 이름'), findsWidgets);
    },
  );
  testWidgets(
    'leaving uncertain editor refetches actual detail without a second PATCH',
    (t) async {
      final r = UpdateRepo()
        ..writeError = const ApiException(ApiFailureKind.timeout);
      final c = setup(r);
      await host(t, r, c.list, detail: true);
      await tapVisible(t, find.text('수정').first);
      await t.enterText(field('이름'), '변경');
      await tapVisible(t, find.byKey(const ValueKey('save')));
      final count = r.details;
      await t.binding.handlePopRoute();
      await t.pumpAndSettle();
      expect(r.details, count + 1);
      expect(r.writes, 1);
      expect(find.byType(AnimalUpdateScreen), findsNothing);
    },
  );
  test('disposed writer cancels and ignores late result', () async {
    final r = UpdateRepo()..pendingWrite = Completer<AnimalDetail>();
    final list = AnimalListController(r)..setSession(Object());
    addTearDown(list.dispose);
    final c = AnimalUpdateController(r, list, detail_test.model(11));
    final pending = c.save(AnimalUpdateRequest(name: '변경'));
    c.dispose();
    r.pendingWrite!.complete(value());
    await pending;
    expect(r.writeToken!.isCancelled, isTrue);
    expect(list.lastUpdatedDetail, isNull);
  });
  test('capability revoked during PATCH cannot publish a result', () async {
    final r = UpdateRepo()..pendingWrite = Completer<AnimalDetail>();
    final c = setup(r);
    final pending = c.save(AnimalUpdateRequest(name: '변경'));
    r.canCreate = false;
    r.pendingWrite!.complete(value());
    await pending;
    expect(c.phase, AnimalUpdatePhase.signedOut);
    expect(c.list.sessionIdentity, isNull);
  });
  test(
    'session change ignores late failed PATCH and late recheck response',
    () async {
      final r = UpdateRepo()..pendingWrite = Completer<AnimalDetail>();
      final c = setup(r);
      final pending = c.save(AnimalUpdateRequest(name: '변경'));
      c.list.setSession(Object());
      r.pendingWrite!.completeError(const ApiException(ApiFailureKind.timeout));
      await pending;
      expect(c.phase, AnimalUpdatePhase.signedOut);
      final r2 = UpdateRepo()
        ..writeError = const ApiException(ApiFailureKind.timeout);
      final c2 = setup(r2);
      await c2.save(AnimalUpdateRequest(name: '변경'));
      r2.pendingDetails = true;
      final checking = c2.recheck();
      c2.list.setSession(Object());
      r2.requestsById.single.complete(value());
      await checking;
      expect(c2.checked, isNull);
      expect(c2.phase, AnimalUpdatePhase.signedOut);
    },
  );
  test('5xx and malformed success are uncertain, not safe to resend', () async {
    final r = UpdateRepo()
      ..writeError = const ApiException(ApiFailureKind.http, statusCode: 500);
    final c = setup(r);
    await c.save(AnimalUpdateRequest(name: '변경'));
    expect(c.phase, AnimalUpdatePhase.uncertain);
    expect(c.canSubmit, isFalse);
  });
  testWidgets(
    'real server species selection submits its ID without guessing original ID',
    (t) async {
      final r = UpdateRepo()
        ..writeError = const ApiException(ApiFailureKind.http, statusCode: 400);
      final c = setup(r);
      await host(t, r, c.list);
      await tapVisible(t, find.byKey(const ValueKey('edit_종')));
      await tapVisible(
        t,
        find.byKey(const ValueKey('pet_species_option_계약 종')),
      );
      await tapVisible(
        t,
        find.byKey(const ValueKey('pet_species_confirm_button')),
      );
      await tapVisible(t, find.byKey(const ValueKey('save')));
      expect(r.sent!.toJson(), {'speciesId': 6});
    },
  );
  testWidgets('custom species input remains text without a fabricated ID', (
    t,
  ) async {
    final r = UpdateRepo()
      ..writeError = const ApiException(ApiFailureKind.http, statusCode: 400);
    final c = setup(r);
    await host(t, r, c.list);
    await tapVisible(t, find.byKey(const ValueKey('edit_종')));
    await t.enterText(
      find.byKey(const ValueKey('pet_species_search_field')),
      '직접 입력 종',
    );
    await t.pumpAndSettle();
    await tapVisible(
      t,
      find.byKey(const ValueKey('pet_species_confirm_button')),
    );
    await tapVisible(t, find.byKey(const ValueKey('save')));
    expect(r.sent!.toJson(), {'speciesName': '직접 입력 종'});
  });
  testWidgets(
    'species/date cancellation and memo editing preserve remaining fields',
    (t) async {
      final r = UpdateRepo()
        ..writeError = const ApiException(ApiFailureKind.http, statusCode: 400);
      final c = setup(r);
      await host(t, r, c.list);
      await tapVisible(t, find.byKey(const ValueKey('edit_종')));
      await tapVisible(
        t,
        find.byKey(const ValueKey('pet_species_picker_close')),
      );
      await tapVisible(t, find.byKey(const ValueKey('edit_해칭일')));
      await tapVisible(t, find.byKey(const ValueKey('pet_hatching_close')));
      await t.ensureVisible(field('메모'));
      await t.enterText(field('메모'), '');
      await tapVisible(t, find.byKey(const ValueKey('save')));
      expect(r.sent!.toJson(), {'memo': ''});
    },
  );
  testWidgets(
    'month-only hatch date is not fabricated and cannot be submitted',
    (t) async {
      final r = UpdateRepo();
      final c = setup(r);
      await host(t, r, c.list);
      await tapVisible(t, find.byKey(const ValueKey('edit_해칭일')));
      await tapVisible(
        t,
        find.byKey(const ValueKey('pet_hatching_month_only')),
      );
      await tapVisible(t, find.byKey(const ValueKey('pet_hatching_confirm')));
      await tapVisible(t, find.byKey(const ValueKey('save')));
      expect(r.writes, 0);
      expect(find.text('서버 저장에는 정확한 해칭일이 필요합니다. 날짜를 선택해 주세요.'), findsOneWidget);
    },
  );
  testWidgets(
    'pending save deduplicates taps and system back cannot lose unknown write',
    (t) async {
      final r = UpdateRepo()..pendingWrite = Completer<AnimalDetail>();
      final c = setup(r);
      await host(t, r, c.list);
      await t.enterText(field('이름'), '수정된 이름');
      FocusManager.instance.primaryFocus?.unfocus();
      await t.pumpAndSettle();
      await t.ensureVisible(find.byKey(const ValueKey('save')));
      await t.tap(find.byKey(const ValueKey('save')));
      await t.pump();
      await t.binding.handlePopRoute();
      await t.pump();
      expect(r.writes, 1);
      expect(find.byType(AnimalUpdateScreen), findsOneWidget);
      r.pendingWrite!.complete(value());
      await t.pumpAndSettle();
      expect(find.text('수정 열기'), findsOneWidget);
    },
  );
  testWidgets(
    'session switch removes old account form without applying response',
    (t) async {
      final r = UpdateRepo();
      final c = setup(r);
      await host(t, r, c.list);
      c.list.setSession(Object());
      await t.pumpAndSettle();
      expect(find.byKey(const ValueKey('edit_이름')), findsNothing);
      expect(r.writes, 0);
    },
  );
  testWidgets(
    '05-5 route returns chosen days into existing edit form without saving',
    (t) async {
      final r = UpdateRepo();
      final c = setup(r);
      await host(t, r, c.list, detail: true);
      await tapVisible(t, find.byKey(const ValueKey('detail_feed_interval')));
      await t.drag(
        find.byKey(const ValueKey('feeding_cycle_wheel')),
        const Offset(0, -80),
      );
      await t.pumpAndSettle();
      await tapVisible(t, find.byKey(const ValueKey('feeding_cycle_save')));
      expect(find.byType(AnimalUpdateScreen), findsOneWidget);
      expect(
        t.widget<TextFormField>(field('급여 주기')).controller!.text,
        isNot('4'),
      );
      expect(r.writes, 0);
    },
  );
  for (final size in [
    const Size(390, 844),
    const Size(360, 800),
    const Size(320, 640),
  ]) {
    for (final scale in [1.0, 1.5, 2.0]) {
      testWidgets('service form layout $size text $scale', (t) async {
        final r = UpdateRepo();
        final c = setup(r);
        await host(t, r, c.list, size: size, scale: scale);
        await t.ensureVisible(find.byKey(const ValueKey('save')));
        await t.pumpAndSettle();
        expect(t.takeException(), isNull);
        expect(find.text('욱이'), findsNothing);
        expect(r.writes, 0);
      });
    }
  }
  testWidgets(
    '05-5 service sheet accepts 60-day contract without fake next date/time',
    (t) async {
      await t.pumpWidget(
        MaterialApp(
          theme: AppTheme.mist,
          home: Scaffold(
            body: const FeedingCycleSettingsSheet(
              initialDays: 60,
              service: true,
            ),
          ),
        ),
      );
      expect(find.text('60일마다'), findsWidgets);
      expect(find.text('10월 24일 (토)'), findsNothing);
      expect(find.text('알림 시간'), findsNothing);
      expect(t.takeException(), isNull);
    },
  );
}
