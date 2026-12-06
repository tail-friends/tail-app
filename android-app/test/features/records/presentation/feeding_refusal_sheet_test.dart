import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tail_friends/core/design_system/design_system.dart';
import 'package:tail_friends/features/auth/presentation/login_screen.dart';
import 'package:tail_friends/features/home/presentation/home_screen.dart';
import 'package:tail_friends/features/records/presentation/feeding_record_preview_screen.dart';
import 'package:tail_friends/feeding_refusal_preview.dart';

Finder k(String key) => find.byKey(ValueKey(key));
Finder get memo => find.byType(TextFormField);

Future<void> open(
  WidgetTester t, {
  Size size = const Size(390, 844),
  double scale = 1,
  Widget home = const FeedingRecordPreviewScreen(initiallyRefused: true),
}) async {
  t.view.physicalSize = size;
  t.view.devicePixelRatio = 1;
  t.view.padding = const FakeViewPadding(top: 54, bottom: 34);
  t.view.viewPadding = const FakeViewPadding(top: 54, bottom: 34);
  addTearDown(t.view.resetPhysicalSize);
  addTearDown(t.view.resetDevicePixelRatio);
  addTearDown(t.view.resetPadding);
  addTearDown(t.view.resetViewPadding);
  await t.pumpWidget(
    MaterialApp(
      theme: AppTheme.mist,
      builder: (c, child) => MediaQuery(
        data: MediaQuery.of(c).copyWith(textScaler: TextScaler.linear(scale)),
        child: child!,
      ),
      home: home,
    ),
  );
  await t.pumpAndSettle();
}

String? quantity(WidgetTester t) =>
    t.widget<Text>(k('feeding_quantity_value')).data;

