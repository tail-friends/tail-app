import 'dart:async';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tail_friends/core/design_system/design_system.dart';
import 'package:tail_friends/core/network/api_exception.dart';
import 'package:tail_friends/core/network/app_api_scope.dart';
import 'package:tail_friends/features/home/presentation/home_screen.dart';
import 'package:tail_friends/features/pets/presentation/animal_list_controller.dart'
    as list_controller;
import 'package:tail_friends/features/records/data/log_create_request.dart';
import 'package:tail_friends/features/records/data/log_list_response.dart';
import 'package:tail_friends/features/records/data/log_repository.dart';
import 'package:tail_friends/features/records/data/log_feed_update.dart';
import 'package:tail_friends/features/records/presentation/feeding_record_sheet.dart';
import '../../pets/animal_list_api_test.dart' as animal_api;

class FakeLogRepository implements LogRepository {
  @override
  Future<void> deleteLog(int logId, {CancelToken? cancelToken}) async {}

  @override
  Future<LogRecord> updateFeed(
    int logId,
    LogFeedUpdate request, {
    CancelToken? cancelToken,
  }) async => throw UnimplementedError();
  @override
  bool canCreate = true;
  @override
  bool get canRead => canCreate;
  int calls = 0;
  LogCreateRequest? sent;
  CancelToken? token;
  Completer<LogCreateResult>? pending;
  Object? failure;
  final List<(int, LogRecordType?, int?, int)> listQueries = [];
  final Map<int?, LogListPage> listPages = {};

  @override
  Future<LogCreateResult> createFeed(
    LogCreateRequest request, {
    CancelToken? cancelToken,
  }) async {
    calls++;
    sent = request;
    token = cancelToken;
    if (failure != null) throw failure!;
    if (pending != null) {
      cancelToken?.whenCancel.then((_) {
        if (!pending!.isCompleted) {
          pending!.completeError(const ApiException(ApiFailureKind.cancelled));
        }
      });
      return pending!.future;
    }
    if (cancelToken?.isCancelled == true) {
      throw const LogAuthenticationRequired();
    }
    return const LogCreateResult(id: 33);
  }

  @override
  Future<LogListPage> loadLogs({
    required int animalId,
    LogRecordType? type,
    int? cursor,
    int size = 20,
    CancelToken? cancelToken,
  }) async {
    listQueries.add((animalId, type, cursor, size));
    return listPages[cursor] ?? const LogListPage(logs: [], nextCursor: null);
  }
}

Future<void> host(WidgetTester tester, FakeLogRepository repository) async {
  await tester.pumpWidget(
    MaterialApp(
      theme: AppTheme.mist,
      home: Scaffold(
        body: Builder(
          builder: (context) => TextButton(
            key: const ValueKey('open_feed'),
            onPressed: () => showFeedingRecordSheet(
              context,
              repository: repository,
              animalId: 42,
            ),
            child: const Text('열기'),
          ),
        ),
      ),
    ),
  );
  await tester.tap(find.byKey(const ValueKey('open_feed')));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('보내기 전에 실제 animalId와 FEED 입력을 구성하고 성공 후 닫는다', (tester) async {
    final repo = FakeLogRepository();
    var refreshed = false;
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.mist,
        home: Scaffold(
          body: Builder(
            builder: (context) => TextButton(
              onPressed: () => showFeedingRecordSheet(
                context,
                repository: repo,
                animalId: 42,
                onRecordSaved: () async => refreshed = true,
              ),
              child: const Text('열기'),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('열기'));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('feeding_increase')));
    await tester.pump();
    await tester.tap(find.byKey(const ValueKey('feeding_save')));
    await tester.pumpAndSettle();

    expect(repo.calls, 1);
    expect(repo.sent?.animalId, 42);
    expect(repo.sent?.count, 6);
    expect(repo.sent?.refused, isFalse);
    expect(repo.sent?.dusted, isFalse);
    expect(repo.sent?.date, matches(RegExp(r'^\d{4}-\d{2}-\d{2}$')));
    expect(refreshed, isTrue);
    expect(find.byKey(const ValueKey('feeding_record_sheet')), findsNothing);
  });

  testWidgets('일반 홈 급여 CTA는 선택한 실제 개체 ID를 저장에 사용한다', (tester) async {
    final animals = animal_api.Repo();
    final list = animal_api.controller(animals);
    await list.load();
    final logs = FakeLogRepository();
    await tester.pumpWidget(
      AppApiScope(
        speciesRepository: animal_api.SpeciesRepo(),
        animalRepository: animals,
        animalListController: list,
        logRepository: logs,
        child: MaterialApp(theme: AppTheme.mist, home: const HomeScreen()),
      ),
    );
    await tester.pumpAndSettle();
    final selectedId = list.selectedId;

    await tester.tap(find.byKey(const ValueKey('home_feeding_cta')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('feeding_save')));
    await tester.pumpAndSettle();

    expect(selectedId, isNotNull);
    expect(logs.sent?.animalId, selectedId);
    expect(list.phase, list_controller.AnimalListPhase.ready);
  });

  testWidgets('세션이 없으면 요청하지 않고 로그인을 안내한다', (tester) async {
    final repo = FakeLogRepository()..canCreate = false;
    await host(tester, repo);

    await tester.tap(find.byKey(const ValueKey('feeding_save')));
    await tester.pumpAndSettle();

    expect(repo.calls, 0);
    expect(find.text('로그인 후 급여 기록을 저장할 수 있습니다.'), findsOneWidget);
  });

  testWidgets('HTTP 401이면 세션 만료 안내를 표시한다', (tester) async {
    final repo = FakeLogRepository()
      ..failure = const ApiException(ApiFailureKind.server, statusCode: 401);
    await host(tester, repo);

    await tester.tap(find.byKey(const ValueKey('feeding_save')));
    await tester.pumpAndSettle();

    expect(repo.calls, 1);
    expect(find.text('로그인이 만료됐어요. 다시 로그인해 주세요.'), findsOneWidget);
  });

  testWidgets('저장 중 빠른 연속 탭도 요청 하나만 보낸다', (tester) async {
    final repo = FakeLogRepository()..pending = Completer<LogCreateResult>();
    await host(tester, repo);

    await tester.tap(find.byKey(const ValueKey('feeding_save')));
    await tester.pump();
    await tester.tap(find.byKey(const ValueKey('feeding_save')));
    await tester.pump();

    expect(repo.calls, 1);
    expect(repo.token?.isCancelled, isFalse);
    repo.pending!.complete(const LogCreateResult(id: 34));
    await tester.pumpAndSettle();
  });

  testWidgets('시트를 취소하면 진행 중 요청의 취소 토큰을 취소한다', (tester) async {
    final repo = FakeLogRepository()..pending = Completer<LogCreateResult>();
    await host(tester, repo);
    await tester.tap(find.byKey(const ValueKey('feeding_save')));
    await tester.pump();
    final token = repo.token;

    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();

    expect(token?.isCancelled, isTrue);
  });
}
