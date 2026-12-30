import '../domain/animal_detail.dart';
import '../domain/species.dart';

/// AnimalUpdateRequest: null/omitted means keep. Empty morph/memo means clear.
/// No field can be cleared using JSON null under the current server contract.
final class AnimalUpdateRequest {
  AnimalUpdateRequest({
    String? name,
    SpeciesSelection? species,
    String? morph,
    AnimalSex? sex,
    DateTime? hatchDate,
    int? feedIntervalDays,
    String? memo,
    DateTime? now,
  }) {
    final today = (now ?? DateTime.now()).toUtc().add(const Duration(hours: 9));
    if ((name != null && (name.trim().isEmpty || name.length > 30)) ||
        (morph?.length ?? 0) > 40 ||
        (memo?.length ?? 0) > 300 ||
        (feedIntervalDays != null &&
            (feedIntervalDays < 1 || feedIntervalDays > 60)) ||
        (species != null &&
            (species.name.trim().isEmpty ||
                (species.isCustom && species.name.length > 40) ||
                (species.serverId != null && species.serverId! <= 0)))) {
      throw ArgumentError('Invalid animal update fields.');
    }
    if (hatchDate != null &&
        DateTime.utc(
          hatchDate.year,
          hatchDate.month,
          hatchDate.day,
        ).isAfter(DateTime.utc(today.year, today.month, today.day))) {
      throw ArgumentError('Hatch date cannot be after today in Korea.');
    }
    _json = Map.unmodifiable({
      if (name != null) 'name': name.trim(),
      if (species?.serverId != null) 'speciesId': species!.serverId,
      if (species?.isCustom == true) 'speciesName': species!.name,
      'morph': ?morph,
      if (sex != null) 'sex': sex.name.toUpperCase(),
      if (hatchDate != null)
        'hatchDate':
            '${hatchDate.year.toString().padLeft(4, '0')}-'
            '${hatchDate.month.toString().padLeft(2, '0')}-'
            '${hatchDate.day.toString().padLeft(2, '0')}',
      'feedIntervalDays': ?feedIntervalDays,
      'memo': ?memo,
    });
  }
  late final Map<String, Object?> _json;
  bool get isEmpty => _json.isEmpty;
  Map<String, Object?> toJson() => Map.of(_json);

  /// A species selection is explicit: never infer its ID from display text.
  factory AnimalUpdateRequest.changes({
    required AnimalDetail original,
    required String name,
    required String morph,
    required String memo,
    required int feedIntervalDays,
    SpeciesSelection? species,
    AnimalSex? sex,
    DateTime? hatchDate,
    DateTime? now,
  }) => AnimalUpdateRequest(
    name: name.trim() == original.name ? null : name,
    morph: morph == (original.morph ?? '') ? null : morph,
    memo: memo == (original.memo ?? '') ? null : memo,
    feedIntervalDays: feedIntervalDays == original.feedIntervalDays
        ? null
        : feedIntervalDays,
    species: species,
    sex: sex == original.sex ? null : sex,
    hatchDate:
        hatchDate != null &&
            '${hatchDate.year.toString().padLeft(4, '0')}-'
                    '${hatchDate.month.toString().padLeft(2, '0')}-'
                    '${hatchDate.day.toString().padLeft(2, '0')}' !=
                original.hatchDate
        ? hatchDate
        : null,
    now: now,
  );
}
