import 'dart:convert';
import 'dart:typed_data';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tail_friends/core/network/api_client.dart';
import 'package:tail_friends/core/network/api_configuration.dart';
import 'package:tail_friends/core/network/api_exception.dart';
import 'package:tail_friends/features/pets/data/species_dto.dart';
import 'package:tail_friends/features/pets/data/species_repository.dart';
import 'package:tail_friends/features/pets/domain/species.dart';

Map<String, dynamic> syntheticRow() => {
  'id': 37,
  'name': '합성 종',
  'shape': 'gecko',
  'category': 'reptile',
  'spiky': false,
  'feedIntervalDays': 4,
  'shedIntervalDays': null,
  'defaultHome': 'desert',
  'englishName': null,
  'scientificName': 'Synthetic gecko',
  'aliases': ['별칭'],
  'envRange': {
    'hot': null,
    'cool': {'min': 20.5, 'max': 25},
    'humidity': {'min': 30, 'max': 60},
  },
};

class SpeciesAdapter implements HttpClientAdapter {
  SpeciesAdapter(this.rows);
  final List<Object?> rows;
  RequestOptions? request;
  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    request = options;
    return ResponseBody.fromString(
      jsonEncode({
        'success': true,
        'data': {'species': rows},
        'error': null,
      }),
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
  test(
    'DTO parses actual field names and null ranges without defaults for IDs',
    () {
      final dto = SpeciesDto.fromJson(syntheticRow());
      expect(dto.id, 37);
      expect(dto.shedIntervalDays, isNull);
      expect(dto.envRange?['cool']?['min'], 20.5);
      expect(dto.toDomain().group, SpeciesGroup.lizard);
      expect(dto.toDomain().matches('별칭'), isTrue);
      expect(dto.toDomain().matches('synthetic'), isTrue);
      expect(SpeciesSelection.server(dto.toDomain()).serverId, 37);
      expect(SpeciesSelection.custom('직접 입력').serverId, isNull);
    },
  );
  for (final entry in {
    'gecko': SpeciesGroup.lizard,
    'lizard': SpeciesGroup.lizard,
    'snake': SpeciesGroup.snake,
    'turtle': SpeciesGroup.turtle,
    'future': SpeciesGroup.other,
  }.entries) {
    test('tabs use shape ${entry.key}, never category reptile', () {
      expect(
        SpeciesDto.fromJson({
          ...syntheticRow(),
          'shape': entry.key,
        }).toDomain().group,
        entry.value,
      );
    });
  }
  for (final invalid in [
    {...syntheticRow(), 'id': '37'},
    {...syntheticRow(), 'id': 0},
    {...syntheticRow(), 'name': null},
    {
      ...syntheticRow(),
      'aliases': [7],
    },
    {...syntheticRow(), 'feedIntervalDays': 1.2},
    {...syntheticRow(), 'envRange': 'invalid'},
  ]) {
    test('rejects malformed DTO instead of inventing identity', () {
      expect(() => SpeciesDto.fromJson(invalid), throwsFormatException);
    });
  }
  for (final scenario in ['valid', 'empty', 'duplicate']) {
    test(
      'repository $scenario uses only public GET with no parameters',
      () async {
        final adapter = SpeciesAdapter(
          scenario == 'empty'
              ? []
              : [syntheticRow(), if (scenario == 'duplicate') syntheticRow()],
        );
        final client = ApiClient(
          configuration: ApiConfiguration(
            environment: ApiEnvironment.development,
            baseUrl: Uri.parse('https://fixture.example.test'),
          ),
          adapter: adapter,
        );
        addTearDown(() => client.close(force: true));
        final token = CancelToken();
        final request = ApiSpeciesRepository(client).load(cancelToken: token);
        if (scenario == 'duplicate') {
          await expectLater(
            request,
            throwsA(
              isA<ApiException>().having(
                (e) => e.kind,
                'kind',
                ApiFailureKind.invalidResponse,
              ),
            ),
          );
        } else {
          expect(await request, hasLength(scenario == 'empty' ? 0 : 1));
        }
        expect(adapter.request?.method, 'GET');
        expect(adapter.request?.path, '/api/v1/species');
        expect(adapter.request?.queryParameters, isEmpty);
        expect(adapter.request?.headers.containsKey('Authorization'), isFalse);
        expect(adapter.request?.cancelToken, same(token));
      },
    );
  }
}
