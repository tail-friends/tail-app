import 'package:dio/dio.dart';
import '../../../core/network/api_client.dart';
import '../../../core/network/api_exception.dart';
import '../domain/species.dart';
import 'species_dto.dart';

abstract interface class SpeciesRepository {
  Future<List<Species>> load({CancelToken? cancelToken});
}

final class ApiSpeciesRepository implements SpeciesRepository {
  ApiSpeciesRepository(this.client);
  final ApiClient client;
  @override
  Future<List<Species>> load({CancelToken? cancelToken}) async {
    final response = await client.request<List<Species>>(
      '/api/v1/species',
      cancelToken: cancelToken,
      decodeData: (data) {
        if (data is! Map<String, dynamic> || data['species'] is! List) {
          throw const FormatException('Invalid species list.');
        }
        final ids = <int>{};
        return List<Species>.unmodifiable(
          (data['species'] as List).map((item) {
            if (item is! Map<String, dynamic>) {
              throw const FormatException('Invalid species item.');
            }
            final dto = SpeciesDto.fromJson(item);
            if (!ids.add(dto.id)) {
              throw const FormatException('Duplicate species IDs.');
            }
            return dto.toDomain();
          }),
        );
      },
    );
    final items = response.data;
    if (items == null) throw const ApiException(ApiFailureKind.invalidResponse);
    return items;
  }
}
