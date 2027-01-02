import 'dart:async';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tail_friends/core/network/api_exception.dart';
import 'package:tail_friends/features/records/presentation/record_delete_controller.dart';
import 'log_list_controller_test.dart' as fixture;

class _Repository extends fixture.FakeLogRepository {
  int deleteCalls = 0;
  int? id;
  CancelToken? token;
  Future<void> Function()? deleteRespond;
  @override
  Future<void> deleteLog(int logId, {CancelToken? cancelToken}) async {
    deleteCalls++;
    id = logId;
    token = cancelToken;
    await deleteRespond?.call();
  }
}

void main() {
  test(
    'requires session, sends exact ID, prevents overlapping deletion',
    () async {
      final repo = _Repository();
      final controller = RecordDeleteController(repo);
      addTearDown(controller.dispose);
      expect(await controller.delete(7), RecordDeleteOutcome.expired);
      expect(repo.deleteCalls, 0);
      controller.setSession(Object());
      final pending = Completer<void>();
      repo.deleteRespond = () => pending.future;
      final result = controller.delete(7);
      expect(await controller.delete(7), RecordDeleteOutcome.ignored);
      expect(repo.id, 7);
      pending.complete();
      expect(await result, RecordDeleteOutcome.success);
      expect(repo.deleteCalls, 1);
    },
  );
  test(
    'timeout retains uncertain ID and never sends automatic second DELETE',
    () async {
      final repo = _Repository()
        ..deleteRespond = () async =>
            throw const ApiException(ApiFailureKind.timeout);
      final controller = RecordDeleteController(repo)..setSession(Object());
      addTearDown(controller.dispose);
      expect(await controller.delete(7), RecordDeleteOutcome.uncertain);
      expect(await controller.delete(7), RecordDeleteOutcome.ignored);
      expect(repo.deleteCalls, 1);
      expect(controller.uncertainIds, {7});
    },
  );
  test('session change cancels request and ignores old success', () async {
    final pending = Completer<void>();
    final repo = _Repository()..deleteRespond = () => pending.future;
    final controller = RecordDeleteController(repo)..setSession(Object());
    addTearDown(controller.dispose);
    final request = controller.delete(7);
    controller.setSession(Object());
    expect(repo.token!.isCancelled, isTrue);
    pending.complete();
    expect(await request, RecordDeleteOutcome.ignored);
  });
  for (final code in [401, 403, 404]) {
    test('HTTP $code does not report deletion success', () async {
      final repo = _Repository()
        ..deleteRespond = () async =>
            throw ApiException(ApiFailureKind.http, statusCode: code);
      final controller = RecordDeleteController(repo)..setSession(Object());
      addTearDown(controller.dispose);
      expect(
        await controller.delete(7),
        code == 401 ? RecordDeleteOutcome.expired : RecordDeleteOutcome.failed,
      );
    });
  }
}
