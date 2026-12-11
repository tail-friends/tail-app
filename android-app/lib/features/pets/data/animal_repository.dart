import 'package:dio/dio.dart';

import '../../../core/network/api_client.dart';
import '../../../core/network/api_exception.dart';
import '../domain/species.dart';
import '../domain/animal_summary.dart';
import 'animal_list_dto.dart';
import '../domain/animal_detail.dart';
import 'animal_detail_dto.dart';
import 'animal_update_request.dart';
import 'animal_home_dto.dart';
import 'animal_cooling_dto.dart';
import '../domain/animal_home_selection.dart';

export '../domain/animal_detail.dart' show AnimalSex;

/// Backend AnimalCreateRequest, not a persisted or preview animal.
final class AnimalCreateRequest {
  AnimalCreateRequest({
    required String name,
    required this.species,
    required this.feedIntervalDays,
    this.sex = AnimalSex.unknown,
    this.hatchDate,
    this.morph,
    this.memo,
    DateTime? now,
  }) : name = name.trim() {
    final kst = (now ?? DateTime.now()).toUtc().add(const Duration(hours: 9));
    if (this.name.isEmpty ||
        this.name.length > 30 ||
        feedIntervalDays < 1 ||
        feedIntervalDays > 60 ||
        (morph?.length ?? 0) > 40 ||
        (memo?.length ?? 0) > 300 ||
        species.name.trim().isEmpty ||
        (species.isCustom && species.name.length > 40) ||
        (species.serverId != null && species.serverId! <= 0)) {
      throw ArgumentError('Invalid animal registration fields.');
    }
    if (hatchDate != null &&
        DateTime.utc(
          hatchDate!.year,
          hatchDate!.month,
          hatchDate!.day,
        ).isAfter(DateTime.utc(kst.year, kst.month, kst.day))) {
      throw ArgumentError('Hatch date cannot be after today in Korea.');
    }
  }

  final String name;
  final SpeciesSelection species;
  final int feedIntervalDays;
  final AnimalSex sex;
  final DateTime? hatchDate;
  final String? morph, memo;

  Map<String, Object?> toJson() => {
    'name': name,
    if (species.serverId != null)
      'speciesId': species.serverId
    else
      'speciesName': species.name,
    'sex': sex.name.toUpperCase(),
    'feedIntervalDays': feedIntervalDays,
    if (morph != null) 'morph': morph,
    if (memo != null) 'memo': memo,
    if (hatchDate != null)
      'hatchDate':
          '${hatchDate!.year.toString().padLeft(4, '0')}-'
          '${hatchDate!.month.toString().padLeft(2, '0')}-'
          '${hatchDate!.day.toString().padLeft(2, '0')}',
  };
}

final class AnimalCreateResponse {
  const AnimalCreateResponse(this.id);
  factory AnimalCreateResponse.fromJson(Object? data) {
    if (data is! Map<String, dynamic> ||
        data['id'] is! int ||
        (data['id'] as int) <= 0) {
      throw const FormatException('Invalid created animal ID.');
    }
    return AnimalCreateResponse(data['id'] as int);
  }
  final int id;
}

class AnimalAuthenticationRequired implements Exception {
  const AnimalAuthenticationRequired();
}

abstract interface class AnimalRepository {
  bool get canChangeCooling;
  Future<AnimalCooling?> changeCooling(
    int animalId,
    AnimalCoolingRequest request, {
    CancelToken? cancelToken,
  });
  bool get canCreate;
  bool get canRead;
  bool get canUpdate;
  bool get canDelete;
  bool get canChangeHome;
  Future<AnimalHomeSelection> changeHome(
    int animalId,
    AnimalHomeRequest request, {
    CancelToken? cancelToken,
  });
  Future<void> delete(int animalId, {CancelToken? cancelToken});
  Future<List<AnimalSummary>> load({CancelToken? cancelToken});
  Future<AnimalDetail> detail(int animalId, {CancelToken? cancelToken});
  Future<AnimalDetail> update(
    int animalId,
    AnimalUpdateRequest request, {
    CancelToken? cancelToken,
  });
  Future<AnimalCreateResponse> create(
    AnimalCreateRequest request, {
    CancelToken? cancelToken,
  });
}

/// Supply an authenticated ApiClient and its current session predicate together.
/// There is no automatic retry: POST has no backend idempotency contract.
final class ApiAnimalRepository implements AnimalRepository {
  @override
  bool get canChangeCooling => isAuthenticated();
  @override
  Future<AnimalCooling?> changeCooling(
    int animalId,
    AnimalCoolingRequest request, {
    CancelToken? cancelToken,
  }) async {
    if (animalId <= 0) throw ArgumentError('A server animal ID is required.');
    if (!canChangeCooling) throw const AnimalAuthenticationRequired();
    final response = await client.request<AnimalCoolingResponse>(
      '/api/v1/animals/$animalId/cooling',
      method: 'PUT',
      data: request.toJson(),
      expectedStatusCode: 200,
      cancelToken: cancelToken,
      decodeData: AnimalCoolingResponse.fromJson,
    );
    if (response.data == null) {
      throw const ApiException(ApiFailureKind.invalidResponse);
    }
    final value = response.data!.cooling;
    if (value?.startDate != request.startDate ||
        value?.endDate != request.endDate) {
      throw const ApiException(ApiFailureKind.invalidResponse);
    }
    return value;
  }