void main() {
  setUpAll(() async {
    await (FontLoader(
      'Jua',
    )..addFont(rootBundle.load('assets/fonts/Jua-Regular.ttf'))).load();
  });

  testWidgets(
    '04-4 uses the existing home and sheet with zero and disabled food',
    (t) async {
      await open(t);
      expect(find.byType(HomeScreen), findsOneWidget);
      expect(quantity(t), '0');
      expect(
        t.getSemantics(k('feeding_not_eaten')).flagsCollection.isToggled,
        ui.Tristate.isTrue,
      );
      expect(find.text('안 먹음으로 기록하면 수량은 0으로 저장돼요'), findsOneWidget);
      expect(t.widget<Opacity>(k('feeding_food_opacity')).opacity, .4);
      expect(t.widget<Opacity>(k('feeding_quantity_opacity')).opacity, .4);
      expect(
        t.getRect(k('feeding_record_sheet')),
        const Rect.fromLTWH(0, 293, 390, 551),
      );
      expect(t.getRect(k('feeding_save')).bottom, lessThanOrEqualTo(810));
      for (final id in [
        'feeding_food_0',
        'feeding_food_1',
        'feeding_increase',
        'feeding_decrease',
      ]) {
        final semantics = t.getSemantics(k(id));
        expect(semantics.flagsCollection.isEnabled, ui.Tristate.isFalse);
        expect(
          semantics.getSemanticsData().hasAction(ui.SemanticsAction.tap),
          isFalse,
        );
        await t.tap(k(id), warnIfMissed: false);
      }
      await t.pump();
      expect(quantity(t), '0');
      expect(
        t.getSemantics(k('feeding_food_0')).flagsCollection.isSelected,
        ui.Tristate.isTrue,
      );
    },
  );

  testWidgets(
    'toggle preserves prior food, quantity and memo through tab changes',
    (t) async {
      await open(t);
      await t.tap(k('feeding_not_eaten'));
      await t.pumpAndSettle();
      expect(quantity(t), '5');
      await t.tap(k('feeding_food_2'));
      await t.tap(k('feeding_increase'));
      await t.tap(k('feeding_increase'));
      await t.enterText(memo, '메모 보존');
      await t.tap(k('feeding_not_eaten'));
      await t.pumpAndSettle();
      expect(quantity(t), '0');
      await t.tap(k('feeding_type_1'));
      await t.pumpAndSettle();
      await t.tap(k('shedding_type_0'));
      await t.pumpAndSettle();
      expect(quantity(t), '0');
      await t.tap(k('feeding_not_eaten'));
      await t.pumpAndSettle();
      expect(quantity(t), '7');
      expect(
        t.getSemantics(k('feeding_food_2')).flagsCollection.isSelected,
        ui.Tristate.isTrue,
      );
      expect(t.widget<TextFormField>(memo).controller!.text, '메모 보존');
      expect(t.widget<Opacity>(k('feeding_food_opacity')).opacity, 1);
    },
  );

  for (final method in ['close', 'scrim', 'back', 'drag']) {
    testWidgets('$method dismisses without changing home records', (t) async {
      await open(t);
      switch (method) {
        case 'close':
          await t.tap(k('feeding_close'));
        case 'scrim':
          await t.tapAt(const Offset(340, 80));
        case 'back':
          await t.binding.handlePopRoute();
        case 'drag':
          await t.drag(k('feeding_grabber'), const Offset(0, 550));
      }
      await t.pumpAndSettle();
      expect(k('feeding_record_sheet'), findsNothing);
      expect(find.byType(HomeScreen), findsOneWidget);
      expect(find.byType(AppRecordRow), findsNWidgets(2));
    });
  }

  for (final size in [
    const Size(390, 844),
    const Size(360, 800),
    const Size(320, 640),
  ]) {
    for (final scale in [1.0, 1.5, 2.0]) {
      testWidgets('layout, memo and save notice $size/$scale', (t) async {
        await open(t, size: size, scale: scale);
        expect(t.takeException(), isNull);
        await t.ensureVisible(memo);
        await t.enterText(memo, '食べない · 안 먹음');
        await t.tap(k('feeding_save'));
        await t.pumpAndSettle();
        expect(find.text('UI 미리보기입니다. 실제 기록은 저장되지 않았습니다.'), findsOneWidget);
        expect(t.takeException(), isNull);
        await t.tap(find.text('확인'));
        await t.pumpAndSettle();
        expect(quantity(t), '0');
        expect(
          t.widget<TextFormField>(find.byType(TextFormField)).controller!.text,
          '食べない · 안 먹음',
        );
        expect(t.getSize(k('feeding_save')).height, greaterThanOrEqualTo(44));
      });
    }
  }

  testWidgets('keyboard leaves memo scrollable and save reachable', (t) async {
    await open(t, size: const Size(320, 640));
    t.view.viewInsets = const FakeViewPadding(bottom: 250);
    addTearDown(t.view.resetViewInsets);
    await t.pumpAndSettle();
    await t.ensureVisible(memo);
    await t.enterText(memo, '키보드 메모');
    expect(t.getRect(k('feeding_save')).bottom, lessThanOrEqualTo(390));
    expect(t.takeException(), isNull);
  });

  testWidgets('tall native keyboard and 200% text keep the form scrollable', (
    t,
  ) async {
    await open(t, size: const Size(320, 640), scale: 2);
    await t.ensureVisible(memo);
    await t.showKeyboard(memo);
    await t.pumpAndSettle();
    t.view.viewInsets = const FakeViewPadding(bottom: 423);
    addTearDown(t.view.resetViewInsets);
    await t.pumpAndSettle();
    expect(t.takeException(), isNull);
    await t.enterText(memo, '큰 키보드');
    final field = t.getRect(memo);
    final save = t.getRect(k('feeding_save'));
    expect(field.bottom, lessThanOrEqualTo(save.top));
    expect(save.bottom, lessThanOrEqualTo(640 - 423));
    expect(t.takeException(), isNull);
  });

  testWidgets('preview consent can be cancelled and login remains unchanged', (
    t,
  ) async {
    await open(t, home: const FeedingRefusalPreviewHost());
    expect(find.text(feedingRefusalPreviewNotice), findsOneWidget);
    await t.tap(find.text('취소'));
    await t.pumpAndSettle();
    expect(find.byType(LoginScreen), findsOneWidget);
    expect(k('feeding_record_sheet'), findsNothing);
  });

  testWidgets(
    'preview opens only once and Android back safely returns to login',
    (t) async {
      await open(t, home: const FeedingRefusalPreviewHost());
      await t.tap(find.text('미리보기 열기'));
      await t.pumpAndSettle();
      expect(k('feeding_record_sheet'), findsOneWidget);
      await t.binding.handlePopRoute();
      await t.pumpAndSettle();
      await t.binding.handlePopRoute();
      await t.pumpAndSettle();
      expect(find.byType(LoginScreen), findsOneWidget);
    },
  );
}
