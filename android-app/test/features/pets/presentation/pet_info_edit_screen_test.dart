import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tail_friends/core/design_system/design_system.dart';
import 'package:tail_friends/features/pets/presentation/pet_info_edit_screen.dart';
import 'package:tail_friends/features/pets/presentation/pet_species_picker_sheet.dart';
import 'package:tail_friends/features/pets/presentation/pet_hatching_date_sheet.dart';
import 'package:tail_friends/pet_info_edit_preview.dart';

Finder field(String label) => find.descendant(
  of: find.byKey(ValueKey('edit_$label')),
  matching: find.byType(TextFormField),
);
Future<void> host(
  WidgetTester t, {
  Size size = const Size(390, 844),
  double scale = 1,
}) async {
  t.view.physicalSize = size;
  t.view.devicePixelRatio = 1;
  addTearDown(t.view.resetPhysicalSize);
  addTearDown(t.view.resetDevicePixelRatio);
  await t.pumpWidget(
    MaterialApp(
      theme: AppTheme.mist,
      builder: (c, child) => MediaQuery(
        data: MediaQuery.of(c).copyWith(textScaler: TextScaler.linear(scale)),
        child: child!,
      ),
      home: const PetInfoEditScreen.preview(),
    ),
  );
  await t.pumpAndSettle();
}

Future<void> tapVisible(WidgetTester t, Finder f) async {
  await t.ensureVisible(f);
  await t.pumpAndSettle();
  await t.tap(f);
  await t.pumpAndSettle();
}

void main() {
  testWidgets('원본 390×1159에서 저장 버튼이 첫 프레임에 온전히 보인다', (t) async {
    await host(t, size: const Size(390, 1159));
    expect(
      t.getBottomLeft(find.byKey(const ValueKey('save'))).dy,
      lessThanOrEqualTo(1149),
    );
  });
  testWidgets('편집 가능한 성별 선택은 최소 44px 터치 영역을 확보한다', (t) async {
    await host(t);
    for (final label in ['수컷', '암컷', '미구분']) {
      final target = find
          .ancestor(of: find.text(label), matching: find.byType(InkWell))
          .first;
      expect(t.getSize(target).height, greaterThanOrEqualTo(44));
    }
  });
  testWidgets('예시 정보 편집과 카운터를 표시하고 실제 저장하지 않는다', (t) async {
    await host(t);
    expect(find.text('정보 수정'), findsOneWidget);
    expect(find.text('게코 · 점박이'), findsOneWidget);
    await t.enterText(field('이름'), '새 이름');
    await t.pump();
    expect(find.text('4/30'), findsOneWidget);
    await tapVisible(t, find.text('암컷'));
    await t.ensureVisible(field('메모'));
    await t.enterText(field('메모'), '새 메모');
    await t.pump();
    t.testTextInput.hide();
    await t.pumpAndSettle();
    await tapVisible(t, find.byKey(const ValueKey('save')));
    expect(find.text('UI 미리보기입니다. 실제 개체 정보는 저장되지 않았습니다.'), findsOneWidget);
    expect(t.widget<TextFormField>(field('이름')).controller!.text, '새 이름');
  });
  testWidgets('종과 날짜 선택 취소에도 폼을 보존한다', (t) async {
    await host(t);
    await t.enterText(field('이름'), '유지');
    t.testTextInput.hide();
    await t.pumpAndSettle();
    await tapVisible(t, find.byKey(const ValueKey('edit_종')));
    expect(find.byType(PetSpeciesPickerSheet), findsOneWidget);
    await t.binding.handlePopRoute();
    await t.pumpAndSettle();
    await tapVisible(t, find.byKey(const ValueKey('edit_해칭일')));
    expect(find.byType(PetHatchingDateSheet), findsOneWidget);
    await t.binding.handlePopRoute();
    await t.pumpAndSettle();
    expect(t.widget<TextFormField>(field('이름')).controller!.text, '유지');
  });
  testWidgets('삭제 확인을 재사용하되 삭제하지 않는다', (t) async {
    await host(t);
    expect(find.byKey(const ValueKey('confirmation')), findsNothing);
    await tapVisible(t, find.byKey(const ValueKey('pet_info_delete')));
    expect(find.byKey(const ValueKey('confirmation')), findsOneWidget);
  });
  testWidgets('독립 미리보기 안내 및 뒤로가기를 유지한다', (t) async {
    await t.pumpWidget(
      MaterialApp(theme: AppTheme.mist, home: const PetInfoEditPreviewHost()),
    );
    await t.pumpAndSettle();
    expect(find.text('디자인 미리보기'), findsOneWidget);
    await t.tap(find.text('미리보기 열기'));
    await t.pumpAndSettle();
    await t.tap(find.byKey(const ValueKey('back')));
    await t.pumpAndSettle();
    expect(find.byType(PetInfoEditScreen), findsNothing);
  });
  for (final size in [
    const Size(390, 844),
    const Size(360, 800),
    const Size(320, 640),
  ]) {
    for (final scale in [1.0, 1.5, 2.0]) {
      testWidgets('스크롤과 overflow $size × $scale', (t) async {
        await host(t, size: size, scale: scale);
        await t.ensureVisible(field('메모'));
        await t.pumpAndSettle();
        expect(t.takeException(), isNull);
      });
    }
  }
}
