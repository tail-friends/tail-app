import 'dart:async';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tail_friends/features/records/data/log_create_request.dart';
import 'package:tail_friends/features/records/data/log_list_response.dart';
import 'package:tail_friends/features/records/data/log_repository.dart';
import 'package:tail_friends/features/records/data/log_feed_update.dart';
import 'package:tail_friends/features/records/presentation/log_list_controller.dart';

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
  final calls = <(int, LogRecordType?, int?)>[];
  Future<LogListPage> Function(int, LogRecordType?, int?)? respond;

  @override
  Future<LogCreateResult> createFeed(
    LogCreateRequest request, {
    CancelToken? cancelToken,
  }) async => const LogCreateResult(id: 1);

  @override
  Future<LogListPage> loadLogs({
    required int animalId,
    LogRecordType? type,
    int? cursor,
    int size = 20,
    CancelToken? cancelToken,
  }) {
    calls.add((animalId, type, cursor));
    return respond?.call(animalId, type, cursor) ??
        Future.value(const LogListPage(logs: [], nextCursor: null));
  }
}

LogRecord feed(int id) => LogRecord(
  id: id,
  type: LogRecordType.feed,
  date: '2026-12-30',
  food: '귀뚜라미',
  count: 5,
  refused: false,
  dusted: false,
  memo: '',
);

void main() {
  test('loads next cursor once and appends server-ordered entries', () async {
    final repo = FakeLogRepository()
      ..respond = (animalId, type, cursor) async => cursor == null
          ? LogListPage(logs: [feed(12)], nextCursor: 12)
          : LogListPage(logs: [feed(10)], nextCursor: null);
    final controller = LogListController(repo)..setSession(Object());
    addTearDown(controller.dispose);

    await controller.setQuery(animalId: 42, type: LogRecordType.feed);
    expect(controller.logs.map((item) => item.id), [12]);
    expect(controller.hasMore, isTrue);
    final first = controller.loadMore();
    final duplicate = controller.loadMore();
    await Future.wait([first, duplicate]);

    expect(repo.calls, [
      (42, LogRecordType.feed, null),
      (42, LogRecordType.feed, 12),
    ]);
    expect(controller.logs.map((item) => item.id), [12, 10]);
    expect(controller.hasMore, isFalse);
  });

  test(
    'filter change replaces query and prevents old response overwrite',
    () async {
      final stale = Completer<LogListPage>();
      final repo = FakeLogRepository()
        ..respond = (animalId, type, cursor) {
          if (type == null) return stale.future;
          return Future.value(LogListPage(logs: [feed(7)], nextCursor: null));
        };
      final controller = LogListController(repo)..setSession(Object());
      addTearDown(controller.dispose);

      final previous = controller.setQuery(animalId: 42);
      await controller.setQuery(animalId: 42, type: LogRecordType.feed);
      stale.complete(LogListPage(logs: [feed(99)], nextCursor: null));
      await previous;

      expect(controller.logs.map((item) => item.id), [7]);
      expect(repo.calls, [(42, null, null), (42, LogRecordType.feed, null)]);
    },
  );

  test(
    'session change clears previous account records and ignores old response',
    () async {
      final pending = Completer<LogListPage>();
      final repo = FakeLogRepository()..respond = (_, _, _) => pending.future;
      final firstSession = Object();
      final controller = LogListController(repo)..setSession(firstSession);
      addTearDown(controller.dispose);

      final read = controller.setQuery(animalId: 42);
      controller.setSession(Object());
      expect(controller.logs, isEmpty);
      expect(controller.phase, LogListPhase.idle);
      pending.complete(LogListPage(logs: [feed(1)], nextCursor: null));
      await read;

      expect(controller.logs, isEmpty);
      expect(controller.phase, LogListPhase.idle);
    },
  );

  test('repeated server cursor stops pagination rather than looping', () async {
    final repo = FakeLogRepository()
      ..respond = (_, _, cursor) async => cursor == null
          ? LogListPage(logs: [feed(9)], nextCursor: 9)
          : LogListPage(logs: [feed(9)], nextCursor: 9);
    final controller = LogListController(repo)..setSession(Object());
    addTearDown(controller.dispose);
    await controller.setQuery(animalId: 42);
    await controller.loadMore();
    expect(controller.logs.map((item) => item.id), [9]);
    expect(controller.hasMore, isFalse);
  });
}
