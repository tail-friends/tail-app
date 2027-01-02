import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tail_friends/core/network/api_client.dart';
import 'package:tail_friends/core/network/api_configuration.dart';
import 'package:tail_friends/core/network/api_exception.dart';
import 'package:tail_friends/features/records/data/log_create_request.dart';
import 'package:tail_friends/features/records/data/log_list_response.dart';
import 'package:tail_friends/features/records/data/log_repository.dart';
import 'package:tail_friends/features/records/data/log_feed_update.dart';

class Adapter implements HttpClientAdapter {
  Adapter(this.results);
  final List<Object?> results;
  RequestOptions? lastRequest;
  int calls = 0;

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? body,
    Future<void>? cancelFuture,
  ) async {
    calls++;
    lastRequest = options;
    final result = results.removeAt(0);
    if (result is DioException) throw result;
    final (status, value) = result as (int, Object?);
    return ResponseBody.fromString(
      jsonEncode(value),
      status,
      headers: {
        Headers.contentTypeHeader: ['application/json'],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}

LogCreateRequest request({String? clientId}) => LogCreateRequest(
  clientId: clientId,
  animalId: 42,
  date: '2026-10-22',
  food: '귀뚜라미',
  count: 5,
  refused: false,
  dusted: false,
  memo: 'memo',
);

ApiClient client(Adapter adapter) => ApiClient(
  configuration: ApiConfiguration(
    environment: ApiEnvironment.development,
    baseUrl: Uri.parse('http://localhost:8080'),
  ),
  adapter: adapter,
);

void main() {
  test('DELETE accepts HTTP 204 with no body and exact ID', () async {
    final adapter = Adapter([(204, null)]);
    final api = client(adapter);
    addTearDown(() => api.close(force: true));
    final repo = ApiLogRepository(api, isAuthenticated: () => true);
    await repo.deleteLog(7);
    expect(adapter.lastRequest!.path, '/api/v1/logs/7');
    expect(adapter.lastRequest!.method, 'DELETE');
    expect(adapter.lastRequest!.data, isNull);
  });
  test('DELETE blocks missing authentication and invalid IDs', () async {
    final adapter = Adapter([]);
    final api = client(adapter);
    addTearDown(() => api.close(force: true));
    final repo = ApiLogRepository(api, isAuthenticated: () => false);
    await expectLater(
      repo.deleteLog(7),
      throwsA(isA<LogAuthenticationRequired>()),
    );
    await expectLater(repo.deleteLog(0), throwsArgumentError);
    expect(adapter.calls, 0);
  });
  test('PATCH uses exact log ID and only changed fields', () async {
    const original = LogRecord(
      id: 7,
      type: LogRecordType.feed,
      date: '2026-12-30',
      memo: '',
      food: 'cricket',
      count: 5,
      refused: false,
      dusted: false,
    );
    final adapter = Adapter([
      (
        200,
        {
          'success': true,
          'error': null,
          'data': {
            'id': 7,
            'type': 'FEED',
            'date': '2026-12-30',
            'memo': '',
            'food': 'cricket',
            'count': 6,
            'refused': false,
            'dusted': false,
          },
        },
      ),
    ]);
    final api = client(adapter);
    addTearDown(() => api.close(force: true));
    final repo = ApiLogRepository(api, isAuthenticated: () => true);
    final request = LogFeedUpdate(
      original: original,
      food: 'cricket',
      count: 6,
      refused: false,
      memo: '',
    );
    expect((await repo.updateFeed(7, request)).count, 6);
    expect(adapter.lastRequest!.method, 'PATCH');
    expect(adapter.lastRequest!.path, '/api/v1/logs/7');
    expect(adapter.lastRequest!.data, {'count': 6});
  });
  test('POSTs exact endpoint and decodes the 201 response', () async {
    final adapter = Adapter([
      (
        201,
        {
          'success': true,
          'data': {
            'id': 7,
            'pointsEarned': 2,
            'newAlerts': [],
            'feed': {
              'status': 'UPCOMING',
              'lastDate': '2026-10-22',
              'nextDate': '2026-10-25',
              'daysLeft': 3,
            },
          },
          'error': null,
        },
      ),
    ]);
    final api = client(adapter);
    addTearDown(() => api.close(force: true));
    final repo = ApiLogRepository(api, isAuthenticated: () => true);

    final result = await repo.createFeed(request());

    expect(result.id, 7);
    expect(adapter.calls, 1);
    expect(adapter.lastRequest!.method, 'POST');
    expect(adapter.lastRequest!.path, '/api/v1/logs');
    expect(adapter.lastRequest!.data, containsPair('animalId', 42));
    expect(adapter.lastRequest!.data, containsPair('type', 'FEED'));
  });

  test('blocks unauthenticated requests before transport', () async {
    final adapter = Adapter([]);
    final api = client(adapter);
    addTearDown(() => api.close(force: true));
    final repo = ApiLogRepository(api, isAuthenticated: () => false);

    await expectLater(
      repo.createFeed(request()),
      throwsA(isA<LogAuthenticationRequired>()),
    );
    expect(adapter.calls, 0);
  });

  test('reuses the same client id after an ambiguous network result', () async {
    final adapter = Adapter([
      DioException(
        requestOptions: RequestOptions(path: '/api/v1/logs'),
        type: DioExceptionType.receiveTimeout,
      ),
      (
        201,
        {
          'success': true,
          'data': {
            'id': 88,
            'pointsEarned': 0,
            'newAlerts': [],
            'feed': {
              'status': 'UPCOMING',
              'lastDate': '2026-10-22',
              'nextDate': '2026-10-25',
              'daysLeft': 3,
            },
          },
          'error': null,
        },
      ),
    ]);
    final api = client(adapter);
    addTearDown(() => api.close(force: true));
    final repo = ApiLogRepository(api, isAuthenticated: () => true);
    final original = request(clientId: '11111111-1111-4111-8111-111111111111');

    await expectLater(repo.createFeed(original), throwsA(isA<ApiException>()));
    final result = await repo.createFeed(request());

    expect(result.id, 88);
    expect(adapter.calls, 2);
    expect(
      (adapter.lastRequest!.data as Map<String, Object?>)['clientId'],
      original.clientId,
    );
  });

  test('treats backend duplicate-client response as prior success', () async {
    final adapter = Adapter([
      (
        409,
        {
          'success': false,
          'data': {'id': 91},
          'error': {'code': 'DUPLICATE_CLIENT_ID', 'message': 'duplicate'},
        },
      ),
    ]);
    final api = client(adapter);
    addTearDown(() => api.close(force: true));

    final result = await ApiLogRepository(
      api,
      isAuthenticated: () => true,
    ).createFeed(request());

    expect(result.id, 91);
  });

  test(
    'discards an uncertain request id when the user session changes',
    () async {
      final adapter = Adapter([
        DioException(
          requestOptions: RequestOptions(path: '/api/v1/logs'),
          type: DioExceptionType.receiveTimeout,
        ),
        (
          201,
          {
            'success': true,
            'data': {
              'id': 92,
              'pointsEarned': 0,
              'newAlerts': [],
              'feed': {
                'status': 'UPCOMING',
                'lastDate': '2026-10-22',
                'nextDate': '2026-10-25',
                'daysLeft': 3,
              },
            },
            'error': null,
          },
        ),
      ]);
      final api = client(adapter);
      addTearDown(() => api.close(force: true));
      var currentSession = Object();
      final repo = ApiLogRepository(
        api,
        isAuthenticated: () => true,
        sessionIdentity: () => currentSession,
      );
      final original = request(
        clientId: '22222222-2222-4222-8222-222222222222',
      );

      await expectLater(
        repo.createFeed(original),
        throwsA(isA<ApiException>()),
      );
      currentSession = Object();
      await repo.createFeed(request());

      expect(
        (adapter.lastRequest!.data as Map<String, Object?>)['clientId'],
        isNot(original.clientId),
      );
    },
  );

  test('GETs exact log query and parses cursor page', () async {
    final adapter = Adapter([
      (
        200,
        {
          'success': true,
          'data': {
            'logs': [
              {
                'id': 14,
                'type': 'FEED',
                'date': '2026-12-30',
                'food': '귀뚜라미',
                'count': 5,
                'refused': false,
                'dusted': false,
                'memo': '',
              },
            ],
            'nextCursor': 14,
          },
          'error': null,
        },
      ),
    ]);
    final api = client(adapter);
    addTearDown(() => api.close(force: true));
    final page = await ApiLogRepository(
      api,
      isAuthenticated: () => true,
    ).loadLogs(animalId: 42, type: LogRecordType.feed, cursor: 18, size: 20);

    expect(adapter.calls, 1);
    expect(adapter.lastRequest!.method, 'GET');
    expect(adapter.lastRequest!.path, '/api/v1/logs');
    expect(adapter.lastRequest!.queryParameters, {
      'animalId': 42,
      'type': 'FEED',
      'cursor': 18,
      'size': 20,
    });
    expect(page.logs.single.id, 14);
    expect(page.nextCursor, 14);
  });

  test('omits type and cursor for all records first page', () async {
    final adapter = Adapter([
      (
        200,
        {
          'success': true,
          'data': {'logs': [], 'nextCursor': null},
          'error': null,
        },
      ),
    ]);
    final api = client(adapter);
    addTearDown(() => api.close(force: true));
    final page = await ApiLogRepository(
      api,
      isAuthenticated: () => true,
    ).loadLogs(animalId: 42);

    expect(page.logs, isEmpty);
    expect(adapter.lastRequest!.queryParameters, {'animalId': 42, 'size': 20});
  });

  test('blocks unauthenticated log reads before transport', () async {
    final adapter = Adapter([]);
    final api = client(adapter);
    addTearDown(() => api.close(force: true));
    final repo = ApiLogRepository(api, isAuthenticated: () => false);

    await expectLater(
      repo.loadLogs(animalId: 42),
      throwsA(isA<LogAuthenticationRequired>()),
    );
    expect(adapter.calls, 0);
  });

  test('rejects server page sizes outside the controller contract', () async {
    final adapter = Adapter([]);
    final api = client(adapter);
    addTearDown(() => api.close(force: true));
    final repo = ApiLogRepository(api, isAuthenticated: () => true);

    await expectLater(
      repo.loadLogs(animalId: 42, size: 101),
      throwsArgumentError,
    );
    await expectLater(repo.loadLogs(animalId: 0), throwsArgumentError);
    expect(adapter.calls, 0);
  });

  test('maps HTTP 401 and timeout without exposing response details', () async {
    final unauthorizedAdapter = Adapter([
      (
        401,
        {
          'success': false,
          'data': null,
          'error': {'code': 'UNAUTHORIZED', 'message': 'expired'},
        },
      ),
    ]);
    final unauthorizedClient = client(unauthorizedAdapter);
    addTearDown(() => unauthorizedClient.close(force: true));
    final repo = ApiLogRepository(
      unauthorizedClient,
      isAuthenticated: () => true,
    );
    await expectLater(
      repo.loadLogs(animalId: 42),
      throwsA(
        isA<ApiException>().having((error) => error.statusCode, 'status', 401),
      ),
    );

    final timeoutAdapter = Adapter([
      DioException(
        requestOptions: RequestOptions(path: '/api/v1/logs'),
        type: DioExceptionType.receiveTimeout,
      ),
    ]);
    final timeoutClient = client(timeoutAdapter);
    addTearDown(() => timeoutClient.close(force: true));
    await expectLater(
      ApiLogRepository(
        timeoutClient,
        isAuthenticated: () => true,
      ).loadLogs(animalId: 42),
      throwsA(
        isA<ApiException>().having(
          (error) => error.kind,
          'kind',
          ApiFailureKind.timeout,
        ),
      ),
    );
  });
}
