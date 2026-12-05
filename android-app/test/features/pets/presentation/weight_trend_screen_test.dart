import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tail_friends/core/design_system/design_system.dart';
import 'package:tail_friends/features/auth/presentation/login_screen.dart';
import 'package:tail_friends/features/pets/presentation/weight_trend_screen.dart';
import 'package:tail_friends/weight_trend_preview.dart';
import 'dart:ui' as ui;

Finder k(String id) => find.byKey(ValueKey(id));
Future<void> open(
  WidgetTester t, {
  Size size = const Size(390, 844),
  double scale = 1,
  Widget home = const WeightTrendScreen.preview(),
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

  testWidgets('source measurements and exact original graph vector sizes', (
    t,
  ) async {
    await open(t);
    expect(find.text('53.4'), findsOneWidget);
    for (final value in [
      '6개월 동안 +12.4g · 건강한 증가 범위예요',
      '최대 53.4g',
      '최소 41.0g',
      '9월 · 50.1g',
      '53.4g  (+1.4)',
      '52.0g  (+1.0)',
      '51.0g  (+0.9)',
      '50.1g  (+0.6)',
    ]) {
      expect(find.text(value), findsOneWidget);
    }
    const dims = {
      'grid': Size(304, 91),
      'area': Size(296.155, 120),
      'line': Size(297.655, 109.5),
      'cursor': Size(1, 100),
      'point': Size(9.34516, 9.5),
      'last': Size(7.84516, 8),
      'bounds': Size(308, 150),
    };
    for (final e in dims.entries) {
      expect(
        t.getSize(k('vector_${e.key}')).width,
        closeTo(e.value.width, 0.001),
      );
      expect(
        t.getSize(k('vector_${e.key}')).height,
        closeTo(e.value.height, 0.001),
      );
      expect(
        (await rootBundle.load(
          'assets/images/weight_trend_${e.key}.svg',
        )).lengthInBytes,
        greaterThan(0),
      );
    }
    expect(t.getTopLeft(k('chart_art')), const Offset(24, 266));
    expect(
      t.getTopLeft(k('vector_grid')) - t.getTopLeft(k('chart_art')),
      const Offset(19, 48.5),
    );
  });
  testWidgets('period selection does not invent graph points or save weight', (
    t,
  ) async {
    final h = t.ensureSemantics();
    try {
      await open(t);
      for (var i = 0; i < 4; i++) {
        await t.tap(k('period_$i'));
        await t.pumpAndSettle();
        expect(
          t
              .getSemantics(find.bySemanticsLabel(['1M', '6M', '1Y', '전체'][i]))
              .flagsCollection
              .isSelected,
          ui.Tristate.isTrue,
        );
        expect(find.text('53.4'), findsOneWidget);
        expect(k('vector_line'), findsOneWidget);
      }
      await t.tap(k('record'));
      await t.pumpAndSettle();
      expect(find.text('체중 기록 기능은 아직 연결되지 않았습니다.'), findsOneWidget);
    } finally {
      h.dispose();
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
      await open(t, home: const WeightTrendScreenPreviewHost());
      expect(find.text(weightTrendScreenPreviewNotice), findsOneWidget);
      await t.tap(find.text('취소'));
      await t.pumpAndSettle();
      expect(find.byType(WeightTrendScreen), findsNothing);
      final c = t.element(find.byType(LoginScreen));
      final pending = showWeightTrendScreenPreview(c);
      await showWeightTrendScreenPreview(c);
      await t.pumpAndSettle();
      expect(find.byType(AlertDialog), findsOneWidget);
      await t.tap(find.text('미리보기 열기'));
      await t.pumpAndSettle();
      await showWeightTrendScreenPreview(c);
      expect(find.byType(WeightTrendScreen), findsOneWidget);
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
