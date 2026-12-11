import 'dart:async';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tail_friends/core/design_system/design_system.dart';
import 'package:tail_friends/core/network/api_client.dart';
import 'package:tail_friends/core/network/api_exception.dart';
import 'package:tail_friends/core/network/app_api_scope.dart';
import 'package:tail_friends/features/pets/data/animal_cooling_dto.dart';
import 'package:tail_friends/features/pets/data/animal_detail_dto.dart';
import 'package:tail_friends/features/pets/data/animal_repository.dart';
import 'package:tail_friends/features/pets/domain/animal_detail.dart';
import 'package:tail_friends/features/pets/presentation/animal_cooling_controller.dart';
import 'package:tail_friends/features/pets/presentation/animal_detail_controller.dart';
import 'package:tail_friends/features/pets/presentation/animal_detail_screen.dart';
import 'package:tail_friends/features/pets/presentation/animal_list_controller.dart';
import 'package:tail_friends/features/pets/presentation/cooling_mode_screen.dart';
import 'animal_detail_api_test.dart' as details;
import 'animal_home_api_test.dart' as homes;
import 'animal_list_api_test.dart' as lists;
import 'animal_update_api_test.dart' as updates;

AnimalDetail model(int id, {AnimalCooling? cooling}) {
  final d = details.full();
  d['id'] = id;
  d['alerts'] = [];
  d['cooling'] = cooling == null
      ? null
      : {'startDate': cooling.startDate, 'endDate': cooling.endDate};
  return AnimalDetailDto.fromJson(d).toDomain();
}

class Repo extends homes.Repo {
  int puts = 0;
  int? sentId;
  AnimalCoolingRequest? coolingSent;
  CancelToken? putToken;
  Object? putError;
  Completer<AnimalCooling?>? pendingPut;
  final serverCooling = <int, AnimalCooling?>{};
  @override
  Future<AnimalCooling?> changeCooling(
    int id,
    AnimalCoolingRequest request, {
    CancelToken? cancelToken,
  }) async {
    puts++;
    sentId = id;
    coolingSent = request;
    putToken = cancelToken;
    if (putError != null) throw putError!;
    final value = pendingPut == null
        ? (request.startDate == null
              ? null
              : AnimalCooling(
                  startDate: request.startDate!,
                  endDate: request.endDate,
                ))
        : await pendingPut!.future;
    serverCooling[id] = value;
    return value;
  }

  @override
  Future<AnimalDetail> detail(int id, {CancelToken? cancelToken}) async {
    final value = await super.detail(id, cancelToken: cancelToken);
    return pendingDetails ? value : model(id, cooling: serverCooling[id]);
  }
}

AnimalCoolingController setup(
  Repo r, {
  bool signedIn = true,
  AnimalCooling? current,
}) {
  final list = AnimalListController(r);
  if (signedIn) list.setSession(Object());
  final c = AnimalCoolingController(r, list, model(11, cooling: current));
  addTearDown(() {
    c.dispose();
    list.dispose();
  });
  return c;
}

void choose(AnimalCoolingController c) {
  c.setEnabled(true);
  c.setDate(start: true, value: '2026-12-20');
  c.setDate(start: false, value: '2027-02-20');
}

Future<void> host(
  WidgetTester t,
  AnimalCoolingController c, {
  bool fromDetail = false,
  Size size = const Size(390, 844),
  double scale = 1,
}) async {
  await t.binding.setSurfaceSize(size);
  addTearDown(() => t.binding.setSurfaceSize(null));
  await t.pumpWidget(
    AppApiScope(
      speciesRepository: lists.SpeciesRepo(),
      animalRepository: c.repository,
      animalListController: c.list,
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
              onPressed: () => fromDetail
                  ? Navigator.push<void>(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const AnimalDetailScreen(animalId: 11),
                      ),
                    )
                  : showAnimalCoolingSheet(context, c),
              child: const Text('열기'),
            ),
          ),
        ),
      ),
    ),
  );
  await t.tap(find.text('열기'));
  await t.pumpAndSettle();
}

