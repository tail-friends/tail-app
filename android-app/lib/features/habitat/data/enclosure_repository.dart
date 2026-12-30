import 'package:dio/dio.dart';
import '../../../core/network/api_client.dart';
import '../../../core/network/api_exception.dart';
import '../domain/enclosure_summary.dart';
import 'enclosure_list_dto.dart';

class EnclosureAuthenticationRequired implements Exception {
  const EnclosureAuthenticationRequired();
}

abstract interface class EnclosureRepository {
  bool get canRead;
  Future<List<EnclosureSummary>> load({CancelToken? cancelToken});
}

final class ApiEnclosureRepository implements EnclosureRepository {
  const ApiEnclosureRepository(this.client, {required this.isAuthenticated});
  final ApiClient client;
  final bool Function() isAuthenticated;
  @override
  bool get canRead => isAuthenticated();
  @override
  Future<List<EnclosureSummary>> load({CancelToken? cancelToken}) async {
    // This GET may create missing built-in themes. Never probe anonymously.
    if (!canRead) throw const EnclosureAuthenticationRequired();
    final response = await client.request<EnclosureListResponse>(
      '/api/v1/enclosures',
      expectedStatusCode: 200,
      decodeData: EnclosureListResponse.fromJson,
      cancelToken: cancelToken,
    );
    if (response.data == null) {
      throw const ApiException(ApiFailureKind.invalidResponse);
    }
    return response.data!.enclosures;
  }
}
