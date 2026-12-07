import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tail_friends/core/design_system/design_system.dart';
import 'package:tail_friends/features/auth/presentation/login_screen.dart';
import 'package:tail_friends/features/records/presentation/care_fed_screen.dart';
import 'package:tail_friends/care_fed_preview.dart';

Finder k(String id) => find.byKey(ValueKey(id));
Future<void> open(
  WidgetTester t, {
  Size size = const Size(390, 844),
  double scale = 1,
  Widget home = const CareFedScreen.preview(),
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

  testWidgets('period keeps the 36px surface and 44px touch targets', (
    t,
  ) async {
    await open(t);
    expect(t.getSize(k('period_surface')).height, 36);
    for (final label in ['오늘', '주간']) {
      expect(t.getSize(k(label)).height, greaterThanOrEqualTo(44));
    }
  });

  testWidgets('large text summary uses full-width readable values', (t) async {
    await open(t, size: const Size(320, 640), scale: 2);
    await t.ensureVisible(find.text('귀뚜라미 5'));
    await t.pumpAndSettle();
    final food = t.getRect(find.text('귀뚜라미 5'));
    final cycle = t.getRect(find.text('96시간'));
    expect(food.height, closeTo(38, 1));
    expect(cycle.top, greaterThan(food.bottom));
    expect(t.takeException(), isNull);
  });

  testWidgets('static completed design, toast and selected record tab', (
    t,
  ) async {
    await open(t);
    expect(find.text('욱이가 배불러요\n다음 급여는 10월 24일'), findsOneWidget);
    expect(find.text('방금'), findsOneWidget);
    expect(find.text('귀뚜라미 5'), findsOneWidget);
    expect(find.text('96시간'), findsOneWidget);
    expect(find.text('급여 기록을 저장했어요'), findsOneWidget);
    final nav = t.widget<AppBottomNavigation>(find.byType(AppBottomNavigation));
    expect(nav.currentTab, AppTab.records);
  });
  testWidgets('undo, weekly and record buttons give only unconnected notices', (
    t,
  ) async {
    await open(t);
    await t.ensureVisible(k('undo'));
    await t.tap(k('undo'));
    await t.pumpAndSettle();
    expect(find.text('정적 디자인 예시입니다. 저장하거나 되돌린 실제 기록은 없습니다.'), findsOneWidget);
    await t.tap(k('주간'));
    await t.pumpAndSettle();
    expect(find.text('주간 화면은 아직 연결되지 않았습니다.'), findsOneWidget);
    t.widget<AppButton>(k('records')).onPressed!();
    await t.pumpAndSettle();
    expect(find.text('기록 보기는 아직 연결되지 않았습니다.'), findsOneWidget);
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
        final back = t.getSize(k('calendar'));
        expect(back.width, greaterThanOrEqualTo(44));
        expect(back.height, greaterThanOrEqualTo(44));
      });
    }
  }
  testWidgets(
    'preview notice, cancellation, duplicate entry and Android back',
    (t) async {
      await open(t, home: const CareFedScreenPreviewHost());
      expect(find.text(careFedScreenPreviewNotice), findsOneWidget);
      await t.tap(find.text('취소'));
      await t.pumpAndSettle();
      expect(find.byType(CareFedScreen), findsNothing);
      final c = t.element(find.byType(LoginScreen));
      final pending = showCareFedScreenPreview(c);
      await showCareFedScreenPreview(c);
      await t.pumpAndSettle();
      expect(find.byType(AlertDialog), findsOneWidget);
      await t.tap(find.text('미리보기 열기'));
      await t.pumpAndSettle();
      await showCareFedScreenPreview(c);
      expect(find.byType(CareFedScreen), findsOneWidget);
      await t.binding.handlePopRoute();
      await t.pumpAndSettle();
      await pending;
      expect(find.byType(LoginScreen), findsOneWidget);
    },
  );
  testWidgets('direct back safely returns to login', (t) async {
    await open(t);
    await t.binding.handlePopRoute();
    await t.pumpAndSettle();
    expect(find.byType(LoginScreen), findsOneWidget);
  });
}
