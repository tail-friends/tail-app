import 'dart:convert';
import 'dart:io';
import 'package:flutter_test/flutter_test.dart';
import 'package:tail_friends/features/pets/data/species_dto.dart';
import 'package:tail_friends/features/pets/domain/species.dart';

void main() {
  test('captured public development response matches DTO and identities', () {
    final json =
        jsonDecode(
              File(
                'test/fixtures/species/development-species-20261208.json',
              ).readAsStringSync(),
            )
            as Map<String, dynamic>;
    expect(json['success'], isTrue);
    expect(json['error'], isNull);
    final rows = (json['data'] as Map<String, dynamic>)['species'] as List;
    final dtos = rows
        .map((row) => SpeciesDto.fromJson(row as Map<String, dynamic>))
        .toList();
    expect(dtos.length, 10);
    expect(dtos.map((dto) => dto.id).toSet().length, 10);
    expect(dtos.where((dto) => dto.scientificName == null), isNotEmpty);
    expect(dtos.every((dto) => dto.shedIntervalDays == null), isTrue);
    expect(dtos.first.envRange!['hot']!['min'], 34.0);
    expect(dtos.last.envRange!['hot'], isNull);
    final species = dtos.map((dto) => dto.toDomain()).toList();
    expect(species.where((s) => s.group == SpeciesGroup.lizard).length, 5);
    expect(species.where((s) => s.group == SpeciesGroup.snake).length, 4);
    expect(species.where((s) => s.group == SpeciesGroup.turtle).length, 1);
    expect(species.singleWhere((s) => s.matches('python')).id, 6);
    final selected = SpeciesSelection.server(
      species.singleWhere((s) => s.id == 6),
    );
    expect(selected.name, '볼 파이톤');
    expect(selected.serverId, 6);
  });
}
