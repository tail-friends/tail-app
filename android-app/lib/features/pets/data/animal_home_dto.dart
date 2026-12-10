import '../domain/animal_detail.dart';
import '../domain/animal_home_selection.dart';

final class AnimalHomeRequest {
  AnimalHomeRequest.builtIn(AnimalHome home)
    : selection = AnimalHomeSelection.builtIn(home);
  AnimalHomeRequest.photo(int enclosureId)
    : selection = AnimalHomeSelection.photo(enclosureId);
  const AnimalHomeRequest.selection(this.selection);
  final AnimalHomeSelection selection;
  Map<String, Object?> toJson() => selection.home != null
      ? {'home': selection.home!.name}
      : {'enclosureId': selection.enclosureId};
}

final class AnimalHomeResponse {
  AnimalHomeResponse.fromJson(Object? data) {
    if (data is! Map<String, dynamic>) {
      throw const FormatException('Invalid home response.');
    }
    final home = data['home'], id = data['enclosureId'];
    if (home is String && id == null) {
      final values = AnimalHome.values.where((v) => v.name == home);
      if (values.isEmpty) throw const FormatException('Unknown home.');
      selection = AnimalHomeSelection.builtIn(values.single);
    } else if (home == null && id is int && id > 0) {
      selection = AnimalHomeSelection.photo(id);
    } else {
      throw const FormatException('Expected exactly one home selection.');
    }
  }
  late final AnimalHomeSelection selection;
}
