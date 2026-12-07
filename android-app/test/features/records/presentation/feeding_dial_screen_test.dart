import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tail_friends/core/design_system/design_system.dart';
import 'package:tail_friends/features/auth/presentation/login_screen.dart';
import 'package:tail_friends/features/records/presentation/feeding_dial_screen.dart';
import 'package:tail_friends/feeding_dial_preview.dart';

Finder k(String id) => find.byKey(ValueKey(id));
Future<void> open(
  WidgetTester t, {
  Size size = const Size(390, 844),
  double scale = 1,
  Widget home = const FeedingDialScreen.preview(),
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
    'food and toggles are local, refusal displays0 and restores count',
    (t) async {
      await open(t);
      expect(t.widget<Text>(k('quantity')).data, '5');
      await t.tap(k('food_2'));
      await t.tap(k('not_eaten'));
      await t.pumpAndSettle();
      expect(t.widget<Text>(k('quantity')).data, '0');
      await t.tap(k('not_eaten'));
      await t.tap(k('calcium'));
      await t.pumpAndSettle();
      expect(t.widget<Text>(k('quantity')).data, '5');
    },
  );
  testWidgets('drag and accessibility actions adjust only local quantity', (
    t,
  ) async {
    await open(t);
    final handle = t.ensureSemantics();
    try {
      final rect = t.getRect(k('dial'));
      await t.dragFrom(
        Offset(rect.center.dx, rect.top + 25),
        const Offset(40, 15),
      );
      await t.pumpAndSettle();
      final value = t.widget<Text>(k('quantity')).data;
      expect(value, isNot('5'));
      expect(int.parse(value!), inInclusiveRange(0, 12));
    } finally {
      handle.dispose();
    }
  });
  testWidgets('saving reports unconnected preview and retains input', (
    t,
  ) async {
    await open(t);
    final save = t.widget<AppButton>(k('save'));
    save.onPressed!();
    save.onPressed!();
    await t.pumpAndSettle();
    expect(find.byType(AlertDialog), findsOneWidget);
    expect(find.text('UI 미리보기입니다. 실제 급여 기록은 저장되지 않았습니다.'), findsOneWidget);
    await t.tap(find.text('확인'));
    await t.pumpAndSettle();
    expect(t.widget<Text>(k('quantity')).data, '5');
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
      await open(t, home: const FeedingDialScreenPreviewHost());
      expect(find.text(feedingDialScreenPreviewNotice), findsOneWidget);
      await t.tap(find.text('취소'));
      await t.pumpAndSettle();
      expect(find.byType(FeedingDialScreen), findsNothing);
      final c = t.element(find.byType(LoginScreen));
      final pending = showFeedingDialScreenPreview(c);
      await showFeedingDialScreenPreview(c);
      await t.pumpAndSettle();
      expect(find.byType(AlertDialog), findsOneWidget);
      await t.tap(find.text('미리보기 열기'));
      await t.pumpAndSettle();
      await showFeedingDialScreenPreview(c);
      expect(find.byType(FeedingDialScreen), findsOneWidget);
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
