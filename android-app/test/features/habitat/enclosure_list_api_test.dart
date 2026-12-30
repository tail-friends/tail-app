import 'dart:async';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tail_friends/core/design_system/design_system.dart';
import 'package:tail_friends/core/network/api_client.dart';
import 'package:tail_friends/core/network/api_exception.dart';
import 'package:tail_friends/core/network/app_api_scope.dart';
import 'package:tail_friends/features/habitat/data/enclosure_list_dto.dart';
import 'package:tail_friends/features/habitat/data/enclosure_repository.dart';
import 'package:tail_friends/features/habitat/domain/enclosure_summary.dart';
import 'package:tail_friends/features/habitat/presentation/enclosure_list_controller.dart';
import 'package:tail_friends/features/habitat/presentation/enclosure_list_screen.dart';
import 'package:tail_friends/features/pets/domain/animal_detail.dart';
import 'package:tail_friends/features/pets/domain/animal_home_selection.dart';
import 'package:tail_friends/features/pets/presentation/animal_home_controller.dart';
import 'package:tail_friends/features/pets/presentation/animal_home_screen.dart';
import 'package:tail_friends/features/pets/presentation/animal_list_controller.dart';
import '../pets/animal_list_api_test.dart' as list_test;
import '../pets/animal_home_api_test.dart' as home_test;
import '../pets/animal_update_api_test.dart' as update_test;

// Synthetic contract fixtures, never application data or credentials.
Map<String, dynamic> builtIn([int id = 101, String theme = 'desert']) => {
  'id': id,
  'background': {'type': 'BUILT_IN', 'theme': theme},
  'decorationCount': 2,
};
Map<String, dynamic> photo([int id = 207, int? photoId = 951]) => {
  'id': id,
  'background': {
    'type': 'PHOTO',
    'photoId': photoId,
    'floorColor': '#E4DDD3',
    'wallColor': '#ABCDEF',
  },
  'decorationCount': 0,
};
List<EnclosureSummary> rows() => EnclosureListResponse.fromJson({
  'enclosures': [builtIn(), photo(), photo(208, null)],
}).enclosures;

class Repo implements EnclosureRepository {
  @override
  bool canRead = true;
  int calls = 0;
  bool pending = false;
  Object? error;
  List<EnclosureSummary> values = rows();
  final requests = <Completer<List<EnclosureSummary>>>[];
  final tokens = <CancelToken?>[];
  @override
  Future<List<EnclosureSummary>> load({CancelToken? cancelToken}) async {
    calls++;
    tokens.add(cancelToken);
    if (error != null) throw error!;
    if (!pending) return values;
    final c = Completer<List<EnclosureSummary>>();
    requests.add(c);
    return c.future;
  }
}

EnclosureListController setup(Repo r, {bool signedIn = true}) {
  final a = AnimalListController(home_test.Repo());
  if (signedIn) a.setSession(Object());
  final c = EnclosureListController(r, a);
  addTearDown(() {
    c.dispose();
    a.dispose();
  });
  return c;
}

