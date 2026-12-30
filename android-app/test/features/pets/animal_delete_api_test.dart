import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tail_friends/core/design_system/design_system.dart';
import 'package:tail_friends/core/network/api_client.dart';
import 'package:tail_friends/core/network/api_exception.dart';
import 'package:tail_friends/core/network/app_api_scope.dart';
import 'package:tail_friends/features/pets/data/animal_repository.dart';
import 'package:tail_friends/features/pets/presentation/animal_delete_controller.dart';
import 'package:tail_friends/features/pets/presentation/animal_delete_screen.dart';
import 'package:tail_friends/features/pets/presentation/animal_detail_controller.dart';
import 'package:tail_friends/features/pets/presentation/animal_detail_screen.dart';
import 'package:tail_friends/features/pets/presentation/animal_list_controller.dart';
import 'package:tail_friends/features/pets/presentation/animal_list_screen.dart';
import 'package:tail_friends/features/pets/presentation/pet_list_empty_screen.dart';
import 'package:tail_friends/features/pets/presentation/animal_update_controller.dart';
import 'package:tail_friends/features/pets/data/animal_update_request.dart';
import 'package:tail_friends/features/home/presentation/home_screen.dart';
import 'animal_detail_api_test.dart' as detail_test;
import 'animal_list_api_test.dart' as list_test;
import 'animal_update_api_test.dart' as update_test;

class Adapter implements HttpClientAdapter {
  Adapter(this.status, {this.body = ''});
  final int status;
  final String body;
  int calls = 0;
  RequestOptions? request;
  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? stream,
    Future<void>? cancelFuture,
  ) async {
    calls++;
    request = options;
    return ResponseBody.fromString(
      body,
      status,
      headers: {
        Headers.contentTypeHeader: ['application/json'],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}

class Repo extends update_test.UpdateRepo {
  int deletes = 0;
  final deleteIds = <int>[];
  Object? deleteError;
  Completer<void>? pendingDelete;
  CancelToken? deleteToken;
  @override
  Future<void> delete(int id, {CancelToken? cancelToken}) async {
    deletes++;
    deleteIds.add(id);
    deleteToken = cancelToken;
    if (deleteError != null) throw deleteError!;
    if (pendingDelete != null) await pendingDelete!.future;
    values = values.where((a) => a.id != id).toList();
  }
}

AnimalDeleteController setup(Repo repo, {bool signedIn = true, int id = 11}) {
  final list = AnimalListController(repo);
  if (signedIn) list.setSession(Object());
  final controller = AnimalDeleteController(repo, list, detail_test.model(id));
  addTearDown(() {
    controller.dispose();
    list.dispose();
  });
  return controller;
}

Future<void> host(
  WidgetTester t,
  Repo repo,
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
                      : AnimalDeleteScreen(detail: detail_test.model(11)),
                ),
              ),
              child: const Text('삭제 화면 열기'),
            ),
          ),
        ),
      ),
    ),
  );
  await t.tap(find.text('삭제 화면 열기'));
  await t.pumpAndSettle();
}

Future<void> tap(WidgetTester t, String key) =>
    update_test.tapVisible(t, find.byKey(ValueKey(key)));

