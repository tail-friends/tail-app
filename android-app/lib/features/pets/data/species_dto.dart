import '../domain/species.dart';

final class SpeciesDto {
  SpeciesDto.fromJson(Map<String, dynamic> json)
    : id = _positiveId(json['id']),
      name = _requiredString(json['name']),
      shape = _requiredString(json['shape']),
      category = _requiredString(json['category']),
      spiky = _optional<bool>(json['spiky']),
      feedIntervalDays = _optional<int>(json['feedIntervalDays']),
      shedIntervalDays = _optional<int>(json['shedIntervalDays']),
      defaultHome = _optional<String>(json['defaultHome']),
      englishName = _optional<String>(json['englishName']),
      scientificName = _optional<String>(json['scientificName']),
      aliases = _aliases(json['aliases']),
      envRange = _environment(json['envRange']);

  final int id;
  final String name, shape, category;
  final bool? spiky;
  final int? feedIntervalDays, shedIntervalDays;
  final String? defaultHome, englishName, scientificName;
  final List<String> aliases;
  final Map<String, Map<String, num?>?>? envRange;

  Species toDomain() => Species(
    id: id,
    name: name,
    shape: shape,
    category: category,
    aliases: aliases,
    englishName: englishName,
    scientificName: scientificName,
  );

  static int _positiveId(Object? value) {
    if (value is! int || value <= 0) {
      throw const FormatException('Invalid species ID.');
    }
    return value;
  }

  static String _requiredString(Object? value) {
    if (value is! String || value.trim().isEmpty) {
      throw const FormatException('Invalid species text.');
    }
    return value;
  }

  static T? _optional<T>(Object? value) {
    if (value == null) return null;
    if (value is! T) throw const FormatException('Invalid species field type.');
    return value as T;
  }

  static List<String> _aliases(Object? value) {
    if (value == null) return const [];
    if (value is! List || value.any((item) => item is! String)) {
      throw const FormatException('Invalid aliases.');
    }
    return List<String>.unmodifiable(value.cast<String>());
  }

  static Map<String, Map<String, num?>?>? _environment(Object? value) {
    if (value == null) return null;
    if (value is! Map<String, dynamic>) {
      throw const FormatException('Invalid environment ranges.');
    }
    final result = <String, Map<String, num?>?>{};
    for (final key in ['hot', 'cool', 'humidity']) {
      final range = value[key];
      if (range == null) {
        result[key] = null;
        continue;
      }
      if (range is! Map<String, dynamic>) {
        throw const FormatException('Invalid range.');
      }
      result[key] = Map.unmodifiable({
        'min': _optional<num>(range['min']),
        'max': _optional<num>(range['max']),
      });
    }
    return Map.unmodifiable(result);
  }
}
