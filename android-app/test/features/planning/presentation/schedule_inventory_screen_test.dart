import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tail_friends/core/design_system/design_system.dart';
import 'package:tail_friends/features/auth/presentation/login_screen.dart';
import 'package:tail_friends/features/planning/presentation/schedule_inventory_screen.dart';
import 'package:tail_friends/schedule_inventory_preview.dart';
import 'dart:ui' as ui;

Finder k(String id) => find.byKey(ValueKey(id));
Future<void> open(
  WidgetTester t, {
  Size size = const Size(390, 844),
  double scale = 1,
  Widget home = const ScheduleInventoryScreen.preview(),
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

  testWidgets('source schedules, days and low inventory are static examples', (
    t,
  ) async {
    await open(t);
    for (final value in [
      '칼슘 더스팅',
      '욱이 · 하루 · 매주 월·목',
      '오늘',
      '멀티비타민',
      'D-4',
      'UVB 램프 교체',
      'D-42',
      '바닥재 전체 교체',
      'D-9',
      '귀뚜라미',
      '20마리 남음',
      '밀웜',
      '140마리',
      '냉동 마우스 (S)',
      '6마리',
    ]) {
      expect(find.text(value), findsOneWidget);
    }
    expect(t.getRect(k('header')), const Rect.fromLTWH(24, 58, 342, 44));
  });
  testWidgets('tab selection and add notice never decrement displayed stock', (
    t,
  ) async {
    final handle = t.ensureSemantics();
    try {
      await open(t);
      await t.tap(k('tab_1'));
      await t.pumpAndSettle();
      expect(
        t
            .getSemantics(find.bySemanticsLabel('먹이 재고').first)
            .flagsCollection
            .isSelected,
        ui.Tristate.isTrue,
      );
      await t.tap(k('add'));
      await t.pumpAndSettle();
      expect(find.text('일정 추가 기능은 아직 연결되지 않았습니다.'), findsOneWidget);
      expect(find.text('20마리 남음'), findsOneWidget);
      expect(find.text('140마리'), findsOneWidget);
      expect(find.byType(ScheduleInventoryScreen), findsOneWidget);
    } finally {
      handle.dispose();
    }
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
      await open(t, home: const ScheduleInventoryScreenPreviewHost());
      expect(find.text(scheduleInventoryScreenPreviewNotice), findsOneWidget);
      await t.tap(find.text('취소'));
      await t.pumpAndSettle();
      expect(find.byType(ScheduleInventoryScreen), findsNothing);
      final c = t.element(find.byType(LoginScreen));
      final pending = showScheduleInventoryScreenPreview(c);
      await showScheduleInventoryScreenPreview(c);
      await t.pumpAndSettle();
      expect(find.byType(AlertDialog), findsOneWidget);
      await t.tap(find.text('미리보기 열기'));
      await t.pumpAndSettle();
      await showScheduleInventoryScreenPreview(c);
      expect(find.byType(ScheduleInventoryScreen), findsOneWidget);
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
