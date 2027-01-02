import 'dart:convert';
import 'dart:typed_data';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tail_friends/core/design_system/design_system.dart';
import 'package:tail_friends/core/network/api_client.dart';
import 'package:tail_friends/core/network/api_configuration.dart';
import 'package:tail_friends/core/network/api_exception.dart';
import 'package:tail_friends/features/home/data/today_repository.dart';
import 'package:tail_friends/features/home/presentation/today_tasks_screen.dart';

Map<String, Object?> fixture() => {
  'date': '2027-01-02',
  'feeds': [
    {
      'animalId': 42,
      'name': '계약 개체',
      'thumbnailUrl': null,
      'status': 'OVERDUE',
      'overdueDays': 2,
      'suggested': {'food': '귀뚜라미', 'count': 3},
    },
  ],
  'schedules': [
    {
      'scheduleId': 7,
      'animalId': null,
      'name': '공통 일정',
      'nextDate': '2027-01-01',
    },
  ],
  'alerts': [
    {'id': 8, 'animalId': 42, 'type': 'WEIGHT_LOSS_ALERT'},
  ],
  'done': [
    {'type': 'SCHEDULE', 'animalId': null, 'scheduleId': 9},
  ],
};

class _Adapter implements HttpClientAdapter {
  RequestOptions? request;
  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? body,
    Future<void>? cancelled,
  ) async {
    request = options;
    return ResponseBody.fromString(
      jsonEncode({'success': true, 'data': fixture(), 'error': null}),
      200,
      headers: {
        Headers.contentTypeHeader: ['application/json'],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}

void main() {
  test('parses four server sections and nullable common schedule animal', () {
    final data = TodaySnapshot.fromJson(fixture());
    expect(data.tasks.length, 4);
    expect(data.tasks.first.animalId, 42);
    expect(data.tasks.first.category, TodayCategory.overdue);
    expect(data.tasks[1].animalId, isNull);
    expect(data.tasks.last.key, 'done-SCHEDULE-9');
  });
  test('rejects missing arrays and malformed dates', () {
    expect(
      () => TodaySnapshot.fromJson({'date': '2027-01-02'}),
      throwsFormatException,
    );
    expect(
      () => TodaySnapshot.fromJson({...fixture(), 'date': '2027-02-30'}),
      throwsFormatException,
    );
  });
  test(
    'requires authentication and uses server KST date default without parameters',
    () async {
      final adapter = _Adapter();
      final client = ApiClient(
        configuration: ApiConfiguration(
          environment: ApiEnvironment.development,
          baseUrl: Uri.parse('http://localhost:8080'),
        ),
        adapter: adapter,
      );
      addTearDown(() => client.close(force: true));
      var authenticated = false;
      final repo = TodayRepository(
        client,
        isAuthenticated: () => authenticated,
      );
      await expectLater(repo.load(), throwsA(isA<ApiException>()));
      expect(adapter.request, isNull);
      authenticated = true;
      expect((await repo.load()).tasks.length, 4);
      expect(adapter.request!.path, '/api/v1/today');
      expect(adapter.request!.queryParameters, isEmpty);
    },
  );
  testWidgets('data UI uses server date and entries without preview fixtures', (
    t,
  ) async {
    await t.pumpWidget(
      MaterialApp(
        theme: AppTheme.mist,
        home: TodayTasksScreen.data(TodaySnapshot.fromJson(fixture())),
      ),
    );
    await t.pumpAndSettle();
    expect(find.text('2027-01-02'), findsOneWidget);
    expect(find.text('계약 개체'), findsOneWidget);
    expect(find.text('레오'), findsNothing);
    expect(t.takeException(), isNull);
  });
  testWidgets('empty server lists show empty state', (t) async {
    await t.pumpWidget(
      MaterialApp(
        theme: AppTheme.mist,
        home: const TodayTasksScreen.data(TodaySnapshot('2027-01-02', [])),
      ),
    );
    await t.pumpAndSettle();
    expect(find.text('오늘 할 일이 없어요.'), findsOneWidget);
    expect(t.takeException(), isNull);
  });
}
