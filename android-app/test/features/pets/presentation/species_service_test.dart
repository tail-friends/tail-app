import 'dart:async';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tail_friends/core/design_system/design_system.dart';
import 'package:tail_friends/features/pets/data/species_repository.dart';
import 'package:tail_friends/features/pets/domain/species.dart';
import 'package:tail_friends/features/pets/presentation/pet_species_picker_sheet.dart';
import 'package:tail_friends/features/pets/presentation/pet_registration_screen.dart';

const examples = [
  Species(
    id: 37,
    name: '합성 도마뱀',
    shape: 'gecko',
    category: 'reptile',
    aliases: ['별칭'],
  ),
  Species(id: 92, name: '합성 뱀', shape: 'snake', category: 'reptile'),
];

class RepositoryStub implements SpeciesRepository {
  int calls = 0;
  bool fail = false;
  List<Species> items = examples;
  Completer<List<Species>>? pending;
  CancelToken? token;
  @override
  Future<List<Species>> load({CancelToken? cancelToken}) async {
    calls++;
    token = cancelToken;
    if (fail) throw StateError('synthetic failure');
    return pending == null ? items : pending!.future;
  }
}

void main() {
  Future<void> open(
    WidgetTester tester,
    RepositoryStub repo,
    ValueChanged<SpeciesSelection?> result,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.mist,
        home: Builder(
          builder: (context) => Scaffold(
            body: TextButton(
              onPressed: () async => result(
                await showServiceSpeciesPicker(
                  context: context,
                  repository: repo,
                ),
              ),
              child: const Text('open'),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('open'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
  }

  Future<void> confirm(WidgetTester tester) async {
    final button = find.byKey(const ValueKey('pet_species_confirm_button'));
    await tester.ensureVisible(button);
    await tester.tap(button);
    await tester.pumpAndSettle();
  }

  testWidgets(
    'selects original server ID, searches aliases and filters shape locally',
    (tester) async {
      final repo = RepositoryStub();
      SpeciesSelection? selected;
      await open(tester, repo, (result) => selected = result);
      await tester.pumpAndSettle();
      await tester.enterText(
        find.byKey(const ValueKey('pet_species_search_field')),
        '별칭',
      );
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('pet_species_option_합성 도마뱀')));
      await tester.pumpAndSettle();
      await confirm(tester);
      expect(selected?.serverId, 37);
      expect(selected?.isCustom, isFalse);
      expect(repo.calls, 1);
    },
  );
  testWidgets('snake tab returns the server snake without another HTTP call', (
    tester,
  ) async {
    final repo = RepositoryStub();
    SpeciesSelection? selected;
    await open(tester, repo, (result) => selected = result);
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('pet_species_category_snake')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('pet_species_option_합성 뱀')));
    await tester.pumpAndSettle();
    await confirm(tester);
    expect(selected?.serverId, 92);
    expect(repo.calls, 1);
  });
  testWidgets('custom input has no fabricated server ID', (tester) async {
    SpeciesSelection? selected;
    await open(tester, RepositoryStub(), (result) => selected = result);
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byKey(const ValueKey('pet_species_search_field')),
      '새로운 직접 입력',
    );
    await tester.pumpAndSettle();
    await confirm(tester);
    expect(selected?.name, '새로운 직접 입력');
    expect(selected?.serverId, isNull);
    expect(selected?.isCustom, isTrue);
  });
  testWidgets('loading is real pending work and closing cancels it', (
    tester,
  ) async {
    final repo = RepositoryStub()..pending = Completer<List<Species>>();
    await open(tester, repo, (_) {});
    expect(find.byKey(const ValueKey('species_loading')), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('pet_species_picker_close')));
    await tester.pumpAndSettle();
    expect(repo.token?.isCancelled, isTrue);
    repo.pending!.complete(examples);
    await tester.pump();
    expect(tester.takeException(), isNull);
  });
  testWidgets('failure has retry and never displays Preview fallback items', (
    tester,
  ) async {
    final repo = RepositoryStub()..fail = true;
    await open(tester, repo, (_) {});
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('species_error')), findsOneWidget);
    expect(find.text('레오파드 게코'), findsNothing);
    repo.fail = false;
    await tester.tap(find.byKey(const ValueKey('species_retry')));
    await tester.pumpAndSettle();
    expect(find.text('합성 도마뱀'), findsOneWidget);
    expect(repo.calls, 2);
  });
  testWidgets('empty data is explicit and still supports custom text', (
    tester,
  ) async {
    await open(tester, RepositoryStub()..items = [], (_) {});
    await tester.pumpAndSettle();
    expect(find.textContaining('선택할 종이 없어요'), findsOneWidget);
  });
  testWidgets(
    'registration receives typed selection and cancel preserves form inputs',
    (tester) async {
      SpeciesSelection? selected;
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.mist,
          home: PetRegistrationScreen(
            speciesRepository: RepositoryStub(),
            onSpeciesSelected: (value) => selected = value,
          ),
        ),
      );
      await tester.enterText(find.byType(TextField).first, '보존할 이름');
      final field = find.byKey(const ValueKey('pet_species_field'));
      await tester.ensureVisible(field);
      await tester.tap(
        find.descendant(of: field, matching: find.byType(InkWell)),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('pet_species_option_합성 도마뱀')));
      await tester.pumpAndSettle();
      await confirm(tester);
      expect(selected?.serverId, 37);
      expect(find.text('보존할 이름'), findsOneWidget);
      await tester.tap(
        find.descendant(of: field, matching: find.byType(InkWell)),
      );
      await tester.pumpAndSettle();
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(selected?.serverId, 37);
      expect(find.text('합성 도마뱀'), findsOneWidget);
    },
  );
  for (final size in [
    const Size(390, 844),
    const Size(360, 800),
    const Size(320, 640),
  ]) {
    for (final scale in [1.0, 1.5, 2.0]) {
      testWidgets('service layout $size scale $scale', (tester) async {
        tester.view.physicalSize = size;
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);
        await tester.pumpWidget(
          MaterialApp(
            theme: AppTheme.mist,
            home: MediaQuery(
              data: MediaQueryData(
                size: size,
                textScaler: TextScaler.linear(scale),
              ),
              child: Scaffold(
                body: PetSpeciesPickerSheet.service(
                  repository: RepositoryStub(),
                ),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();
        expect(find.text('합성 도마뱀'), findsOneWidget);
        expect(tester.takeException(), isNull);
      });
    }
  }
}
