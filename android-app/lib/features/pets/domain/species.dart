enum SpeciesGroup { lizard, snake, turtle, other }

final class Species {
  const Species({
    required this.id,
    required this.name,
    required this.shape,
    required this.category,
    this.aliases = const [],
    this.englishName,
    this.scientificName,
  });
  final int id;
  final String name;
  final String shape;
  final String category;
  final List<String> aliases;
  final String? englishName;
  final String? scientificName;

  // Backend Category currently means REPTILE, not the four picker tabs.
  SpeciesGroup get group => switch (shape.toLowerCase()) {
    'gecko' || 'lizard' => SpeciesGroup.lizard,
    'snake' => SpeciesGroup.snake,
    'turtle' => SpeciesGroup.turtle,
    _ => SpeciesGroup.other,
  };
  bool matches(String query) => [
    name,
    ...aliases,
    englishName ?? '',
    scientificName ?? '',
  ].any((value) => value.toLowerCase().contains(query.trim().toLowerCase()));
}

/// Custom text never receives a generated or guessed server ID.
final class SpeciesSelection {
  SpeciesSelection.server(Species species)
    : serverId = species.id,
      name = species.name;
  SpeciesSelection.custom(String text) : serverId = null, name = text.trim() {
    if (name.isEmpty || name.length > 40) {
      throw ArgumentError('Invalid custom species name.');
    }
  }
  final int? serverId;
  final String name;
  bool get isCustom => serverId == null;
}
