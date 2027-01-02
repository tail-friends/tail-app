import 'package:dio/dio.dart';
import '../../../core/network/api_client.dart';
import '../../../core/network/api_exception.dart';

class WeightMeasurement {
  const WeightMeasurement(this.date, this.value);
  final DateTime date;
  final double value;
}

class WeightRepository {
  WeightRepository(this.client, {required this.isAuthenticated});
  final ApiClient client;
  final bool Function() isAuthenticated;

  Future<List<WeightMeasurement>> load(
    int animalId, {
    DateTime? from,
    DateTime? to,
    CancelToken? cancelToken,
  }) async {
    if (animalId <= 0 || from != null && to != null && from.isAfter(to)) {
      throw ArgumentError('Invalid weight query.');
    }
    if (!isAuthenticated()) {
      throw const ApiException(ApiFailureKind.authenticationRequired);
    }
    final response = await client.request<List<WeightMeasurement>>(
      '/api/v1/animals/$animalId/weights',
      queryParameters: {
        if (from != null) 'from': _date(from),
        if (to != null) 'to': _date(to),
      },
      cancelToken: cancelToken,
      decodeData: parse,
    );
    if (!isAuthenticated()) {
      throw const ApiException(ApiFailureKind.sessionExpired);
    }
    return response.data ??
        (throw const ApiException(ApiFailureKind.invalidResponse));
  }

  static String _date(DateTime date) =>
      '${date.year.toString().padLeft(4, '0')}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';

  static List<WeightMeasurement> parse(Object? json) {
    if (json is! Map || json['points'] is! List) {
      throw const FormatException('Invalid weight graph.');
    }
    final result = <WeightMeasurement>[];
    for (final point in json['points'] as List) {
      if (point is! Map || point['date'] is! String || point['value'] is! num) {
        throw const FormatException('Invalid weight point.');
      }
      final date = DateTime.tryParse(point['date'] as String);
      final value = (point['value'] as num).toDouble();
      if (date == null ||
          _date(date) != point['date'] ||
          !value.isFinite ||
          value < 0) {
        throw const FormatException('Invalid weight point.');
      }
      if (result.isNotEmpty && date.isBefore(result.last.date)) {
        throw const FormatException('Unordered weight graph.');
      }
      result.add(WeightMeasurement(date, value));
    }
    return List.unmodifiable(result);
  }
}