  ApiAnimalRepository(this.client, {required this.isAuthenticated});
  final ApiClient client;
  final bool Function() isAuthenticated;
  @override
  bool get canCreate => isAuthenticated();
  @override
  bool get canRead => isAuthenticated();
  @override
  bool get canUpdate => isAuthenticated();
  @override
  bool get canDelete => isAuthenticated();
  @override
  bool get canChangeHome => isAuthenticated();

  @override
  Future<AnimalHomeSelection> changeHome(
    int animalId,
    AnimalHomeRequest request, {
    CancelToken? cancelToken,
  }) async {
    if (animalId <= 0) throw ArgumentError('A server animal ID is required.');
    if (!canChangeHome) throw const AnimalAuthenticationRequired();
    final response = await client.request<AnimalHomeResponse>(
      '/api/v1/animals/$animalId/home',
      method: 'PATCH',
      data: request.toJson(),
      expectedStatusCode: 200,
      cancelToken: cancelToken,
      decodeData: AnimalHomeResponse.fromJson,
    );
    if (response.data == null) {
      throw const ApiException(ApiFailureKind.invalidResponse);
    }
    final result = response.data!.selection;
    if (request.selection.home != null && result != request.selection) {
      throw const ApiException(ApiFailureKind.invalidResponse);
    }
    // An enclosure ID can resolve to a built-in theme on the server.
    if (result.enclosureId != null &&
        result.enclosureId != request.selection.enclosureId) {
      throw const ApiException(ApiFailureKind.invalidResponse);
    }
    return result;
  }

  @override
  Future<void> delete(int animalId, {CancelToken? cancelToken}) async {
    if (animalId <= 0) throw ArgumentError('A server animal ID is required.');
    if (!canDelete) throw const AnimalAuthenticationRequired();
    await client.request<void>(
      '/api/v1/animals/$animalId',
      method: 'DELETE',
      expectedStatusCode: 204,
      cancelToken: cancelToken,
      decodeData: (_) => throw const FormatException('Expected no content.'),
    );
  }

  @override
  Future<AnimalDetail> update(
    int animalId,
    AnimalUpdateRequest request, {
    CancelToken? cancelToken,
  }) async {
    if (animalId <= 0) throw ArgumentError('A server animal ID is required.');
    if (!canUpdate) throw const AnimalAuthenticationRequired();
    if (request.isEmpty) throw ArgumentError('An update must contain changes.');
    final response = await client.request<AnimalDetailDto>(
      '/api/v1/animals/$animalId',
      method: 'PATCH',
      data: request.toJson(),
      cancelToken: cancelToken,
      decodeData: AnimalDetailDto.fromJson,
    );
    final value = response.data?.toDomain();
    if (value == null || value.id != animalId) {
      throw const ApiException(ApiFailureKind.invalidResponse);
    }
    return value;
  }

  @override
  Future<AnimalDetail> detail(int animalId, {CancelToken? cancelToken}) async {
    if (animalId <= 0) throw ArgumentError('A server animal ID is required.');
    if (!canRead) throw const AnimalAuthenticationRequired();
    final response = await client.request<AnimalDetailDto>(
      '/api/v1/animals/$animalId',
      cancelToken: cancelToken,
      decodeData: AnimalDetailDto.fromJson,
    );
    final value = response.data?.toDomain();
    if (value == null || value.id != animalId) {
      throw const ApiException(ApiFailureKind.invalidResponse);
    }
    return value;
  }

  @override
  Future<List<AnimalSummary>> load({CancelToken? cancelToken}) async {
    if (!isAuthenticated()) throw const AnimalAuthenticationRequired();
    final response = await client.request<AnimalListResponse>(
      '/api/v1/animals',
      cancelToken: cancelToken,
      decodeData: AnimalListResponse.fromJson,
    );
    if (response.data == null) {
      throw const ApiException(ApiFailureKind.invalidResponse);
    }
    return response.data!.animals;
  }

  @override
  Future<AnimalCreateResponse> create(
    AnimalCreateRequest request, {
    CancelToken? cancelToken,
  }) async {
    if (!canCreate) throw const AnimalAuthenticationRequired();
    final response = await client.request<AnimalCreateResponse>(
      '/api/v1/animals',
      method: 'POST',
      data: request.toJson(),
      cancelToken: cancelToken,
      decodeData: AnimalCreateResponse.fromJson,
    );
    if (response.data == null) {
      throw const ApiException(ApiFailureKind.invalidResponse);
    }
    return response.data!;
  }
}
