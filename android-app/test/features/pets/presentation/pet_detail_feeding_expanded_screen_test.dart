import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tail_friends/core/design_system/design_system.dart';
import 'package:tail_friends/core/design_system/widgets/app_glass_surface.dart';
import 'package:tail_friends/features/pets/presentation/pet_detail_feeding_refusal_screen.dart';
import 'package:tail_friends/pet_detail_feeding_expanded_preview.dart'
    as preview;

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
      home: const PetDetailFeedingRefusalScreen.feedingExpandedPreview(),
    ),
  );
  await t.pumpAndSettle();
}

Future<void> tapVisible(WidgetTester t, String key) async {
  final f = find.byKey(ValueKey(key));
  await t.ensureVisible(f);
  await t.pumpAndSettle();
  await t.tap(f);
  await t.pumpAndSettle();
}

void main() {
  testWidgets('기존 급여 거부 폼의 Glass 표면을 유지한다', (t) async {
    await t.pumpWidget(
      MaterialApp(
        theme: AppTheme.mist,
        home: const PetDetailFeedingRefusalScreen.preview(),
      ),
    );
    await t.pumpAndSettle();
    final surface = find
        .ancestor(
          of: find.text('급여 기록'),
          matching: find.byType(AppGlassSurface),
        )
        .first;
    expect(
      t.widget<AppGlassSurface>(surface).gradient,
      AppColors.glassStrongGradient,
    );
  });
  testWidgets('급여 폼의 두 버튼은 시안 Jua 글꼴을 사용한다', (t) async {
    await host(t);
    for (final key in ['detail_feeding_save', 'detail_feeding_cancel']) {
      expect(
        t.widget<AppButton>(find.byKey(ValueKey(key))).textStyle!.fontFamily,
        'Jua',
      );
    }
  });
  testWidgets('정상 급여 초기 상태는 5마리이며 세 먹이를 선택할 수 있다', (t) async {
    await host(t);
    expect(find.text('5마리'), findsOneWidget);
    expect(
      t
          .widget<TextButton>(find.byKey(const ValueKey('detail_food_밀웜')))
          .onPressed,
      isNotNull,
    );
    expect(
      t
          .widget<Semantics>(
            find
                .ancestor(
                  of: find.byKey(const ValueKey('detail_refused')),
                  matching: find.byType(Semantics),
                )
                .first,
          )
          .properties
          .checked,
      isFalse,
    );
    expect(find.text('안 먹음으로 저장하면 개수는 0이 되고 다음 급여일 계산에서 빠져요'), findsNothing);
  });
  testWidgets('해제·음수 방지·먹이 선택·재선택 때 상태 보존', (t) async {
    await host(t);
    expect(find.text('5마리'), findsOneWidget);
    await tapVisible(t, 'detail_food_밀웜');
    for (var i = 0; i < 6; i++) {
      await tapVisible(t, 'detail_quantity_minus');
    }
    expect(find.text('0마리'), findsOneWidget);
    await tapVisible(t, 'detail_quantity_plus');
    expect(find.text('1마리'), findsOneWidget);
    await tapVisible(t, 'detail_refused');
    expect(find.text('0마리'), findsOneWidget);
    await tapVisible(t, 'detail_refused');
    expect(find.text('1마리'), findsOneWidget);
  });
  testWidgets('메모 수정 및 저장 안내만 표시하며 값은 유지한다', (t) async {
    await host(t);
    await t.ensureVisible(find.byKey(const ValueKey('detail_feeding_memo')));
    await t.enterText(
      find.byKey(const ValueKey('detail_feeding_memo')),
      '급여 메모 예시',
    );
    t.testTextInput.hide();
    await t.pumpAndSettle();
    await tapVisible(t, 'detail_feeding_save');
    expect(
      find.text('UI 미리보기입니다. 실제 급여 기록이나 건강 알림은 저장되지 않았습니다.'),
      findsOneWidget,
    );
    expect(find.text('급여 메모 예시'), findsOneWidget);
  });
  testWidgets('날짜 취소와 폼 닫기/재열기는 값을 보존한다', (t) async {
    await host(t);
    await tapVisible(t, 'detail_feeding_date');
    expect(find.byType(DatePickerDialog), findsOneWidget);
    await t.binding.handlePopRoute();
    await t.pumpAndSettle();
    expect(find.text('오늘 · 10월 20일'), findsOneWidget);
    await tapVisible(t, 'detail_feeding_cancel');
    expect(find.byKey(const ValueKey('detail_feeding_save')), findsNothing);
    await tapVisible(t, 'detail_feeding_reopen');
    expect(find.text('5마리'), findsOneWidget);
  });
  testWidgets('독립 미리보기 안내 뒤 진입하고 안전하게 복귀', (t) async {
    await t.pumpWidget(
      MaterialApp(theme: AppTheme.mist, home: const preview.PreviewHost()),
    );
    await t.pumpAndSettle();
    expect(find.text('디자인 미리보기'), findsOneWidget);
    await t.tap(find.text('미리보기 열기'));
    await t.pumpAndSettle();
    await t.tap(find.byKey(const ValueKey('back')));
    await t.pumpAndSettle();
    expect(find.byType(PetDetailFeedingRefusalScreen), findsNothing);
  });
  for (final size in [
    const Size(390, 844),
    const Size(360, 800),
    const Size(320, 640),
  ]) {
    for (final scale in [1.0, 1.5, 2.0]) {
      testWidgets('스크롤과 overflow $size × $scale', (t) async {
        await host(t, size: size, scale: scale);
        await t.ensureVisible(
          find.byKey(const ValueKey('detail_feeding_memo')),
        );
        await t.pumpAndSettle();
        expect(t.takeException(), isNull);
      });
    }
  }
}