Future<void> host(
  WidgetTester t,
  EnclosureListController c, {
  bool home = false,
  Size size = const Size(390, 844),
  double scale = 1,
}) async {
  await t.binding.setSurfaceSize(size);
  addTearDown(() => t.binding.setSurfaceSize(null));
  await t.pumpWidget(
    AppApiScope(
      speciesRepository: list_test.SpeciesRepo(),
      animalRepository: c.animals.repository,
      animalListController: c.animals,
      enclosureListController: c,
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
              onPressed: () => Navigator.push<void>(
                context,
                MaterialPageRoute(
                  builder: (_) => home
                      ? AnimalHomeScreen(detail: home_test.detail(11))
                      : const EnclosureListScreen(),
                ),
              ),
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
  test(
    'source polymorphic backgrounds, actual IDs, deleted photo, no URL invented',
    () {
      final values = rows();
      expect(values.map((e) => e.id), [101, 207, 208]);
      expect(values.first.theme, AnimalHome.desert);
      expect(values[1].selection, AnimalHomeSelection.photo(207));
      expect(values[1].photoId, 951); // Not the ID sent in home PATCH.
      expect(values[2].photoId, isNull);
      expect(values[1].decorationCount, 0);
      expect(values[1].floorColor, '#E4DDD3');
    },
  );
  for (final theme in AnimalHome.values) {
    test('built-in ${theme.name}', () {
      final e = EnclosureListResponse.fromJson({
        'enclosures': [builtIn(101, theme.name)],
      }).enclosures.single;
      expect(e.selection, AnimalHomeSelection.builtIn(theme));
    });
  }
  test(
    'nullable photo colors retained without fabricated defaults in model',
    () {
      final item = photo();
      (item['background'] as Map).remove('floorColor');
      (item['background'] as Map)['wallColor'] = null;
      final e = EnclosureListResponse.fromJson({
        'enclosures': [item],
      }).enclosures.single;
      expect(e.floorColor, isNull);
      expect(e.wallColor, isNull);
    },
  );
  for (final bad in [
    null,
    [],
    {},
    {'enclosures': null},
    {
      'enclosures': [builtIn(), builtIn()],
    },
    {
      'enclosures': [builtIn(0)],
    },
    {
      'enclosures': [builtIn(1, 'unknown')],
    },
    {
      'enclosures': [
        {...photo(), 'decorationCount': -1},
      ],
    },
    {
      'enclosures': [
        {
          ...photo(),
          'background': {'type': 'PHOTO', 'photoId': -1},
        },
      ],
    },
    {
      'enclosures': [
        {
          ...photo(),
          'background': {'type': 'PHOTO', 'wallColor': 'oops'},
        },
      ],
    },
    {
      'enclosures': [
        {
          ...photo(),
          'background': {'type': 'FUTURE'},
        },
      ],
    },
  ]) {
    test('reject malformed contract $bad', () {
      expect(() => EnclosureListResponse.fromJson(bad), throwsFormatException);
    });
  }
  test(
    'repository exact GET, no body/query and original server order',
    () async {
      final a = list_test.Adapter({
        'success': true,
        'data': {
          'enclosures': [photo(), builtIn()],
        },
        'error': null,
      });
      final client = ApiClient(configuration: update_test.config(), adapter: a);
      addTearDown(client.close);
      final values = await ApiEnclosureRepository(
        client,
        isAuthenticated: () => true,
      ).load();
      expect(values.map((e) => e.id), [207, 101]);
      expect(a.sent!.path, '/api/v1/enclosures');
      expect(a.sent!.method, 'GET');
      expect(a.sent!.data, isNull);
      expect(a.sent!.queryParameters, isEmpty);
    },
  );
  test('repository prevents all unauthenticated transport', () async {
    final a = list_test.Adapter(null);
    final client = ApiClient(configuration: update_test.config(), adapter: a);
    addTearDown(client.close);
    await expectLater(
      ApiEnclosureRepository(client, isAuthenticated: () => false).load(),
      throwsA(isA<EnclosureAuthenticationRequired>()),
    );
    expect(a.calls, 0);
  });
  for (final data in [
    null,
    {},
    {'enclosures': null},
  ]) {
    test('repository rejects missing or malformed response $data', () async {
      final a = list_test.Adapter({
        'success': true,
        'data': data,
        'error': null,
      });
      final client = ApiClient(configuration: update_test.config(), adapter: a);
      addTearDown(client.close);
      await expectLater(
        ApiEnclosureRepository(client, isAuthenticated: () => true).load(),
        throwsA(isA<ApiException>()),
      );
    });
  }
  for (final status in [204, 401, 403, 500]) {
    test('repository rejects HTTP $status', () async {
      final a = list_test.Adapter({
        'success': false,
        'data': null,
        'error': {'code': 'UNAUTHORIZED', 'message': 'test'},
      }, status: status);
      final client = ApiClient(configuration: update_test.config(), adapter: a);
      addTearDown(client.close);
      await expectLater(
        ApiEnclosureRepository(client, isAuthenticated: () => true).load(),
        throwsA(isA<ApiException>()),
      );
    });
  }
  test('empty list is ready and cannot select invented IDs', () async {
    final c = setup(Repo()..values = []);
    await c.load();
    expect(c.phase, EnclosureListPhase.ready);
    expect(c.items, isEmpty);
    expect(c.select(99), isFalse);
  });
  test('signed-out controller sends no request', () async {
    final r = Repo();
    final c = setup(r, signedIn: false);
    await c.load();
    expect(r.calls, 0);
    expect(c.items, isEmpty);
  });
  test('deduplicate including synchronous listener reentry', () async {
    final r = Repo()..pending = true;
    final c = setup(r);
    c.addListener(() {
      if (c.phase == EnclosureListPhase.loading) unawaited(c.load());
    });
    final first = c.load();
    final second = c.load();
    expect(identical(first, second), isTrue);
    await Future<void>.delayed(Duration.zero);
    expect(r.calls, 1);
    r.requests.single.complete(rows());
    await first;
    expect(c.select(207), isTrue);
    expect(c.selectedId, 207);
  });
  test('refresh invalidates cancelled late read', () async {
    final r = Repo()..pending = true;
    final c = setup(r);
    final old = c.load();
    await Future<void>.delayed(Duration.zero);
    final fresh = c.load(refresh: true);
    await Future<void>.delayed(Duration.zero);
    expect(r.tokens.first!.isCancelled, isTrue);
    r.requests.last.complete([]);
    await fresh;
    r.requests.first.complete(rows());
    await old;
    expect(c.items, isEmpty);
  });
  test(
    'session replacement cancels, clears selection and ignores old account',
    () async {
      final r = Repo();
      final c = setup(r);
      await c.load();
      c.select(207);
      r.pending = true;
      final old = c.load();
      await Future<void>.delayed(Duration.zero);
      c.animals.setSession(Object());
      expect(c.items, isEmpty);
      expect(c.selectedId, isNull);
      expect(r.tokens.last!.isCancelled, isTrue);
      r.requests.last.complete(rows());
      await old;
      expect(c.phase, EnclosureListPhase.idle);
      expect(c.items, isEmpty);
    },
  );
  test('release last screen cancels and ignores in-flight results', () async {
    final r = Repo()..pending = true;
    final c = setup(r);
    c.retain();
    final p = c.load();
    await Future<void>.delayed(Duration.zero);
    c.release();
    expect(r.tokens.last!.isCancelled, isTrue);
    r.requests.last.complete(rows());
    await p;
    expect(c.items, isEmpty);
    expect(c.phase, EnclosureListPhase.idle);
  });
  for (final status in [401, 403, 500]) {
    test('controller $status failure and explicit retry', () async {
      final r = Repo()
        ..error = ApiException(ApiFailureKind.server, statusCode: status);
      final c = setup(r);
      await c.load();
      expect(
        c.phase,
        status == 401
            ? EnclosureListPhase.signedOut
            : status == 403
            ? EnclosureListPhase.forbidden
            : EnclosureListPhase.error,
      );
      expect(c.items, isEmpty);
      r.error = null;
      if (status == 401) c.animals.setSession(Object());
      await c.load();
      expect(c.items.length, 3);
    });
  }
  test('capability revoked in flight clears data', () async {
    final r = Repo()..pending = true;
    final c = setup(r);
    final p = c.load();
    await Future<void>.delayed(Duration.zero);
    r.canRead = false;
    r.requests.last.complete(rows());
    await p;
    expect(c.phase, EnclosureListPhase.signedOut);
    expect(c.items, isEmpty);
  });
  test('dispose before scheduled read sends no request', () async {
    final r = Repo();
    final a = AnimalListController(home_test.Repo())..setSession(Object());
    final c = EnclosureListController(r, a);
    final p = c.load();
    c.dispose();
    await p;
    expect(r.calls, 0);
    a.dispose();
  });
  test('late response after disposal cannot publish or notify', () async {
    final r = Repo()..pending = true;
    final a = AnimalListController(home_test.Repo())..setSession(Object());
    final c = EnclosureListController(r, a);
    final p = c.load();
    await Future<void>.delayed(Duration.zero);
    c.dispose();
    r.requests.single.complete(rows());
    await p;
    expect(r.tokens.single!.isCancelled, isTrue);
    a.dispose();
  });
  test('foreign catalogue and retired session cannot select home', () async {
    final c = setup(Repo());
    final other = setup(Repo());
    await c.load();
    await other.load();
    final home = AnimalHomeController(
      c.animals.repository,
      c.animals,
      home_test.detail(11),
    );
    addTearDown(home.dispose);
    home.chooseEnclosure(other.items[1], other);
    expect(home.selected?.enclosureId, isNull);
    final old = c.items[1];
    c.animals.setSession(Object());
    home.chooseEnclosure(old, c);
    expect(home.selected, isNull);
    expect((c.animals.repository as home_test.Repo).changes, 0);
  });
  test(
    'home accepts current server photo identity, not stale or foreign catalogue',
    () async {
      final c = setup(Repo());
      await c.load();
      final home = AnimalHomeController(
        c.animals.repository,
        c.animals,
        home_test.detail(11),
      );
      addTearDown(home.dispose);
      home.chooseEnclosure(rows()[1], c);
      expect(home.selected?.enclosureId, isNull);
      home.chooseEnclosure(c.items[1], c);
      expect(home.selected, AnimalHomeSelection.photo(207));
      await home.save();
      final repo = c.animals.repository as home_test.Repo;
      expect(repo.homeSent!.toJson(), {'enclosureId': 207});
      expect(c.animals.homeOf(11), AnimalHomeSelection.photo(207));
    },
  );
  testWidgets('list rendering, selection, empty state, retry and back', (
    t,
  ) async {
    final r = Repo();
    final c = setup(r);
    await host(t, c);
    expect(find.text('사막'), findsOneWidget);
    expect(find.text('사진 사육장 #207'), findsOneWidget);
    expect(find.text('원본 사진 없음'), findsOneWidget);
    await t.tap(find.byKey(const ValueKey('enclosure_207')));
    await t.pumpAndSettle();
    expect(c.selectedId, 207);
    r.error = const ApiException(ApiFailureKind.connection);
    await c.load(refresh: true);
    await t.pumpAndSettle();
    expect(find.byKey(const ValueKey('enclosure_retry')), findsOneWidget);
    r.error = null;
    r.values = [];
    await t.tap(find.byKey(const ValueKey('enclosure_retry')));
    await t.pumpAndSettle();
    expect(find.byKey(const ValueKey('enclosure_empty')), findsOneWidget);
    await t.binding.handlePopRoute();
    await t.pumpAndSettle();
    expect(find.text('열기'), findsOneWidget);
  });
  testWidgets(
    'existing 09-2 photo card returns server ID then uses existing PATCH',
    (t) async {
      final c = setup(Repo());
      await host(t, c, home: true);
      await update_test.tapVisible(
        t,
        find.byKey(const ValueKey('terrarium_theme_tap_5')),
      );
      expect(find.text('사진 사육장 선택'), findsOneWidget);
      expect(find.text('사막'), findsNothing);
      await t.tap(find.byKey(const ValueKey('enclosure_207')));
      await t.pumpAndSettle();
      final repo = c.animals.repository as home_test.Repo;
      expect(repo.changes, 0); // Selection alone does not save.
      await update_test.tapVisible(t, find.byKey(const ValueKey('home_save')));
      expect(repo.homeSent!.toJson(), {'enclosureId': 207});
      expect(c.animals.homeOf(11), AnimalHomeSelection.photo(207));
    },
  );
  testWidgets('photo picker cancel preserves home and does not PATCH', (
    t,
  ) async {
    final c = setup(Repo());
    await host(t, c, home: true);
    await update_test.tapVisible(
      t,
      find.byKey(const ValueKey('terrarium_theme_tap_5')),
    );
    await t.binding.handlePopRoute();
    await t.pumpAndSettle();
    expect((c.animals.repository as home_test.Repo).changes, 0);
    expect(find.byKey(const ValueKey('home_save')), findsOneWidget);
  });
  testWidgets('unauthenticated screen is gated', (t) async {
    final r = Repo();
    final c = setup(r, signedIn: false);
    await host(t, c);
    expect(
      find.byKey(const ValueKey('enclosure_auth_required')),
      findsOneWidget,
    );
    expect(r.calls, 0);
  });
  for (final size in [
    const Size(390, 844),
    const Size(360, 800),
    const Size(320, 640),
  ]) {
    for (final scale in [1.0, 1.5, 2.0]) {
      testWidgets('catalogue layout $size scale $scale', (t) async {
        final c = setup(Repo());
        await host(t, c, size: size, scale: scale);
        await t.scrollUntilVisible(find.text('목록 새로고침'), 150);
        await t.pumpAndSettle();
        expect(t.takeException(), isNull);
      });
    }
  }
}
