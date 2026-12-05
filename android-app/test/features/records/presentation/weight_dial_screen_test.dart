import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tail_friends/core/design_system/design_system.dart';
import 'package:tail_friends/features/auth/presentation/login_screen.dart';
import 'package:tail_friends/features/records/presentation/weight_dial_screen.dart';
import 'package:tail_friends/weight_dial_preview.dart';

Finder k(String id) => find.byKey(ValueKey(id));
Future<void> open(
  WidgetTester t, {
  Size size = const Size(390, 844),
  double scale = 1,
  Widget home = const WeightDialScreen.preview(),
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

  testWidgets('0.1g steps, difference and drag are local', (t) async {
    await open(t);
    expect(t.widget<Text>(k('weight')).data, '53.4');
    await t.tap(k('plus'));
    await t.pumpAndSettle();
    expect(t.widget<Text>(k('weight')).data, '53.5');
    expect(t.widget<Text>(k('difference')).data, '+1.5g');
    await t.tap(k('minus'));
    await t.pumpAndSettle();
    expect(t.widget<Text>(k('weight')).data, '53.4');
    await t.dragFrom(
      t.getTopLeft(k('dial')) + const Offset(170, 58),
      const Offset(70, 20),
    );
    await t.pumpAndSettle();
    expect(t.widget<Text>(k('weight')).data, isNot('53.4'));
  });
  testWidgets(
    'save is unconnected, retains values and prevents duplicate dialogs',
    (t) async {
      await open(t);
      final save = t.widget<AppButton>(k('save'));
      save.onPressed!();
      save.onPressed!();
      await t.pumpAndSettle();
      expect(find.byType(AlertDialog), findsOneWidget);
      await t.tap(find.text('확인'));
      await t.pumpAndSettle();
      expect(t.widget<Text>(k('weight')).data, '53.4');
    },
  );

  testWidgets(
    'large tick labels stay inside the dial and core allows page scrolling',
    (t) async {
      await open(t, size: const Size(320, 640), scale: 2);
      final dial = t.getRect(k('dial'));
      final tick = t.getRect(k('tick_54'));
      expect(tick.right, lessThanOrEqualTo(dial.right + 0.1));
      final before = t.widget<Text>(k('weight')).data;
      await t.dragFrom(dial.center, const Offset(0, -180));
      await t.pumpAndSettle();
      expect(t.widget<Text>(k('weight')).data, before);
      expect(t.takeException(), isNull);
    },
  );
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
      await open(t, home: const WeightDialScreenPreviewHost());
      expect(find.text(weightDialScreenPreviewNotice), findsOneWidget);
      await t.tap(find.text('취소'));
      await t.pumpAndSettle();
      expect(find.byType(WeightDialScreen), findsNothing);
      final c = t.element(find.byType(LoginScreen));
      final pending = showWeightDialScreenPreview(c);
      await showWeightDialScreenPreview(c);
      await t.pumpAndSettle();
      expect(find.byType(AlertDialog), findsOneWidget);
      await t.tap(find.text('미리보기 열기'));
      await t.pumpAndSettle();
      await showWeightDialScreenPreview(c);
      expect(find.byType(WeightDialScreen), findsOneWidget);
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
