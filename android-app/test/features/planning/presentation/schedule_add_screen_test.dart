import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tail_friends/core/design_system/design_system.dart';
import 'package:tail_friends/features/auth/presentation/login_screen.dart';
import 'package:tail_friends/features/planning/presentation/schedule_add_screen.dart';
import 'package:tail_friends/schedule_add_preview.dart';

Finder k(String id) => find.byKey(ValueKey(id));
Future<void> open(
  WidgetTester t, {
  Size size = const Size(390, 844),
  double scale = 1,
  Widget home = const ScheduleAddScreen.preview(),
}) async {
  t.view.physicalSize = size;
  t.view.devicePixelRatio = 1;
  t.view.padding = const FakeViewPadding(top: 54, bottom: 24);
  t.view.viewPadding = const FakeViewPadding(top: 54, bottom: 24);
  addTearDown(t.view.resetPhysicalSize);
  addTearDown(t.view.resetDevicePixelRatio);
  addTearDown(t.view.resetPadding);
  addTearDown(t.view.resetViewPadding);
  await t.pumpWidget(
    MaterialApp(
      theme: AppTheme.mist,
      builder: (c, ch) => MediaQuery(
        data: MediaQuery.of(c).copyWith(textScaler: TextScaler.linear(scale)),
        child: ch!,
      ),
      home: home,
    ),
  );
  await t.pumpAndSettle();
}

void main() {
  setUpAll(() async {
    await (FontLoader(
      'Jua',
    )..addFont(rootBundle.load('assets/fonts/Jua-Regular.ttf'))).load();
  });

  testWidgets(
    'name, repeat, weekdays and pets are editable local preview values',
    (t) async {
      final h = t.ensureSemantics();
      try {
        await open(t);
        expect(find.text('칼슘 더스팅'), findsOneWidget);
        await t.enterText(find.byType(TextField), '청소');
        t.testTextInput.hide();
        await t.tap(k('day_1'));
        await t.pumpAndSettle();
        expect(
          t.getSemantics(find.bySemanticsLabel('화')).flagsCollection.isSelected,
          ui.Tristate.isTrue,
        );
        await t.tap(k('pet_2'));
        await t.pumpAndSettle();
        expect(
          t
              .getSemantics(find.bySemanticsLabel('레오'))
              .flagsCollection
              .isSelected,
          ui.Tristate.isTrue,
        );
        await t.tap(k('repeat_0'));
        await t.pumpAndSettle();
        expect(
          t
              .getSemantics(find.bySemanticsLabel('n일마다'))
              .flagsCollection
              .isSelected,
          ui.Tristate.isTrue,
        );
        expect(find.text('청소'), findsOneWidget);
        await t.tap(k('save'));
        await t.pumpAndSettle();
        expect(find.text('UI 미리보기입니다. 실제 일정은 저장되지 않았습니다.'), findsOneWidget);
        expect(find.text('청소'), findsOneWidget);
      } finally {
        h.dispose();
      }
    },
  );
  testWidgets('existing time picker cancels or confirms without scheduling', (
    t,
  ) async {
    await open(t);
    await t.tap(k('time'));
    await t.pumpAndSettle();
    expect(k('notification_time_sheet'), findsOneWidget);
    await t.tap(k('notification_time_close'));
    await t.pumpAndSettle();
    expect(find.text('오후 8:00'), findsOneWidget);
    await t.tap(k('time'));
    await t.pumpAndSettle();
    await t.drag(k('notification_time_hour_list'), const Offset(0, -80));
    await t.pumpAndSettle();
    await t.tap(k('notification_time_confirm'));
    await t.pumpAndSettle();
    expect(k('notification_time_sheet'), findsNothing);
    expect(find.text('오후 8:00'), findsNothing);
  });
  testWidgets('end date cancellation preserves form and no date', (t) async {
    await open(t);
    await t.tap(k('end'));
    await t.pumpAndSettle();
    expect(find.byType(DatePickerDialog), findsOneWidget);
    await t.tap(find.text('취소'));
    await t.pumpAndSettle();
    expect(find.text('없음'), findsOneWidget);
    expect(find.text('칼슘 더스팅'), findsOneWidget);
  });

  for (final size in [
    const Size(390, 844),
    const Size(360, 800),
    const Size(320, 640),
  ]) {
    for (final scale in [1.0, 1.5, 2.0]) {
      testWidgets('responsive $size / $scale', (t) async {
        await open(t, size: size, scale: scale);
        expect(t.takeException(), isNull);
        await t.drag(k('content_scroll'), const Offset(0, -1800));
        await t.pumpAndSettle();
        expect(t.takeException(), isNull);
        final back = t.getSize(k('back'));
        expect(back.width, greaterThanOrEqualTo(44));
        expect(back.height, greaterThanOrEqualTo(44));
      });
    }
  }
  testWidgets(
    'preview notice, cancellation, duplicate entry and Android back',
    (t) async {
      await open(t, home: const ScheduleAddScreenPreviewHost());
      expect(find.text(scheduleAddScreenPreviewNotice), findsOneWidget);
      await t.tap(find.text('취소'));
      await t.pumpAndSettle();
      expect(find.byType(ScheduleAddScreen), findsNothing);
      final c = t.element(find.byType(LoginScreen));
      final pending = showScheduleAddScreenPreview(c);
      await showScheduleAddScreenPreview(c);
      await t.pumpAndSettle();
      expect(find.byType(AlertDialog), findsOneWidget);
      await t.tap(find.text('미리보기 열기'));
      await t.pumpAndSettle();
      await showScheduleAddScreenPreview(c);
      expect(find.byType(ScheduleAddScreen), findsOneWidget);
      await t.binding.handlePopRoute();
      await t.pumpAndSettle();
      await pending;
      expect(find.byType(LoginScreen), findsOneWidget);
    },
  );
  testWidgets('direct back safely returns to login', (t) async {
    await open(t);
    await t.tap(k('back'));
    await t.pumpAndSettle();
    expect(find.byType(LoginScreen), findsOneWidget);
  });
}
