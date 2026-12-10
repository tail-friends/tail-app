import 'dart:async';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tail_friends/core/design_system/design_system.dart';
import 'package:tail_friends/core/network/api_client.dart';
import 'package:tail_friends/core/network/api_exception.dart';
import 'package:tail_friends/core/network/app_api_scope.dart';
import 'package:tail_friends/features/pets/data/animal_home_dto.dart';
import 'package:tail_friends/features/pets/data/animal_detail_dto.dart';
import 'package:tail_friends/features/pets/data/animal_repository.dart';
import 'package:tail_friends/features/pets/domain/animal_detail.dart';
import 'package:tail_friends/features/pets/domain/animal_home_selection.dart';
import 'package:tail_friends/features/pets/presentation/animal_home_controller.dart';
import 'package:tail_friends/features/pets/presentation/animal_home_screen.dart';
import 'package:tail_friends/features/pets/presentation/animal_detail_controller.dart';
import 'package:tail_friends/features/pets/presentation/animal_detail_screen.dart';
import 'package:tail_friends/features/pets/presentation/animal_list_controller.dart';
import 'animal_detail_api_test.dart' as detail_test;
import 'animal_list_api_test.dart' as list_test;
import 'animal_update_api_test.dart' as update_test;
import 'animal_delete_api_test.dart' as delete_test;

const pond = AnimalHomeSelection.builtIn(AnimalHome.pond);
AnimalDetail detail(
  int id, {
  AnimalHomeSelection? home,
  bool character = true,
}) {
  final d = detail_test.full();
  d['id'] = id;
  d['name'] = '사육장 개체 $id';
  d['alerts'] = [];
  if (!character) {
    d['character'] = null;
  } else if (home != null) {
    d['character']['home'] = home.home?.name;
    d['character']['enclosureId'] = home.enclosureId;
  }
  return AnimalDetailDto.fromJson(d).toDomain();
}

class Repo extends delete_test.Repo {
  int changes = 0;
  AnimalHomeRequest? homeSent;
  CancelToken? homeToken;
  final homeIds = <int>[];
  Object? homeError;
  Completer<AnimalHomeSelection>? pendingHome;
  final serverHomes = <int, AnimalHomeSelection>{};
  bool noCharacter = false;
  @override
  Future<AnimalHomeSelection> changeHome(
    int id,
    AnimalHomeRequest request, {
    CancelToken? cancelToken,
  }) async {
    changes++;
    homeSent = request;
    homeToken = cancelToken;
    homeIds.add(id);
    if (homeError != null) throw homeError!;
    final choice = pendingHome == null
        ? request.selection
        : await pendingHome!.future;
    serverHomes[id] = choice;
    return choice;
  }

  @override
  Future<AnimalDetail> detail(int id, {CancelToken? cancelToken}) async {
    final v = await super.detail(id, cancelToken: cancelToken);
    if (pendingDetails) return v;
    return animalDetail(id, home: serverHomes[id], character: !noCharacter);
  }
}

AnimalDetail animalDetail(
  int id, {
  AnimalHomeSelection? home,
  bool character = true,
}) => detail(id, home: home, character: character);
AnimalHomeController setup(
  Repo r, {
  bool signedIn = true,
  bool character = true,
}) {
  final l = AnimalListController(r);
  if (signedIn) l.setSession(Object());
  final c = AnimalHomeController(r, l, detail(11, character: character));
  addTearDown(() {
    c.dispose();
    l.dispose();
  });
  return c;
}

Future<void> host(
  WidgetTester t,
  Repo r,
  AnimalListController l, {
  bool fromDetail = false,
  bool character = true,
  Size size = const Size(390, 844),
  double scale = 1,
}) async {
  await t.binding.setSurfaceSize(size);
  addTearDown(() => t.binding.setSurfaceSize(null));
  await t.pumpWidget(
    AppApiScope(
      speciesRepository: list_test.SpeciesRepo(),
      animalRepository: r,
      animalListController: l,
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
                  builder: (_) => fromDetail
                      ? const AnimalDetailScreen(animalId: 11)
                      : AnimalHomeScreen(
                          detail: detail(11, character: character),
                        ),
                ),
              ),
              child: const Text('사육장 열기'),
            ),
          ),
        ),
      ),
    ),
  );
  await t.tap(find.text('사육장 열기'));
  await t.pumpAndSettle();
}

Future<void> tap(WidgetTester t, String key) =>
    update_test.tapVisible(t, find.byKey(ValueKey(key)));