void main() {
  test(
    'DELETE sends exact ID, no body/query and handles truly empty 204',
    () async {
      final adapter = Adapter(204);
      final client = ApiClient(
        configuration: update_test.config(),
        adapter: adapter,
      );
      addTearDown(client.close);
      await ApiAnimalRepository(client, isAuthenticated: () => true).delete(29);
      expect(adapter.calls, 1);
      expect(adapter.request!.method, 'DELETE');
      expect(adapter.request!.path, '/api/v1/animals/29');
      expect(adapter.request!.data, isNull);
      expect(adapter.request!.queryParameters, isEmpty);
    },
  );
  test('expected 204 bypasses decodeData on an empty response', () async {
    final client = ApiClient(
      configuration: update_test.config(),
      adapter: Adapter(204),
    );
    addTearDown(client.close);
    var decoded = false;
    final response = await client.request<void>(
      '/api/v1/animals/11',
      method: 'DELETE',
      expectedStatusCode: 204,
      decodeData: (_) {
        decoded = true;
        throw const FormatException();
      },
    );
    expect(response.success, isTrue);
    expect(decoded, isFalse);
  });
  for (final status in [200, 201, 202]) {
    test(
      'unexpected success HTTP $status is not a confirmed deletion',
      () async {
        final adapter = Adapter(
          status,
          body: '{"success":true,"data":null,"error":null}',
        );
        final client = ApiClient(
          configuration: update_test.config(),
          adapter: adapter,
        );
        addTearDown(client.close);
        await expectLater(
          ApiAnimalRepository(client, isAuthenticated: () => true).delete(11),
          throwsA(
            isA<ApiException>().having(
              (e) => e.kind,
              'kind',
              ApiFailureKind.invalidResponse,
            ),
          ),
        );
        expect(adapter.calls, 1);
      },
    );
  }
  for (final status in [400, 401, 403, 404, 500]) {
    test(
      'repository propagates HTTP $status without automatic retry',
      () async {
        final adapter = Adapter(
          status,
          body: jsonEncode({
            'success': false,
            'data': null,
            'error': {'code': 'ANIMAL_NOT_FOUND', 'message': '합성 계약 오류'},
          }),
        );
        final client = ApiClient(
          configuration: update_test.config(),
          adapter: adapter,
        );
        addTearDown(client.close);
        await expectLater(
          ApiAnimalRepository(client, isAuthenticated: () => true).delete(11),
          throwsA(
            isA<ApiException>().having((e) => e.statusCode, 'status', status),
          ),
        );
        expect(adapter.calls, 1);
      },
    );
  }
  test('unauthenticated and invalid IDs never reach HTTP adapter', () async {
    final adapter = Adapter(204);
    final client = ApiClient(
      configuration: update_test.config(),
      adapter: adapter,
    );
    addTearDown(client.close);
    var allowed = false;
    final repository = ApiAnimalRepository(
      client,
      isAuthenticated: () => allowed,
    );
    await expectLater(
      repository.delete(11),
      throwsA(isA<AnimalAuthenticationRequired>()),
    );
    allowed = true;
    for (final id in [0, -1]) {
      await expectLater(repository.delete(id), throwsArgumentError);
    }
    expect(adapter.calls, 0);
  });
  test(
    'creating a deletion intent does not delete until explicit confirmation',
    () {
      final r = Repo();
      final c = setup(r);
      expect(c.phase, AnimalDeletePhase.confirming);
      expect(r.deletes, 0);
    },
  );
  test(
    'pending DELETE deduplicates confirmation and changes no data early',
    () async {
      final r = Repo()..pendingDelete = Completer<void>();
      final c = setup(r);
      await c.list.load();
      final before = c.list.animals;
      final saving = c.confirm();
      await c.confirm();
      expect(r.deletes, 1);
      expect(c.list.animals, before);
      expect(c.list.isRemoved(11), isFalse);
      r.pendingDelete!.complete();
      await saving;
      expect(c.phase, AnimalDeletePhase.deleted);
      expect(c.list.isRemoved(11), isTrue);
      expect(r.deleteIds, [11]);
    },
  );
  test(
    'selected deletion chooses real remaining ID and invalidates detail/cache',
    () async {
      final r = Repo();
      final c = setup(r);
      await c.list.load();
      c.list.select(11);
      final other = c.list.animals.firstWhere((a) => a.id != 11);
      c.list.updated(detail_test.model(11), session: c.list.sessionIdentity!);
      final d = AnimalDetailController(r, c.list);
      addTearDown(d.dispose);
      await d.load(11);
      await c.confirm();
      await Future<void>.delayed(Duration.zero);
      expect(c.list.selectedId, other.id);
      expect(c.list.animals, [other]);
      expect(c.list.lastUpdatedDetail, isNull);
      expect(d.data, isNull);
      expect(d.phase, AnimalDetailPhase.notFound);
      final calls = r.details;
      await d.load(11);
      expect(r.details, calls);
    },
  );
  test(
    'deleting an unselected animal preserves selected animal and its data',
    () async {
      final r = Repo();
      final c = setup(r);
      await c.list.load();
      final other = c.list.animals.firstWhere((a) => a.id != 11);
      c.list.select(other.id);
      await c.confirm();
      await Future<void>.delayed(Duration.zero);
      expect(c.list.selectedId, other.id);
      expect(c.list.selected, same(other));
    },
  );
  test('last animal deletion produces empty list and no selected ID', () async {
    final r = Repo()
      ..values = list_test.rows().where((a) => a.id == 11).toList();
    final c = setup(r);
    await c.list.load();
    await c.confirm();
    await Future<void>.delayed(Duration.zero);
    expect(c.list.animals, isEmpty);
    expect(c.list.selectedId, isNull);
  });
  test(
    'late GET and subsequent stale snapshots cannot resurrect deleted ID',
    () async {
      final r = Repo();
      final c = setup(r);
      await c.list.load();
      r.pending = r.pendingDetails = true;
      final d = AnimalDetailController(r, c.list);
      addTearDown(d.dispose);
      final oldDetail = d.load(11), oldList = c.list.load(refresh: true);
      await Future<void>.delayed(Duration.zero);
      await c.confirm();
      expect(
        r.tokens.first!.isCancelled,
        isFalse,
      ); // initial completed list request
      expect(r.tokens[1]!.isCancelled, isTrue);
      r.requestsById.first.complete(detail_test.model(11));
      r.requests.first.complete(list_test.rows());
      await Future.wait([oldDetail, oldList]);
      // Even a post-delete replica response must not reintroduce this session ID.
      r.requests.last.complete(list_test.rows());
      await Future<void>.delayed(Duration.zero);
      expect(c.list.animals.any((a) => a.id == 11), isFalse);
      expect(d.data, isNull);
      expect(d.phase, AnimalDetailPhase.notFound);
    },
  );
  test('late PATCH cannot republish a removed animal', () async {
    final r = Repo()..pendingWrite = Completer();
    final c = setup(r);
    await c.list.load();
    final edit = AnimalUpdateController(r, c.list, detail_test.model(11));
    addTearDown(edit.dispose);
    final pending = edit.save(AnimalUpdateRequest(name: '변경'));
    await c.confirm();
    r.pendingWrite!.complete(update_test.value());
    await pending;
    expect(edit.phase, AnimalUpdatePhase.notFound);
    expect(edit.result, isNull);
    expect(c.list.lastUpdatedDetail, isNull);
  });
  for (final entry in {
    400: AnimalDeletePhase.failed,
    401: AnimalDeletePhase.signedOut,
    403: AnimalDeletePhase.forbidden,
    404: AnimalDeletePhase.unavailable,
  }.entries) {
    test(
      'HTTP ${entry.key} is not deletion success and preserves other data',
      () async {
        final r = Repo()
          ..deleteError = ApiException(
            ApiFailureKind.http,
            statusCode: entry.key,
          );
        final c = setup(r);
        await c.list.load();
        final before = c.list.animals;
        await c.confirm();
        expect(c.phase, entry.value);
        expect(c.list.isRemoved(11), isFalse);
        if (entry.key == 401) {
          expect(c.list.sessionIdentity, isNull);
        } else {
          expect(c.list.animals, before);
        }
      },
    );
  }
  for (final kind in [
    ApiFailureKind.timeout,
    ApiFailureKind.connection,
    ApiFailureKind.cancelled,
    ApiFailureKind.invalidResponse,
    ApiFailureKind.unknown,
  ]) {
    test('$kind is uncertain and cannot automatically resend DELETE', () async {
      final r = Repo()..deleteError = ApiException(kind);
      final c = setup(r);
      await c.list.load();
      await c.confirm();
      await c.confirm();
      expect(c.phase, AnimalDeletePhase.uncertain);
      expect(r.deletes, 1);
      expect(c.list.isRemoved(11), isFalse);
      await c.recheck();
      expect(c.phase, AnimalDeletePhase.present);
      await c.confirm();
      expect(r.deletes, 1);
      c.reviewAgain();
      expect(c.canConfirm, isTrue);
    });
  }
  test(
    '5xx is an unknown result and a failed readback never proves deletion',
    () async {
      final r = Repo()
        ..deleteError = const ApiException(
          ApiFailureKind.http,
          statusCode: 500,
        );
      final c = setup(r);
      await c.list.load();
      await c.confirm();
      r.error = const ApiException(ApiFailureKind.http, statusCode: 404);
      await c.recheck();
      expect(c.phase, AnimalDeletePhase.uncertain);
      expect(c.list.isRemoved(11), isFalse);
      expect(r.deletes, 1);
    },
  );
  test(
    'full-list absence means inaccessible, distinct from DELETE success',
    () async {
      final r = Repo()
        ..deleteError = const ApiException(ApiFailureKind.timeout);
      final c = setup(r);
      await c.list.load();
      await c.confirm();
      r.values = r.values.where((a) => a.id != 11).toList();
      await c.recheck();
      expect(c.phase, AnimalDeletePhase.absent);
      expect(c.list.isRemoved(11), isTrue);
      expect(c.list.animals.any((a) => a.id == 11), isFalse);
      expect(r.deletes, 1);
    },
  );
  test(
    'intervening mutation invalidates readback instead of overwriting it',
    () async {
      final r = Repo()
        ..deleteError = const ApiException(ApiFailureKind.timeout);
      final c = setup(r);
      await c.list.load();
      await c.confirm();
      r.pending = true;
      final pending = c.recheck();
      c.list.updated(update_test.value(), session: c.list.sessionIdentity!);
      r.requests.last.complete([]);
      await pending;
      expect(c.phase, AnimalDeletePhase.uncertain);
      expect(c.list.isRemoved(11), isFalse);
      expect(c.list.animals.firstWhere((a) => a.id == 11).name, '수정된 이름');
    },
  );
  test('session switch cancels and ignores a late DELETE success', () async {
    final r = Repo()..pendingDelete = Completer<void>();
    final c = setup(r);
    final pending = c.confirm();
    c.list.setSession(Object());
    r.pendingDelete!.complete();
    await pending;
    expect(r.deleteToken!.isCancelled, isTrue);
    expect(c.phase, AnimalDeletePhase.signedOut);
    expect(c.list.isRemoved(11), isFalse);
    expect(c.list.animals, isEmpty);
  });
  test('signed out intent cannot issue DELETE', () async {
    final r = Repo();
    final c = setup(r, signedIn: false);
    await c.confirm();
    expect(r.deletes, 0);
    expect(c.phase, AnimalDeletePhase.signedOut);
  });
  test('dispose cancels and ignores late deletion', () async {
    final r = Repo()..pendingDelete = Completer<void>();
    final list = AnimalListController(r)..setSession(Object());
    addTearDown(list.dispose);
    final c = AnimalDeleteController(r, list, detail_test.model(11));
    final pending = c.confirm();
    c.dispose();
    r.pendingDelete!.complete();
    await pending;
    expect(r.deleteToken!.isCancelled, isTrue);
    expect(list.isRemoved(11), isFalse);
  });
  test('new session clears only old session tombstones', () async {
    final r = Repo();
    final c = setup(r);
    await c.list.load();
    await c.confirm();
    c.list.setSession(Object());
    expect(c.list.isRemoved(11), isFalse);
    expect(c.list.animals, isEmpty);
    expect(c.list.selectedId, isNull);
  });
  test(
    'removing another ID never replays its old PATCH into a fresh detail GET',
    () async {
      final r = Repo();
      final c = setup(r);
      await c.list.load();
      final other = c.list.animals.firstWhere((a) => a.id != 11).id;
      c.list.updated(
        detail_test.model(other),
        session: c.list.sessionIdentity!,
      );
      final d = AnimalDetailController(r, c.list);
      addTearDown(d.dispose);
      r.pendingDetails = true;
      final pending = d.load(other);
      await Future<void>.delayed(Duration.zero);
      await c.confirm();
      expect(r.detailTokens.last!.isCancelled, isFalse);
      r.requestsById.last.complete(
        update_test.value(id: other, name: '다른 개체 최신값'),
      );
      await pending;
      expect(d.data!.name, '다른 개체 최신값');
    },
  );
  test('newer list read invalidates an older deletion readback', () async {
    final r = Repo()..deleteError = const ApiException(ApiFailureKind.timeout);
    final c = setup(r);
    await c.list.load();
    await c.confirm();
    r.pending = true;
    final checking = c.recheck();
    final fresh = c.list.load(refresh: true);
    await Future<void>.delayed(Duration.zero);
    r.requests[1].complete(list_test.rows());
    await fresh;
    r.requests[0].complete([]);
    await checking;
    expect(c.phase, AnimalDeletePhase.uncertain);
    expect(c.list.isRemoved(11), isFalse);
    expect(c.list.animals, isNotEmpty);
  });
  test(
    'readback deduplicates and session switch rejects late absence',
    () async {
      final r = Repo()
        ..deleteError = const ApiException(ApiFailureKind.timeout);
      final c = setup(r);
      await c.list.load();
      await c.confirm();
      r.pending = true;
      final checking = c.recheck();
      await c.recheck();
      expect(r.requests.length, 1);
      c.list.setSession(Object());
      r.requests.single.complete([]);
      await checking;
      expect(r.tokens.last!.isCancelled, isTrue);
      expect(c.phase, AnimalDeletePhase.signedOut);
      expect(c.list.isRemoved(11), isFalse);
    },
  );
  test('revoked capability after DELETE cannot publish the result', () async {
    final r = Repo()..pendingDelete = Completer<void>();
    final c = setup(r);
    final pending = c.confirm();
    r.canCreate = false;
    r.pendingDelete!.complete();
    await pending;
    expect(c.phase, AnimalDeletePhase.signedOut);
    expect(c.list.sessionIdentity, isNull);
    expect(c.list.isRemoved(11), isFalse);
  });
  testWidgets(
    'unauthenticated screen cannot expose a destructive confirmation',
    (t) async {
      final r = Repo();
      final c = setup(r, signedIn: false);
      await host(t, r, c.list);
      expect(find.byKey(const ValueKey('delete')), findsNothing);
      expect(find.text('개체 삭제는 로그인 연결 후 사용할 수 있습니다.'), findsOneWidget);
      expect(r.deletes, 0);
    },
  );
  testWidgets(
    '401 hides the previous target and 403/404 never close as success',
    (t) async {
      final r = Repo()
        ..deleteError = const ApiException(
          ApiFailureKind.http,
          statusCode: 401,
        );
      final c = setup(r);
      await c.list.load();
      await host(t, r, c.list);
      await tap(t, 'delete');
      expect(c.list.sessionIdentity, isNull);
      expect(find.byKey(const ValueKey('confirmation')), findsNothing);
      expect(find.byType(AnimalDeleteScreen), findsOneWidget);
      expect(find.text('상세 11'), findsNothing);
    },
  );
  for (final status in [403, 404]) {
    testWidgets(
      'HTTP $status error keeps target data and allows explicit readback',
      (t) async {
        final r = Repo()
          ..deleteError = ApiException(ApiFailureKind.http, statusCode: status);
        final c = setup(r);
        await c.list.load();
        final original = c.list.animals;
        await host(t, r, c.list);
        await tap(t, 'delete');
        expect(find.byType(AnimalDeleteScreen), findsOneWidget);
        expect(c.list.animals, original);
        expect(c.list.isRemoved(11), isFalse);
        expect(find.byKey(const ValueKey('delete_recheck')), findsOneWidget);
        expect(r.deletes, 1);
      },
    );
  }
  testWidgets(
    'actual target info and confirmation; cancel never sends DELETE',
    (t) async {
      final r = Repo();
      final c = setup(r);
      await host(t, r, c.list);
      expect(find.text('상세 11'), findsWidgets);
      expect(find.text('욱이와 기록 32개를 지울까요?'), findsNothing);
      expect(find.byType(TextFormField), findsNothing);
      await tap(t, 'cancel_delete');
      expect(find.byKey(const ValueKey('confirmation')), findsNothing);
      await tap(t, 'reopen');
      expect(find.byKey(const ValueKey('confirmation')), findsOneWidget);
      await t.binding.handlePopRoute();
      await t.pumpAndSettle();
      expect(r.deletes, 0);
      expect(find.text('삭제 화면 열기'), findsOneWidget);
    },
  );
  testWidgets(
    'detail delete confirms once and closes both deletion and detail routes',
    (t) async {
      final r = Repo();
      final c = setup(r);
      await c.list.load();
      await host(t, r, c.list, detail: true);
      await tap(t, 'detail_delete_animal');
      expect(r.deletes, 0);
      await tap(t, 'delete');
      expect(r.deleteIds, [11]);
      expect(find.byType(AnimalDeleteScreen), findsNothing);
      expect(find.byType(AnimalDetailScreen), findsNothing);
      expect(find.text('삭제 화면 열기'), findsOneWidget);
      await list_test.host(t, c.list, home: const HomeScreen());
      expect(find.textContaining('상세 11'), findsNothing);
    },
  );
  testWidgets(
    'last animal uses existing empty list and home registration state',
    (t) async {
      final r = Repo()
        ..values = list_test.rows().where((a) => a.id == 11).toList();
      final c = setup(r);
      await c.list.load();
      await host(t, r, c.list);
      await tap(t, 'delete');
      await list_test.host(t, c.list, home: const HomeScreen());
      expect(find.text('첫 친구 등록하기'), findsOneWidget);
      await list_test.host(t, c.list, home: const AnimalListScreen());
      expect(find.byType(PetListEmptyScreen), findsOneWidget);
      expect(c.list.animals, isEmpty);
    },
  );
  testWidgets(
    'uncertain result stays open and explicit readback absence is not success copy',
    (t) async {
      final r = Repo()
        ..deleteError = const ApiException(ApiFailureKind.timeout);
      final c = setup(r);
      await c.list.load();
      await host(t, r, c.list, detail: true);
      await tap(t, 'detail_delete_animal');
      await tap(t, 'delete');
      expect(find.byType(AnimalDeleteScreen), findsOneWidget);
      expect(c.list.isRemoved(11), isFalse);
      r.values = [];
      await tap(t, 'delete_recheck');
      expect(find.textContaining('삭제 요청 성공을 확인한 것은 아닙니다.'), findsOneWidget);
      expect(r.deletes, 1);
      await tap(t, 'delete_leave_absent');
      expect(find.byType(AnimalDetailScreen), findsNothing);
    },
  );
  testWidgets('pending delete blocks duplicate tap and system back', (t) async {
    final r = Repo()..pendingDelete = Completer<void>();
    final c = setup(r);
    await host(t, r, c.list);
    await t.ensureVisible(find.byKey(const ValueKey('delete')));
    await t.pumpAndSettle();
    await t.tap(find.byKey(const ValueKey('delete')));
    await t.pump();
    await t.binding.handlePopRoute();
    await t.pump();
    expect(find.byType(AnimalDeleteScreen), findsOneWidget);
    expect(r.deletes, 1);
    r.pendingDelete!.complete();
    await t.pumpAndSettle();
    expect(r.deletes, 1);
  });
  testWidgets(
    'session change hides target data and invalidates in-flight response',
    (t) async {
      final r = Repo();
      final c = setup(r);
      await host(t, r, c.list);
      c.list.setSession(Object());
      await t.pumpAndSettle();
      expect(find.byKey(const ValueKey('confirmation')), findsNothing);
      expect(find.text('상세 11'), findsNothing);
      expect(r.deletes, 0);
    },
  );
  for (final size in [
    const Size(390, 844),
    const Size(360, 800),
    const Size(320, 640),
  ]) {
    for (final scale in [1.0, 1.5, 2.0]) {
      testWidgets('delete service layout $size text $scale', (t) async {
        final r = Repo();
        final c = setup(r);
        await host(t, r, c.list, size: size, scale: scale);
        await t.ensureVisible(find.byKey(const ValueKey('delete')));
        await t.pumpAndSettle();
        expect(t.takeException(), isNull);
        expect(r.deletes, 0);
      });
    }
  }
}
