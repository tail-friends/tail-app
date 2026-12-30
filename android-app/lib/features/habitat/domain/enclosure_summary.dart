import '../../pets/domain/animal_detail.dart';
import '../../pets/domain/animal_home_selection.dart';

enum EnclosureBackgroundType { builtIn, photo }

/// Server-owned enclosure identity. A photo ID is never an enclosure ID.
final class EnclosureSummary {
  const EnclosureSummary({
    required this.id,
    required this.type,
    required this.decorationCount,
    this.theme,
    this.photoId,
    this.floorColor,
    this.wallColor,
  });
  final int id, decorationCount;
  final EnclosureBackgroundType type;
  final AnimalHome? theme;
  final int? photoId;
  final String? floorColor, wallColor;
  bool get isPhoto => type == EnclosureBackgroundType.photo;
  String get label =>
      isPhoto ? '사진 사육장 #$id' : AnimalHomeSelection.builtIn(theme!).label;
  AnimalHomeSelection get selection => isPhoto
      ? AnimalHomeSelection.photo(id)
      : AnimalHomeSelection.builtIn(theme!);
}
