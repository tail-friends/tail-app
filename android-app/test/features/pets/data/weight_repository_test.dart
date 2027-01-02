import 'dart:convert';
import 'dart:typed_data';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tail_friends/core/network/api_client.dart';
import 'package:tail_friends/core/network/api_configuration.dart';
import 'package:tail_friends/core/network/api_exception.dart';
import 'package:tail_friends/features/pets/data/weight_repository.dart';

class _Adapter implements HttpClientAdapter {
  int calls = 0;
  RequestOptions? request;
  int status = 200;
  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    calls++;
    request = options;
    return ResponseBody.fromString(
      jsonEncode({
        'success': status == 200,
        'error': null,
        'data': {
          'points': [
            {'date': '2026-10-22', 'value': 50.2},
          ],
        },
      }),
      status,
      headers: {
        Headers.contentTypeHeader: ['application/json'],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}

void main() {
  test('parses ordered and same-day points without inventing measurements', () {
    final points = WeightRepository.parse({
      'points': [
        {'date': '2026-10-22', 'value': 50},
        {'date': '2026-10-22', 'value': 50.2},
      ],
    });
    expect(points.length, 2);
    expect(points.last.value, 50.2);
    expect(WeightRepository.parse({'points': []}), isEmpty);
  });
  test('rejects malformed dates and values', () {
    expect(
      () => WeightRepository.parse({
        'points': [
          {'date': '2026-02-30', 'value': 2},
        ],
      }),
      throwsFormatException,
    );
    expect(
      () => WeightRepository.parse({
        'points': [
          {'date': '2026-10-22', 'value': '50'},
        ],
      }),
      throwsFormatException,
    );
  });
  test(
    'uses exact endpoint and optional date query; blocks signed-out requests',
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
      var signedIn = false;
      final repo = WeightRepository(client, isAuthenticated: () => signedIn);
      await expectLater(repo.load(42), throwsA(isA<ApiException>()));
      expect(adapter.calls, 0);
      signedIn = true;
      expect(
        (await repo.load(42, from: DateTime(2026, 10, 1))).single.value,
        50.2,
      );
      expect(adapter.request!.path, '/api/v1/animals/42/weights');
      expect(adapter.request!.queryParameters, {'from': '2026-10-01'});
      await expectLater(repo.load(0), throwsArgumentError);
      await expectLater(
        repo.load(42, from: DateTime(2026, 10, 22), to: DateTime(2026, 10, 1)),
        throwsArgumentError,
      );
    },
  );
}
