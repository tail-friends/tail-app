import '../../pets/domain/animal_detail.dart';
import '../domain/enclosure_summary.dart';

final class EnclosureListResponse {
  EnclosureListResponse.fromJson(Object? value) {
    if (value is! Map<String, dynamic> || value['enclosures'] is! List) {
      throw const FormatException('Invalid enclosure list.');
    }
    final ids = <int>{};
    enclosures = List.unmodifiable([
      for (final item in value['enclosures'] as List) _decode(item, ids),
    ]);
  }
  late final List<EnclosureSummary> enclosures;

  static EnclosureSummary _decode(Object? value, Set<int> ids) {
    if (value is! Map<String, dynamic>) {
      throw const FormatException('Invalid enclosure.');
    }
    final id = value['id'], background = value['background'];
    final count = value['decorationCount'];
    if (id is! int ||
        id <= 0 ||
        !ids.add(id) ||
        count is! int ||
        count < 0 ||
        background is! Map<String, dynamic>) {
      throw const FormatException('Invalid enclosure fields.');
    }
    switch (background['type']) {
      case 'BUILT_IN':
        final theme = AnimalHome.values
            .where((home) => home.name == background['theme'])
            .firstOrNull;
        if (theme == null) throw const FormatException('Unknown theme.');
        return EnclosureSummary(
          id: id,
          type: EnclosureBackgroundType.builtIn,
          decorationCount: count,
          theme: theme,
        );
      case 'PHOTO':
        final photoId = background['photoId'];
        if (photoId != null && (photoId is! int || photoId <= 0)) {
          throw const FormatException('Invalid photo ID.');
        }
        return EnclosureSummary(
          id: id,
          type: EnclosureBackgroundType.photo,
          decorationCount: count,
          photoId: photoId as int?,
          floorColor: _color(background['floorColor']),
          wallColor: _color(background['wallColor']),
        );
      default:
        throw const FormatException('Unknown enclosure background.');
    }
  }

  static String? _color(Object? value) {
    if (value == null) return null;
    if (value is! String || !RegExp(r'^#[0-9A-Fa-f]{6}$').hasMatch(value)) {
      throw const FormatException('Invalid background color.');
    }
    return value;
  }
}
