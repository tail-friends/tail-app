import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tail_friends/core/design_system/design_system.dart';
import 'package:tail_friends/core/network/app_api_scope.dart';
import 'package:tail_friends/features/home/presentation/home_screen.dart';
import 'package:tail_friends/features/pets/data/species_repository.dart';
import 'package:tail_friends/features/pets/domain/species.dart';
import 'package:tail_friends/features/pets/presentation/pet_registration_screen.dart';

class _Repository implements SpeciesRepository {
  int calls = 0;
  @override
  Future<List<Species>> load({CancelToken? cancelToken}) async {
    calls++;
    return const [
      Species(id: 6, name: '볼 파이톤', shape: 'snake', category: 'reptile'),
    ];
  }
}

void main() {
  testWidgets(
    'ordinary home registration inherits app repository across navigation',
    (tester) async {
      final repository = _Repository();
      await tester.pumpWidget(
        AppApiScope(
          speciesRepository: repository,
          child: MaterialApp(theme: AppTheme.mist, home: const HomeScreen()),
        ),
      );
      final register = find.byKey(
        const ValueKey('home_first_visit_register_button'),
      );
      await tester.ensureVisible(register);
      await tester.tap(register);
      await tester.pumpAndSettle();
      expect(find.byType(PetRegistrationScreen), findsOneWidget);
      expect(repository.calls, 0);
      final species = find.byKey(const ValueKey('pet_species_field'));
      await tester.ensureVisible(species);
      await tester.tap(
        find.descendant(of: species, matching: find.byType(InkWell)),
      );
      await tester.pumpAndSettle();
      expect(repository.calls, 1);
      await tester.tap(
        find.byKey(const ValueKey('pet_species_category_snake')),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('pet_species_option_볼 파이톤')));
      await tester.pumpAndSettle();
      final confirm = find.byKey(const ValueKey('pet_species_confirm_button'));
      await tester.ensureVisible(confirm);
      await tester.tap(confirm);
      await tester.pumpAndSettle();
      expect(find.text('볼 파이톤'), findsOneWidget);
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(find.byType(HomeScreen), findsOneWidget);
    },
  );

  testWidgets('explicit design preview does not consume app repository', (
    tester,
  ) async {
    final repository = _Repository();
    await tester.pumpWidget(
      AppApiScope(
        speciesRepository: repository,
        child: MaterialApp(
          theme: AppTheme.mist,
          home: const PetRegistrationScreen.preview(),
        ),
      ),
    );
    final field = find.byKey(const ValueKey('pet_species_field'));
    await tester.ensureVisible(field);
    await tester.tap(
      find.descendant(of: field, matching: find.byType(InkWell)),
    );
    await tester.pumpAndSettle();
    expect(repository.calls, 0);
    expect(find.text('레오파드 게코'), findsOneWidget);
  });
}
