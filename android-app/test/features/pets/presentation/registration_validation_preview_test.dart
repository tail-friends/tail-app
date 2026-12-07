import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tail_friends/core/design_system/design_system.dart';
import 'package:tail_friends/features/pets/presentation/pet_registration_screen.dart';
import 'package:tail_friends/registration_validation_preview.dart';

Finder field(String key) => find.descendant(
  of: find.byKey(ValueKey(key)),
  matching: find.byType(TextFormField),
);
AppButton save(WidgetTester t) => t.widget<AppButton>(
  find.byKey(const ValueKey('pet_registration_save_button')),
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
      home: const PetRegistrationScreen.validationPreview(),
    ),
  );
  await t.pumpAndSettle();
}

void main() {
  testWidgets('시안 필수 표시와 하단 24px 및 비활성 농도를 유지한다', (t) async {
    await host(t, size: const Size(390, 1014));
    for (final element in find.text('필수').evaluate()) {
      expect((element.widget as Text).style!.color, const Color(0xFF2B2A26));
    }
    final button = find.byKey(const ValueKey('pet_registration_save_button'));
    expect(t.getBottomLeft(button).dy, closeTo(990, 0.01));
    final opacity = find
        .ancestor(of: button, matching: find.byType(Opacity))
        .first;
    expect(t.widget<Opacity>(opacity).opacity, 0.75);
  });
  testWidgets('시안 초기 오류, 예시 값과 비활성 저장을 표시한다', (t) async {
    await host(t);
    expect(find.text('레오파드 게코'), findsOneWidget);
    expect(find.text('0/30'), findsOneWidget);
    expect(save(t).onPressed, isNull);
    await t.ensureVisible(field('pet_feeding_cycle_field'));
    expect(find.text('75'), findsOneWidget);
    expect(find.text('1~60일 사이로 입력해 주세요'), findsOneWidget);
  });
  testWidgets('이름과 1~60 범위를 로컬 검증하고 실제 저장하지 않는다', (t) async {
    await host(t);
    await t.enterText(field('pet_name_field'), '친구');
    for (final value in ['0', '61', '75', '']) {
      await t.ensureVisible(field('pet_feeding_cycle_field'));
      await t.enterText(field('pet_feeding_cycle_field'), value);
      await t.pump();
      expect(save(t).onPressed, isNull);
    }
    for (final value in ['1', '60']) {
      await t.enterText(field('pet_feeding_cycle_field'), value);
      await t.pump();
      expect(save(t).onPressed, isNotNull);
    }
    t.testTextInput.hide();
    await t.pumpAndSettle();
    await t.tap(find.byKey(const ValueKey('pet_registration_save_button')));
    await t.pumpAndSettle();
    expect(find.text('UI 미리보기입니다. 실제 개체는 등록되지 않았습니다.'), findsOneWidget);
    expect(find.text('친구'), findsOneWidget);
  });
  testWidgets('독립 진입 전 안내와 뒤로가기를 제공한다', (t) async {
    await t.pumpWidget(
      MaterialApp(
        theme: AppTheme.mist,
        home: const RegistrationValidationPreviewHost(),
      ),
    );
    await t.pumpAndSettle();
    expect(find.text('디자인 미리보기'), findsOneWidget);
    await t.tap(find.text('미리보기 열기'));
    await t.pumpAndSettle();
    await t.tap(find.byKey(const ValueKey('pet_registration_back_button')));
    await t.pumpAndSettle();
    expect(find.byType(PetRegistrationScreen), findsNothing);
  });
  for (final size in [
    const Size(390, 844),
    const Size(360, 800),
    const Size(320, 640),
  ]) {
    for (final scale in [1.0, 1.5, 2.0]) {
      testWidgets('스크롤 및 overflow $size × $scale', (t) async {
        await host(t, size: size, scale: scale);
        await t.ensureVisible(field('pet_memo_field'));
        await t.pumpAndSettle();
        expect(t.takeException(), isNull);
        expect(find.text('온순함, 손에 잘 올라옴'), findsOneWidget);
      });
    }
  }
}