void main() {
  for (final home in AnimalHome.values) {
    test('request/response theme ${home.name} matches actual enum', () {
      expect(AnimalHomeRequest.builtIn(home).toJson(), {'home': home.name});
      expect(
        AnimalHomeResponse.fromJson({
          'home': home.name,
          'enclosureId': null,
        }).selection,
        AnimalHomeSelection.builtIn(home),
      );
    });
  }
  test('photo requests use supplied real ID only, without a theme field', () {
    expect(AnimalHomeRequest.photo(27).toJson(), {'enclosureId': 27});
    expect(
      AnimalHomeResponse.fromJson({'home': null, 'enclosureId': 27}).selection,
      AnimalHomeSelection.photo(27),
    );
    expect(() => AnimalHomeRequest.photo(0), throwsArgumentError);
    expect(() => AnimalHomeRequest.photo(-1), throwsArgumentError);
  });
  for (final bad in [
    null,
    [],
    {},
    {'home': null, 'enclosureId': null},
    {'home': 'forest', 'enclosureId': 2},
    {'home': 'unknown'},
    {'home': null, 'enclosureId': 0},
    {'enclosureId': -3},
    {'enclosureId': 2.5},
    {'home': 42},
  ]) {
    test(
      'reject malformed home response $bad',
      () =>
          expect(() => AnimalHomeResponse.fromJson(bad), throwsFormatException),
    );
  }
  test('PATCH uses selected animal ID and exact source contract', () async {
    final a = detail_test.Adapter({
      'success': true,
      'data': {'home': 'pond', 'enclosureId': null},
      'error': null,
    });
    final client = ApiClient(configuration: update_test.config(), adapter: a);
    addTearDown(client.close);
    final result = await ApiAnimalRepository(
      client,
      isAuthenticated: () => true,
    ).changeHome(11, AnimalHomeRequest.builtIn(AnimalHome.pond));
    expect(result, pond);
    expect(a.request!.method, 'PATCH');
    expect(a.request!.path, '/api/v1/animals/11/home');
    expect(a.request!.data, {'home': 'pond'});
    expect(a.request!.queryParameters, isEmpty);
  });
  test(
    'enclosure request may resolve to built-in home under server policy',
    () async {
      final a = detail_test.Adapter({
        'success': true,
        'data': {'home': 'forest', 'enclosureId': null},
        'error': null,
      });
      final client = ApiClient(configuration: update_test.config(), adapter: a);
      addTearDown(client.close);
      final value = await ApiAnimalRepository(
        client,
        isAuthenticated: () => true,
      ).changeHome(11, AnimalHomeRequest.photo(27));
      expect(value.home, AnimalHome.forest);
      expect(a.request!.data, {'enclosureId': 27});
    },
  );
  test('wrong returned theme or photo ID is not accepted', () async {
    for (final pair in [
      (
        AnimalHomeRequest.builtIn(AnimalHome.pond),
        {'home': 'desert', 'enclosureId': null},
      ),
      (AnimalHomeRequest.photo(27), {'home': null, 'enclosureId': 28}),
    ]) {
      final a = detail_test.Adapter({
        'success': true,
        'data': pair.$2,
        'error': null,
      });
      final client = ApiClient(configuration: update_test.config(), adapter: a);
      addTearDown(client.close);
      await expectLater(
        ApiAnimalRepository(
          client,
          isAuthenticated: () => true,
        ).changeHome(11, pair.$1),
        throwsA(isA<ApiException>()),
      );
    }
  });
  test(
    'unauthenticated and invalid animal requests never reach adapter',
    () async {
      final a = detail_test.Adapter(null);
      final client = ApiClient(configuration: update_test.config(), adapter: a);
      addTearDown(client.close);
      var auth = false;
      final repo = ApiAnimalRepository(client, isAuthenticated: () => auth);
      await expectLater(
        repo.changeHome(11, AnimalHomeRequest.builtIn(AnimalHome.pond)),
        throwsA(isA<AnimalAuthenticationRequired>()),
      );
      auth = true;
      await expectLater(
        repo.changeHome(0, AnimalHomeRequest.builtIn(AnimalHome.pond)),
        throwsArgumentError,
      );
      expect(a.calls, 0);
    },
  );
  test('204 and null data cannot masquerade as home PATCH success', () async {
    for (final status in [200, 204]) {
      final a = detail_test.Adapter({
        'success': true,
        'data': null,
        'error': null,
      }, status: status);
      final client = ApiClient(configuration: update_test.config(), adapter: a);
      addTearDown(client.close);
      await expectLater(
        ApiAnimalRepository(
          client,
          isAuthenticated: () => true,
        ).changeHome(11, AnimalHomeRequest.builtIn(AnimalHome.pond)),
        throwsA(isA<ApiException>()),
      );
    }
  });
  test('no saved character means unknown current home, not desert', () {
    final r = Repo();
    final c = setup(r, character: false);
    expect(c.current, isNull);
    expect(c.selected, isNull);
    expect(c.canSave, isFalse);
  });
  test('unchanged current setting does not create a PATCH', () async {
    final r = Repo();
    final c = setup(r);
    c.choose(AnimalHome.forest);
    await c.save();
    expect(r.changes, 0);
  });
  test('duplicate save and pending result do not modify state early', () async {
    final r = Repo()..pendingHome = Completer<AnimalHomeSelection>();
    final c = setup(r);
    c.choose(AnimalHome.pond);
    final pending = c.save();
    await c.save();
    expect(r.changes, 1);
    expect(c.list.homeOf(11), isNull);
    r.pendingHome!.complete(pond);
    await pending;
    expect(c.phase, AnimalHomePhase.saved);
    expect(c.list.homeOf(11), pond);
  });
  test(
    'confirmed home cancels old GETs, reloads detail and preserves selected animal',
    () async {
      final r = Repo();
      final c = setup(r);
      await c.list.load();
      c.list.select(11);
      final d = AnimalDetailController(r, c.list);
      addTearDown(d.dispose);
      await d.load(11);
      r.pendingDetails = r.pending = true;
      final old = d.load(11, refresh: true);
      final oldList = c.list.load(refresh: true);
      await Future<void>.delayed(Duration.zero);
      c.choose(AnimalHome.pond);
      await c.save();
      expect(
        r.detailTokens.firstWhere((x) => x?.isCancelled == true),
        isNotNull,
      );
      expect(c.list.homeOf(11), pond);
      expect(c.list.selectedId, 11);
      r.requestsById.first.complete(detail_test.model(11));
      r.requests.first.complete(list_test.rows());
      await Future.wait([old, oldList]);
      expect(c.list.homeOf(11), pond);
    },
  );
  for (final entry in {
    400: AnimalHomePhase.invalid,
    401: AnimalHomePhase.signedOut,
    403: AnimalHomePhase.forbidden,
    404: AnimalHomePhase.notFound,
  }.entries) {
    test('HTTP ${entry.key} keeps prior home and maps errors', () async {
      final r = Repo()
        ..homeError = ApiException(ApiFailureKind.http, statusCode: entry.key);
      final c = setup(r);
      c.choose(AnimalHome.pond);
      await c.save();
      expect(c.phase, entry.value);
      expect(c.list.homeOf(11), isNull);
      if (entry.key == 401) expect(c.list.sessionIdentity, isNull);
    });
  }
  for (final kind in [
    ApiFailureKind.timeout,
    ApiFailureKind.connection,
    ApiFailureKind.cancelled,
    ApiFailureKind.invalidResponse,
  ]) {
    test(
      '$kind does not retry PATCH; GET and explicit review required',
      () async {
        final r = Repo()..homeError = ApiException(kind);
        final c = setup(r);
        c.choose(AnimalHome.pond);
        await c.save();
        await c.save();
        expect(r.changes, 1);
        expect(c.phase, AnimalHomePhase.uncertain);
        await c.recheck();
        expect(c.phase, AnimalHomePhase.reviewed);
        expect(c.canSave, isFalse);
        c.acceptChecked();
        expect(c.current?.home, AnimalHome.forest);
        expect(c.selected?.home, AnimalHome.forest);
        expect(r.changes, 1);
      },
    );
  }
  test(
    'readback without character cannot prove home even after a successful GET',
    () async {
      final r = Repo()
        ..noCharacter = true
        ..homeError = const ApiException(ApiFailureKind.timeout);
      final c = setup(r);
      c.choose(AnimalHome.pond);
      await c.save();
      await c.recheck();
      expect(c.phase, AnimalHomePhase.unobservable);
      expect(c.canSave, isFalse);
      expect(r.changes, 1);
    },
  );
  test(
    'session switch and removal cancel pending PATCH without cache resurrection',
    () async {
      for (final remove in [false, true]) {
        final r = Repo()..pendingHome = Completer<AnimalHomeSelection>();
        final c = setup(r);
        c.choose(AnimalHome.pond);
        final pending = c.save();
        if (remove) {
          c.list.removed(11, session: c.list.sessionIdentity!);
        } else {
          c.list.setSession(Object());
        }
        r.pendingHome!.complete(pond);
        await pending;
        expect(r.homeToken!.isCancelled, isTrue);
        expect(c.list.homeOf(11), isNull);
        expect(
          c.phase,
          remove ? AnimalHomePhase.notFound : AnimalHomePhase.signedOut,
        );
      }
    },
  );
  test('unauthenticated direct save cannot reach repository', () async {
    final r = Repo();
    final c = setup(r, signedIn: false);
    c.selected = pond;
    await c.save();
    expect(r.changes, 0);
    expect(c.phase, AnimalHomePhase.signedOut);
  });
  testWidgets(
    'detail pill opens existing 09-2; local choice and cancel never PATCH',
    (t) async {
      final r = Repo();
      final c = setup(r);
      await host(t, r, c.list, fromDetail: true);
      await update_test.tapVisible(t, find.text('열대우림 · 평소'));
      expect(find.text('사육장 테마'), findsOneWidget);
      await tap(t, 'terrarium_theme_tap_3');
      expect(r.changes, 0);
      await t.binding.handlePopRoute();
      await t.pumpAndSettle();
      expect(find.byType(AnimalHomeScreen), findsNothing);
      expect(r.changes, 0);
    },
  );
  testWidgets('save returns to updated real detail and shared state', (
    t,
  ) async {
    final r = Repo();
    final c = setup(r);
    await c.list.load();
    c.list.select(11);
    await host(t, r, c.list, fromDetail: true);
    await update_test.tapVisible(t, find.text('열대우림 · 평소'));
    await tap(t, 'terrarium_theme_tap_3');
    await tap(t, 'home_save');
    expect(r.homeIds, [11]);
    expect(r.homeSent!.toJson(), {'home': 'pond'});
    expect(c.list.homeOf(11), pond);
    expect(find.text('물가 · 평소'), findsOneWidget);
    expect(c.list.selectedId, 11);
  });
  testWidgets(
    'unknown initial setting and photo dependency never use sample IDs',
    (t) async {
      final r = Repo()..noCharacter = true;
      final c = setup(r, character: false);
      await host(t, r, c.list, character: false);
      expect(find.textContaining('확인할 수 없음'), findsOneWidget);
      expect(find.text('사용 중'), findsNothing);
      await tap(t, 'terrarium_theme_tap_5');
      expect(r.changes, 0);
      expect(
        find.textContaining('사진 사육장 목록 조회가 아직 연결되지 않았습니다.'),
        findsOneWidget,
      );
    },
  );
  testWidgets('timeout locks save until explicit observable readback review', (
    t,
  ) async {
    final r = Repo()..homeError = const ApiException(ApiFailureKind.timeout);
    final c = setup(r);
    await host(t, r, c.list);
    await tap(t, 'terrarium_theme_tap_3');
    await tap(t, 'home_save');
    expect(r.changes, 1);
    await tap(t, 'home_recheck');
    expect(find.byKey(const ValueKey('home_checked')), findsOneWidget);
    await tap(t, 'home_accept_checked');
    expect(r.changes, 1);
  });
  test(
    'enclosure request canonicalized to built-in is a valid server result',
    () async {
      final r = Repo()..pendingHome = Completer<AnimalHomeSelection>();
      final c = setup(r);
      c.selected = AnimalHomeSelection.photo(27);
      final pending = c.save();
      r.pendingHome!.complete(pond);
      await pending;
      expect(c.phase, AnimalHomePhase.saved);
      expect(c.list.homeOf(11), pond);
    },
  );
  test(
    'disposed request and revoked capability cannot publish a late result',
    () async {
      final r = Repo()..pendingHome = Completer<AnimalHomeSelection>();
      final list = AnimalListController(r)..setSession(Object());
      addTearDown(list.dispose);
      final c = AnimalHomeController(r, list, detail(11));
      c.choose(AnimalHome.pond);
      final pending = c.save();
      c.dispose();
      r.pendingHome!.complete(pond);
      await pending;
      expect(r.homeToken!.isCancelled, isTrue);
      expect(list.homeOf(11), isNull);
      final r2 = Repo()..pendingHome = Completer<AnimalHomeSelection>();
      final c2 = setup(r2);
      c2.choose(AnimalHome.pond);
      final p2 = c2.save();
      r2.canCreate = false;
      r2.pendingHome!.complete(pond);
      await p2;
      expect(c2.phase, AnimalHomePhase.signedOut);
      expect(c2.list.homeOf(11), isNull);
    },
  );
  test(
    'home cache clears on removal/session switch and never recreates character',
    () async {
      final r = Repo();
      final c = setup(r, character: false);
      c.choose(AnimalHome.pond);
      await c.save();
      expect(c.list.homeOf(11), pond);
      expect(c.detail.character, isNull);
      c.list.removed(11, session: c.list.sessionIdentity!);
      expect(c.list.homeOf(11), isNull);
      c.list.setSession(Object());
      expect(c.list.homeOf(11), isNull);
    },
  );
  test(
    'newer read and wrong animal invalidate uncertain result rechecks',
    () async {
      final r = Repo()..homeError = const ApiException(ApiFailureKind.timeout);
      final c = setup(r);
      c.choose(AnimalHome.pond);
      await c.save();
      r.pendingDetails = true;
      final checking = c.recheck();
      await Future<void>.delayed(Duration.zero);
      await c.list.load(refresh: true);
      r.requestsById.last.complete(detail_test.model(11));
      await checking;
      expect(c.phase, AnimalHomePhase.uncertain);
      final again = c.recheck();
      await Future<void>.delayed(Duration.zero);
      r.requestsById.last.complete(detail_test.model(29));
      await again;
      expect(c.phase, AnimalHomePhase.uncertain);
      expect(c.list.homeOf(11), isNull);
    },
  );
  test('recheck session change cancels and ignores a late response', () async {
    final r = Repo()..homeError = const ApiException(ApiFailureKind.timeout);
    final c = setup(r);
    c.choose(AnimalHome.pond);
    await c.save();
    r.pendingDetails = true;
    final checking = c.recheck();
    await Future<void>.delayed(Duration.zero);
    c.list.setSession(Object());
    r.requestsById.last.complete(detail_test.model(11));
    await checking;
    expect(c.phase, AnimalHomePhase.signedOut);
    expect(c.list.homeOf(11), isNull);
    expect(r.detailTokens.last!.isCancelled, isTrue);
  });
  testWidgets(
    'unknown character stays absent after confirmed setting and detail reload',
    (t) async {
      final r = Repo()..noCharacter = true;
      final c = setup(r, character: false);
      await host(t, r, c.list, fromDetail: true);
      await update_test.tapVisible(t, find.text('사육장 정보 없음'));
      await tap(t, 'terrarium_theme_tap_3');
      await tap(t, 'home_save');
      expect(find.text('물가 · 평소'), findsOneWidget);
      expect(c.list.homeOf(11), pond);
    },
  );
  testWidgets('pending home save blocks back and duplicate user submission', (
    t,
  ) async {
    final r = Repo()..pendingHome = Completer<AnimalHomeSelection>();
    final c = setup(r);
    await host(t, r, c.list);
    await tap(t, 'terrarium_theme_tap_3');
    await t.ensureVisible(find.byKey(const ValueKey('home_save')));
    await t.pumpAndSettle();
    await t.tap(find.byKey(const ValueKey('home_save')));
    await t.pump();
    await t.binding.handlePopRoute();
    await t.pump();
    expect(r.changes, 1);
    expect(find.byType(AnimalHomeScreen), findsOneWidget);
    r.pendingHome!.complete(pond);
    await t.pumpAndSettle();
    expect(find.text('사육장 열기'), findsOneWidget);
  });
  testWidgets('unauthenticated home route never exposes editable options', (
    t,
  ) async {
    final r = Repo();
    final c = setup(r, signedIn: false);
    await host(t, r, c.list);
    expect(find.byKey(const ValueKey('home_save')), findsNothing);
    expect(r.changes, 0);
  });
  for (final size in [
    const Size(390, 844),
    const Size(360, 800),
    const Size(320, 640),
  ]) {
    for (final scale in [1.0, 1.5, 2.0]) {
      testWidgets('home service layout $size text $scale', (t) async {
        final r = Repo();
        final c = setup(r);
        await host(t, r, c.list, size: size, scale: scale);
        await t.ensureVisible(find.byKey(const ValueKey('home_save')));
        await t.pumpAndSettle();
        expect(t.takeException(), isNull);
        expect(r.changes, 0);
      });
    }
  }
}
