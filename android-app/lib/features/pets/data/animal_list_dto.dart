import '../domain/animal_summary.dart';

final class AnimalSummaryDto {
  AnimalSummaryDto.fromJson(Object? value) {
    if (value is! Map<String, dynamic>) {
      throw const FormatException('Invalid animal.');
    }
    final id = value['id'], name = value['name'], species = value['species'];
    final morph = value['morph'],
        alerts = value['alertCount'],
        feed = value['feed'];
    if (id is! int ||
        id <= 0 ||
        name is! String ||
        name.trim().isEmpty ||
        species is! String ||
        species.trim().isEmpty ||
        (morph != null && morph is! String) ||
        alerts is! int ||
        alerts < 0 ||
        feed is! Map<String, dynamic>) {
      throw const FormatException('Invalid animal fields.');
    }
    final status = switch (feed['status']) {
      'NO_RECORD' => AnimalFeedStatus.noRecord,
      'UPCOMING' => AnimalFeedStatus.upcoming,
      'DUE' => AnimalFeedStatus.due,
      'OVERDUE' => AnimalFeedStatus.overdue,
      'COOLING' => AnimalFeedStatus.cooling,
      _ => throw const FormatException('Unknown feeding status.'),
    };
    final days = feed['daysLeft'];
    if (days != null && days is! int) {
      throw const FormatException('Invalid daysLeft.');
    }
    _animal = AnimalSummary(
      id: id,
      name: name,
      species: species,
      morph: morph as String?,
      alertCount: alerts,
      feed: AnimalFeed(
        status: status,
        lastDate: _date(feed['lastDate']),
        nextDate: _date(feed['nextDate']),
        daysLeft: days as int?,
      ),
    );
  }
  late final AnimalSummary _animal;
  AnimalSummary toDomain() => _animal;

  static String? _date(Object? value) {
    if (value == null) return null;
    if (value is! String || !RegExp(r'^\d{4}-\d{2}-\d{2}$').hasMatch(value)) {
      throw const FormatException('Invalid LocalDate.');
    }
    final date = DateTime.tryParse(value);
    if (date == null || date.toIso8601String().substring(0, 10) != value) {
      throw const FormatException('Invalid LocalDate.');
    }
    return value;
  }
}

final class AnimalListResponse {
  AnimalListResponse.fromJson(Object? value) {
    if (value is! Map<String, dynamic> || value['animals'] is! List) {
      throw const FormatException('Invalid animal list.');
    }
    final ids = <int>{};
    animals = List.unmodifiable(
      (value['animals'] as List).map((row) {
        final animal = AnimalSummaryDto.fromJson(row).toDomain();
        if (!ids.add(animal.id)) {
          throw const FormatException('Duplicate animal ID.');
        }
        return animal;
      }),
    );
  }
  late final List<AnimalSummary> animals;
}
