import '../domain/animal_detail.dart';

String coolingDate(String value) {
  final parsed = DateTime.tryParse(value);
  if (!RegExp(r'^\d{4}-\d{2}-\d{2}$').hasMatch(value) ||
      parsed == null ||
      parsed.toIso8601String().substring(0, 10) != value) {
    throw const FormatException('Invalid cooling date.');
  }
  return value;
}

final class AnimalCoolingRequest {
  AnimalCoolingRequest({this.startDate, this.endDate}) {
    if (startDate != null) coolingDate(startDate!);
    if (endDate != null) coolingDate(endDate!);
    if ((startDate == null && endDate != null) ||
        (endDate != null && endDate!.compareTo(startDate!) < 0)) {
      throw ArgumentError('Invalid cooling period.');
    }
  }
  final String? startDate, endDate;
  Map<String, Object?> toJson() => {'startDate': startDate, 'endDate': endDate};
}

final class AnimalCoolingResponse {
  AnimalCoolingResponse.fromJson(Object? data) {
    if (data is! Map<String, dynamic> || !data.containsKey('cooling')) {
      throw const FormatException('Invalid cooling response.');
    }
    final value = data['cooling'];
    if (value == null) {
      cooling = null;
      return;
    }
    if (value is! Map<String, dynamic> ||
        value['startDate'] is! String ||
        (value['endDate'] != null && value['endDate'] is! String)) {
      throw const FormatException('Invalid cooling fields.');
    }
    final start = coolingDate(value['startDate'] as String);
    final end = value['endDate'] == null
        ? null
        : coolingDate(value['endDate'] as String);
    if (end != null && end.compareTo(start) < 0) {
      throw const FormatException('Invalid cooling interval.');
    }
    cooling = AnimalCooling(startDate: start, endDate: end);
  }
  late final AnimalCooling? cooling;
}