void main() {
  test('PUT exact date fields and explicit null/null off policy', () {
    expect(AnimalCoolingRequest().toJson(), {
      'startDate': null,
      'endDate': null,
    });
    expect(AnimalCoolingRequest(startDate: '2026-12-20').toJson(), {
      'startDate': '2026-12-20',
      'endDate': null,
    });
    expect(
      AnimalCoolingRequest(
        startDate: '2026-12-20',
        endDate: '2026-12-20',
      ).endDate,
      '2026-12-20',
    );
    expect(
      () => AnimalCoolingRequest(endDate: '2026-12-20'),
      throwsArgumentError,
    );
    expect(
      () =>
          AnimalCoolingRequest(startDate: '2026-12-20', endDate: '2026-12-19'),
      throwsArgumentError,
    );
  });
  for (final bad in [
    '2026-02-30',
    '2026-13-01',
    '20-01-01',
    '',
    '2026-01-01T00:00:00Z',
  ]) {
    test('invalid date $bad is rejected', () {
      expect(() => AnimalCoolingRequest(startDate: bad), throwsFormatException);
    });
  }
  for (final bad in [
    null,
    {},
    {'cooling': []},
    {'cooling': {}},
    {
      'cooling': {'startDate': null},
    },
    {
      'cooling': {'startDate': '2026-12-20', 'endDate': '2026-12-19'},
    },
  ]) {
    test(
      'invalid response $bad is rejected',
      () => expect(
        () => AnimalCoolingResponse.fromJson(bad),
        throwsFormatException,
      ),
    );
  }
  test('nullable end and disabled response parse without inventing dates', () {
    expect(AnimalCoolingResponse.fromJson({'cooling': null}).cooling, isNull);
    final v = AnimalCoolingResponse.fromJson({
      'cooling': {'startDate': '2026-12-20', 'endDate': null},
    }).cooling!;
    expect(v.startDate, '2026-12-20');
    expect(v.endDate, isNull);
  });
  test('repository uses exact ID, PUT and 200 contract', () async {
    final a = lists.Adapter({
      'success': true,
      'data': {
        'cooling': {'startDate': '2026-12-20', 'endDate': null},
      },
      'error': null,
    });
    final client = ApiClient(configuration: updates.config(), adapter: a);
    addTearDown(client.close);
    final r = ApiAnimalRepository(client, isAuthenticated: () => true);
    final result = await r.changeCooling(
      11,
      AnimalCoolingRequest(startDate: '2026-12-20'),
    );
    expect(result!.startDate, '2026-12-20');
    expect(a.sent!.path, '/api/v1/animals/11/cooling');
    expect(a.sent!.method, 'PUT');
    expect(a.sent!.data, {'startDate': '2026-12-20', 'endDate': null});
    expect(a.sent!.queryParameters, isEmpty);
  });
  test('repository off parses 200 cooling:null, not 204', () async {
    final a = lists.Adapter({
      'success': true,
      'data': {'cooling': null},
      'error': null,
    });
    final client = ApiClient(configuration: updates.config(), adapter: a);
    addTearDown(client.close);
    expect(
      await ApiAnimalRepository(
        client,
        isAuthenticated: () => true,
      ).changeCooling(11, AnimalCoolingRequest()),
      isNull,
    );
  });
  test(
    'unauthenticated and invalid ID requests never reach transport',
    () async {
      final a = lists.Adapter(null);
      final client = ApiClient(configuration: updates.config(), adapter: a);
      addTearDown(client.close);
      final r = ApiAnimalRepository(client, isAuthenticated: () => false);
      await expectLater(
        r.changeCooling(11, AnimalCoolingRequest()),
        throwsA(isA<AnimalAuthenticationRequired>()),
      );
      await expectLater(
        r.changeCooling(0, AnimalCoolingRequest()),
        throwsArgumentError,
      );
      expect(a.calls, 0);
    },
  );
  for (final status in [204, 400, 401, 403, 404, 500]) {
    test('repository handles HTTP $status', () async {
      final a = lists.Adapter({
        'success': false,
        'data': null,
        'error': {'code': 'INVALID_INPUT', 'message': 'test'},
      }, status: status);
      final client = ApiClient(configuration: updates.config(), adapter: a);
      addTearDown(client.close);
      await expectLater(
        ApiAnimalRepository(
          client,
          isAuthenticated: () => true,
        ).changeCooling(11, AnimalCoolingRequest()),
        throwsA(isA<ApiException>()),
      );
    });
  }
  test('no changes and no start selection are blocked', () async {
    final r = Repo();
    final c = setup(r);
    await c.save();
    expect(r.puts, 0);
    c.setEnabled(true);
    expect(c.canSave, isFalse);
    expect(c.startDate, isNull);
    choose(c);
    c.setDate(start: false, value: '2026-12-19');
    expect(c.canSave, isFalse);
  });
  test('signed-out controller cannot send protected request', () async {
    final r = Repo();
    final c = setup(r, signedIn: false);
    choose(c);
    await c.save();
    expect(r.puts, 0);
  });
  test(
    'success updates correct mutation ID and refetches derived status',
    () async {
      final r = Repo();
      final c = setup(r);
      await c.list.load();
      c.list.select(11);
      final other = c.list.animals.where((a) => a.id != 11).toList();
      final d = AnimalDetailController(r, c.list);
      addTearDown(d.dispose);
      await d.load(11);
      choose(c);
      await c.save();
      await Future<void>.delayed(Duration.zero);
      expect(c.phase, AnimalCoolingPhase.saved);
      expect(r.sentId, 11);
      expect(c.list.lastCoolingChangedId, 11);
      expect(c.list.selectedId, 11);
      expect(d.data!.cooling!.startDate, '2026-12-20');
      expect(
        c.list.animals.where((a) => a.id != 11).map((a) => a.id),
        other.map((a) => a.id),
      );
    },
  );
  test(
    'disable current setting sends null/null and no inferred period',
    () async {
      final r = Repo();
      final c = setup(r, current: const AnimalCooling(startDate: '2026-12-20'));
      c.setEnabled(false);
      await c.save();
      expect(r.coolingSent!.toJson(), {'startDate': null, 'endDate': null});
    },
  );
  test('pending duplicate saves and editing are blocked', () async {
    final r = Repo()..pendingPut = Completer<AnimalCooling?>();
    final c = setup(r);
    choose(c);
    final p = c.save();
    await c.save();
    c.setEnabled(false);
    expect(r.puts, 1);
    expect(c.enabled, isTrue);
    r.pendingPut!.complete(
      const AnimalCooling(startDate: '2026-12-20', endDate: '2027-02-20'),
    );
    await p;
  });
  for (final status in [400, 401, 403, 404]) {
    test(
      'controller maps HTTP $status without committing local mutation',
      () async {
        final r = Repo()
          ..putError = ApiException(ApiFailureKind.server, statusCode: status);
        final c = setup(r);
        choose(c);
        await c.save();
        expect(c.phase, switch (status) {
          400 => AnimalCoolingPhase.invalid,
          401 => AnimalCoolingPhase.signedOut,
          403 => AnimalCoolingPhase.forbidden,
          _ => AnimalCoolingPhase.notFound,
        });
        expect(c.list.lastCoolingChangedId, isNull);
      },
    );
  }
  test(
    'timeout has no automatic PUT retry and requires explicit readback review',
    () async {
      final r = Repo()..putError = const ApiException(ApiFailureKind.timeout);
      final c = setup(r);
      choose(c);
      await c.save();
      await c.save();
      expect(r.puts, 1);
      expect(c.phase, AnimalCoolingPhase.uncertain);
      r.serverCooling[11] = const AnimalCooling(startDate: '2026-12-20');
      await c.recheck();
      expect(c.phase, AnimalCoolingPhase.reviewed);
      c.acceptChecked();
      expect(c.endDate, isNull);
      expect(c.canSave, isFalse);
    },
  );
  test('newer mutation invalidates an older uncertain readback', () async {
    final r = Repo()..putError = const ApiException(ApiFailureKind.connection);
    final c = setup(r);
    choose(c);
    await c.save();
    r.pendingDetails = true;
    final p = c.recheck();
    await Future<void>.delayed(Duration.zero);
    c.list.updated(model(29), session: c.list.sessionIdentity!);
    r.requestsById.last.complete(model(11));
    await p;
    expect(c.phase, AnimalCoolingPhase.uncertain);
  });
  test(
    'session switch cancels write and ignores late successful result',
    () async {
      final r = Repo()..pendingPut = Completer<AnimalCooling?>();
      final c = setup(r);
      choose(c);
      final p = c.save();
      c.list.setSession(Object());
      expect(r.putToken!.isCancelled, isTrue);
      r.pendingPut!.complete(
        const AnimalCooling(startDate: '2026-12-20', endDate: '2027-02-20'),
      );
      await p;
      expect(c.phase, AnimalCoolingPhase.signedOut);
      expect(c.list.lastCoolingChangedId, isNull);
    },
  );
  test('disposal cancels and does not publish late write', () async {
    final r = Repo()..pendingPut = Completer<AnimalCooling?>();
    final l = AnimalListController(r)..setSession(Object());
    final c = AnimalCoolingController(r, l, model(11));
    choose(c);
    final p = c.save();
    c.dispose();
    r.pendingPut!.complete(
      const AnimalCooling(startDate: '2026-12-20', endDate: '2027-02-20'),
    );
    await p;
    expect(r.putToken!.isCancelled, isTrue);
    expect(l.lastCoolingChangedId, isNull);
    l.dispose();
  });
  testWidgets(
    'normal detail opens existing cooling UI; cancellation does not save',
    (t) async {
      final r = Repo();
      final c = setup(r);
      await host(t, c, fromDetail: true);
      await updates.tapVisible(
        t,
        find.byKey(const ValueKey('pet_detail_manage_쿨링(휴면) 모드')),
      );
      expect(find.text('쿨링 설정 저장'), findsOneWidget);
      await t.tap(find.byKey(const ValueKey('close')));
      await t.pumpAndSettle();
      expect(r.puts, 0);
      expect(find.byType(AnimalDetailScreen), findsOneWidget);
    },
  );
  testWidgets('real-ID sheet binds switch/date fields and explicit save', (
    t,
  ) async {
    final r = Repo();
    final c = setup(r);
    choose(c);
    await host(t, c);
    expect(find.text('12월 20일'), findsOneWidget);
    await updates.tapVisible(t, find.byKey(const ValueKey('cooling_no_end')));
    expect(c.endDate, isNull);
    await updates.tapVisible(t, find.byKey(const ValueKey('save')));
    expect(r.sentId, 11);
    expect(r.coolingSent!.startDate, '2026-12-20');
    expect(find.text('열기'), findsOneWidget);
  });
  testWidgets('pending request blocks close and system back', (t) async {
    final r = Repo()..pendingPut = Completer<AnimalCooling?>();
    final c = setup(r);
    choose(c);
    await host(t, c);
    await t.ensureVisible(find.byKey(const ValueKey('save')));
    await t.pumpAndSettle();
    await t.tap(find.byKey(const ValueKey('save')));
    await t.pump();
    await t.tap(find.byKey(const ValueKey('close')));
    await t.binding.handlePopRoute();
    await t.pump();
    expect(r.puts, 1);
    r.pendingPut!.complete(
      const AnimalCooling(startDate: '2026-12-20', endDate: '2027-02-20'),
    );
    await t.pumpAndSettle();
    expect(find.text('열기'), findsOneWidget);
  });
  test(
    'repository rejects successful envelope with different saved dates',
    () async {
      final a = lists.Adapter({
        'success': true,
        'data': {'cooling': null},
        'error': null,
      });
      final client = ApiClient(configuration: updates.config(), adapter: a);
      addTearDown(client.close);
      await expectLater(
        ApiAnimalRepository(
          client,
          isAuthenticated: () => true,
        ).changeCooling(11, AnimalCoolingRequest(startDate: '2026-12-20')),
        throwsA(isA<ApiException>()),
      );
    },
  );
  test('deleted animal cannot be resurrected by late cooling write', () async {
    final r = Repo()..pendingPut = Completer<AnimalCooling?>();
    final c = setup(r);
    choose(c);
    final p = c.save();
    c.list.removed(11, session: c.list.sessionIdentity!);
    r.pendingPut!.complete(
      const AnimalCooling(startDate: '2026-12-20', endDate: '2027-02-20'),
    );
    await p;
    expect(c.phase, AnimalCoolingPhase.notFound);
    expect(c.list.lastCoolingChangedId, isNull);
  });
  test('old detail GET cannot overwrite fresh post-PUT snapshot', () async {
    final r = Repo()..pendingDetails = true;
    final c = setup(r);
    final d = AnimalDetailController(r, c.list);
    addTearDown(d.dispose);
    final old = d.load(11);
    await Future<void>.delayed(Duration.zero);
    choose(c);
    await c.save();
    await Future<void>.delayed(Duration.zero);
    expect(r.requestsById.length, 2);
    expect(d.data, isNull);
    r.requestsById.first.complete(model(11));
    await old;
    r.requestsById.last.complete(
      model(
        11,
        cooling: const AnimalCooling(
          startDate: '2026-12-20',
          endDate: '2027-02-20',
        ),
      ),
    );
    await Future<void>.delayed(Duration.zero);
    expect(d.data!.cooling!.startDate, '2026-12-20');
    expect(r.detailTokens.first!.isCancelled, isTrue);
  });
  testWidgets(
    'calendar cancel preserves start; explicit confirmation chooses date',
    (t) async {
      final c = setup(Repo());
      await host(t, c);
      await t.tap(find.byKey(const ValueKey('mode')));
      await t.pumpAndSettle();
      await t.tap(find.byKey(const ValueKey('start')));
      await t.pumpAndSettle();
      final labels = MaterialLocalizations.of(
        t.element(find.byType(DatePickerDialog)),
      );
      await t.tap(find.text(labels.cancelButtonLabel));
      await t.pumpAndSettle();
      expect(c.startDate, isNull);
      await t.tap(find.byKey(const ValueKey('start')));
      await t.pumpAndSettle();
      await t.tap(find.text(labels.okButtonLabel));
      await t.pumpAndSettle();
      expect(c.startDate, isNotNull);
      expect(c.canSave, isTrue);
      expect((c.repository as Repo).puts, 0);
    },
  );
  test(
    'failed readback never reopens PUT without observing server state',
    () async {
      final r = Repo()..putError = const ApiException(ApiFailureKind.timeout);
      final c = setup(r);
      choose(c);
      await c.save();
      r.pendingDetails = true;
      final p = c.recheck();
      await Future<void>.delayed(Duration.zero);
      r.requestsById.last.completeError(
        const ApiException(ApiFailureKind.http, statusCode: 400),
      );
      await p;
      expect(c.phase, AnimalCoolingPhase.uncertain);
      await c.save();
      expect(r.puts, 1);
    },
  );
  for (final size in [
    const Size(390, 844),
    const Size(360, 800),
    const Size(320, 640),
  ]) {
    for (final scale in [1.0, 1.5, 2.0]) {
      testWidgets('cooling sheet responsive $size scale $scale', (t) async {
        final c = setup(Repo());
        await host(t, c, size: size, scale: scale);
        await t.ensureVisible(find.byKey(const ValueKey('save')));
        await t.pumpAndSettle();
        expect(t.takeException(), isNull);
      });
    }
  }
}
