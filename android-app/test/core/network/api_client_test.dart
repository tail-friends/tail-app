import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tail_friends/core/network/api_client.dart';
import 'package:tail_friends/core/network/api_configuration.dart';
import 'package:tail_friends/core/network/api_exception.dart';

typedef Fetch =
    FutureOr<ResponseBody> Function(
      RequestOptions options,
      Future<void>? cancel,
    );

/// Intercepts Dio's real request pipeline; never opens a socket.
final class MemoryAdapter implements HttpClientAdapter {
  MemoryAdapter(this.respond);

  final Fetch respond;
  final requests = <RequestOptions>[];
  bool closed = false;

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    requests.add(options);
    return respond(options, cancelFuture);
  }

  @override
  void close({bool force = false}) => closed = true;
}

ResponseBody jsonBody(Object? body, [int status = 200]) =>
    ResponseBody.fromString(
      jsonEncode(body),
      status,
      headers: {
        Headers.contentTypeHeader: ['application/json'],
      },
    );

ResponseBody success([Object? data]) =>
    jsonBody({'success': true, 'data': data, 'error': null});

TypeMatcher<ApiException> failure(ApiFailureKind kind) =>
    isA<ApiException>().having((e) => e.kind, 'kind', kind);

void main() {
  late MemoryAdapter adapter;
  late ApiClient client;

  ApiClient create(
    MemoryAdapter adapter, {
    List<Interceptor> interceptors = const [],
  }) => ApiClient(
    configuration: ApiConfiguration(
      environment: ApiEnvironment.development,
      baseUrl: Uri.parse('https://example.test'),
    ),
    adapter: adapter,
    interceptors: interceptors,
  );

  setUp(() {
    adapter = MemoryAdapter((_, _) => success({'id': 1}));
    client = create(adapter);
  });
  tearDown(() => client.close(force: true));

  test(
    'JSON envelope decodes data and forwards query/body/method/timeouts',
    () async {
      final response = await client.request<int>(
        '/fixture',
        method: 'POST',
        data: {'name': 'fixture'},
        queryParameters: {'size': 20},
        decodeData: (data) => (data as Map<String, dynamic>)['id'] as int,
      );
      expect(response.data, 1);
      final request = adapter.requests.single;
      expect(request.method, 'POST');
      expect(request.uri.host, 'example.test');
      expect(request.queryParameters, {'size': 20});
      expect(request.data, {'name': 'fixture'});
      expect(request.connectTimeout, const Duration(seconds: 10));
      expect(request.sendTimeout, const Duration(seconds: 20));
      expect(request.receiveTimeout, const Duration(seconds: 20));
      expect(request.followRedirects, isFalse);
      expect(request.headers.containsKey('Authorization'), isFalse);
    },
  );

  test('204 never decodes JSON or invents data', () async {
    adapter = MemoryAdapter((_, _) => ResponseBody.fromString('', 204));
    client.close();
    client = create(adapter);
    final response = await client.request<Object?>(
      '/fixture',
      method: 'DELETE',
      decodeData: (_) => throw StateError('Must not decode 204'),
    );
    expect(response.success, isTrue);
    expect(response.data, isNull);
  });

  test(
    'nullable successful data is passed explicitly to its decoder',
    () async {
      adapter = MemoryAdapter((_, _) => success());
      client.close();
      client = create(adapter);
      final response = await client.request<String?>(
        '/fixture',
        decodeData: (data) => data as String?,
      );
      expect(response.data, isNull);
    },
  );

  for (final entry in {
    400: 'INVALID_INPUT',
    401: 'UNAUTHORIZED',
    403: 'FORBIDDEN',
    404: 'ANIMAL_NOT_FOUND',
    409: 'DUPLICATE_CLIENT_ID',
    422: 'NO_REPTILE_IN_PHOTO',
    429: 'AI_LIMIT_EXCEEDED',
    500: 'INTERNAL_ERROR',
    503: 'AI_UNAVAILABLE',
  }.entries) {
    final status = entry.key;
    test(
      'preserves server ErrorCode and error data for HTTP $status',
      () async {
        adapter = MemoryAdapter(
          (_, _) => jsonBody({
            'success': false,
            'data': {'id': 42},
            'error': {'code': entry.value, 'message': 'fixture-message'},
          }, status),
        );
        client.close();
        client = create(adapter);
        await expectLater(
          client.request<Object?>('/fixture', decodeData: (data) => data),
          throwsA(
            failure(ApiFailureKind.server)
                .having((e) => e.statusCode, 'status', status)
                .having((e) => e.serverError?.code, 'code', entry.value)
                .having((e) => e.serverError?.details, 'data', {'id': 42})
                .having((e) => e.isUnauthorized, '401', status == 401)
                .having(
                  (e) => e.toString(),
                  'redaction',
                  isNot(contains('fixture-message')),
                ),
          ),
        );
        expect(
          adapter.requests,
          hasLength(1),
        ); // No hidden retry or token refresh.
      },
    );
  }

  test(
    'unknown future error codes remain readable without enum migration',
    () async {
      adapter = MemoryAdapter(
        (_, _) => jsonBody({
          'success': false,
          'data': null,
          'error': {'code': 'FUTURE_SERVER_CODE', 'message': 'fixture'},
        }),
      );
      client.close();
      client = create(adapter);
      await expectLater(
        client.request<Object?>('/fixture', decodeData: (data) => data),
        throwsA(
          failure(
            ApiFailureKind.server,
          ).having((e) => e.serverError?.code, 'code', 'FUTURE_SERVER_CODE'),
        ),
      );
    },
  );

  for (final body in [
    <String, Object?>{},
    {'success': 'true', 'data': null, 'error': null},
    {
      'success': true,
      'data': null,
      'error': {'code': 'INVALID'},
    },
    {'success': false, 'data': null, 'error': null},
    {
      'success': false,
      'data': null,
      'error': {'code': 123, 'message': 'fixture'},
    },
  ]) {
    test('malformed envelopes are invalid responses', () async {
      adapter = MemoryAdapter((_, _) => jsonBody(body));
      client.close();
      client = create(adapter);
      await expectLater(
        client.request<Object?>('/fixture', decodeData: (data) => data),
        throwsA(failure(ApiFailureKind.invalidResponse)),
      );
    });
  }

  test('invalid JSON does not leak raw responses', () async {
    adapter = MemoryAdapter(
      (_, _) => ResponseBody.fromString(
        '{invalid',
        200,
        headers: {
          Headers.contentTypeHeader: ['application/json'],
        },
      ),
    );
    client.close();
    client = create(adapter);
    await expectLater(
      client.request<int>('/fixture', decodeData: (data) => data as int),
      throwsA(failure(ApiFailureKind.invalidResponse)),
    );
  });

  test('DTO type mismatches are invalid responses', () async {
    await expectLater(
      client.request<int>('/fixture', decodeData: (data) => data as int),
      throwsA(failure(ApiFailureKind.invalidResponse)),
    );
  });

  test('non-JSON HTTP failures keep HTTP status', () async {
    adapter = MemoryAdapter((_, _) => ResponseBody.fromString('gateway', 502));
    client.close();
    client = create(adapter);
    await expectLater(
      client.request<Object?>('/fixture', decodeData: (data) => data),
      throwsA(
        failure(ApiFailureKind.http).having((e) => e.statusCode, 'status', 502),
      ),
    );
  });

  for (final type in DioExceptionType.values.where(
    (v) => v != DioExceptionType.badResponse,
  )) {
    test(
      'maps Dio ${type.name} without exposing request or transport details',
      () async {
        adapter = MemoryAdapter(
          (request, _) => throw DioException(
            requestOptions: request,
            type: type,
            message: 'fixture-only-private',
          ),
        );
        client.close();
        client = create(adapter);
        final expected = switch (type) {
          DioExceptionType.connectionTimeout ||
          DioExceptionType.sendTimeout ||
          DioExceptionType.receiveTimeout ||
          DioExceptionType.transformTimeout => ApiFailureKind.timeout,
          DioExceptionType.cancel => ApiFailureKind.cancelled,
          DioExceptionType.connectionError => ApiFailureKind.connection,
          DioExceptionType.badCertificate => ApiFailureKind.certificate,
          _ => ApiFailureKind.unknown,
        };
        await expectLater(
          client.request<Object?>('/fixture', decodeData: (data) => data),
          throwsA(
            failure(expected).having(
              (e) => e.toString(),
              'redaction',
              isNot(contains('fixture-only-private')),
            ),
          ),
        );
      },
    );
  }

  test('CancelToken stops an in-flight request without retry', () async {
    final started = Completer<void>();
    adapter = MemoryAdapter((_, cancel) async {
      started.complete();
      await cancel;
      return success();
    });
    client.close();
    client = create(adapter);
    final token = CancelToken();
    final pending = client.request<Object?>(
      '/fixture',
      cancelToken: token,
      decodeData: (data) => data,
    );
    final expectation = expectLater(
      pending,
      throwsA(failure(ApiFailureKind.cancelled)),
    );
    await started.future;
    token.cancel();
    await expectation;
    expect(adapter.requests, hasLength(1));
  });

  test(
    'interceptor injection supports future authorization without automatic login',
    () async {
      client.close();
      client = create(
        adapter,
        interceptors: [
          InterceptorsWrapper(
            onRequest: (request, handler) {
              request.headers['Authorization'] = 'Bearer fixture-only';
              handler.next(request);
            },
          ),
        ],
      );
      await client.request<Object?>('/fixture', decodeData: (data) => data);
      expect(
        adapter.requests.single.headers['Authorization'],
        'Bearer fixture-only',
      );
    },
  );

  for (final path in [
    'https://other.example.test/fixture',
    '//other.example.test/fixture',
    '/fixture?token=x',
    '/fixture#x',
    '/\\other',
  ]) {
    test('rejects unsafe paths before reaching the adapter', () async {
      await expectLater(
        client.request<Object?>(path, decodeData: (data) => data),
        throwsArgumentError,
      );
      expect(adapter.requests, isEmpty);
    });
  }

  test(
    'an interceptor cannot forward a request to a different origin',
    () async {
      client.close();
      client = create(
        adapter,
        interceptors: [
          InterceptorsWrapper(
            onRequest: (request, handler) {
              request.baseUrl = 'https://other.example.test';
              handler.next(request);
            },
          ),
        ],
      );
      await expectLater(
        client.request<Object?>('/fixture', decodeData: (data) => data),
        throwsA(failure(ApiFailureKind.unknown)),
      );
      expect(adapter.requests, isEmpty);
    },
  );

  test('PDF bytes bypass the JSON envelope and do not create files', () async {
    adapter = MemoryAdapter(
      (_, _) => ResponseBody.fromBytes(
        [37, 80, 68, 70],
        200,
        headers: {
          Headers.contentTypeHeader: ['application/pdf'],
        },
      ),
    );
    client.close();
    client = create(adapter);
    expect(
      await client.requestBytes('/fixture', contentType: 'application/pdf'),
      [37, 80, 68, 70],
    );
  });

  test('binary error responses still preserve server codes', () async {
    adapter = MemoryAdapter(
      (_, _) => jsonBody({
        'success': false,
        'data': null,
        'error': {'code': 'ANIMAL_NOT_FOUND', 'message': 'fixture'},
      }, 404),
    );
    client.close();
    client = create(adapter);
    await expectLater(
      client.requestBytes('/fixture', contentType: 'application/pdf'),
      throwsA(
        failure(
          ApiFailureKind.server,
        ).having((e) => e.serverError?.code, 'code', 'ANIMAL_NOT_FOUND'),
      ),
    );
  });

  test('binary downloads reject an unexpected response MIME type', () async {
    await expectLater(
      client.requestBytes('/fixture', contentType: 'application/pdf'),
      throwsA(failure(ApiFailureKind.invalidResponse)),
    );
  });

  test('close releases the injected adapter', () {
    client.close();
    expect(adapter.closed, isTrue);
  });
}
