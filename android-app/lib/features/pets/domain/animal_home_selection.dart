import 'animal_detail.dart';

/// An observed setting, never a guessed enclosure ID or default Figma example.
final class AnimalHomeSelection {
  const AnimalHomeSelection.builtIn(AnimalHome value)
    : home = value,
      enclosureId = null;
  AnimalHomeSelection.photo(int id) : home = null, enclosureId = id {
    if (id <= 0) throw ArgumentError('A server enclosure ID is required.');
  }
  final AnimalHome? home;
  final int? enclosureId;
  static AnimalHomeSelection? fromDetail(AnimalDetail value) {
    final c = value.character;
    if (c == null) return null;
    if (c.enclosureId != null) return AnimalHomeSelection.photo(c.enclosureId!);
    return c.home == null ? null : AnimalHomeSelection.builtIn(c.home!);
  }

  String get label => switch (home) {
    AnimalHome.desert => '사막',
    AnimalHome.forest => '열대우림',
    AnimalHome.rock => '바위 협곡',
    AnimalHome.pond => '물가',
    AnimalHome.night => '달밤',
    null => '사진 사육장 #$enclosureId',
  };
  @override
  bool operator ==(Object other) =>
      other is AnimalHomeSelection &&
      other.home == home &&
      other.enclosureId == enclosureId;
  @override
  int get hashCode => Object.hash(home, enclosureId);
}
