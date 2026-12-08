import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tail_friends/core/design_system/design_system.dart';
import 'package:tail_friends/core/design_system/widgets/app_glass_surface.dart';
import 'package:tail_friends/features/auth/presentation/login_screen.dart';
import 'package:tail_friends/features/health/presentation/health_environment_screen.dart';
import 'package:tail_friends/health_environment_preview.dart';
import 'package:tail_friends/main.dart';

Finder key(String id) => find.byKey(ValueKey('environment_$id'));
Future<void> open(
  WidgetTester tester, {
  Size size = const Size(390, 844),
  double scale = 1,
  Widget home = const HealthEnvironmentScreen.preview(),
}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  tester.view.padding = const FakeViewPadding(top: 54, bottom: 24);
  tester.view.viewPadding = const FakeViewPadding(top: 54, bottom: 24);
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
  addTearDown(tester.view.resetPadding);
  addTearDown(tester.view.resetViewPadding);
  await tester.pumpWidget(
    MaterialApp(
      theme: AppTheme.mist,
      builder: (context, child) => MediaQuery(
        data: MediaQuery.of(
          context,
        ).copyWith(textScaler: TextScaler.linear(scale)),
        child: child!,
      ),
      home: home,
    ),
  );
  await tester.pumpAndSettle();
}

class Entry extends StatelessWidget {
  const Entry({super.key});
  @override
  Widget build(BuildContext context) => Scaffold(
    body: TextButton(
      onPressed: () => showHealthEnvironmentPreview(context),
      child: const Text('열기'),
    ),
  );
}

void main() {
  setUpAll(() async {
    await (FontLoader(
      'Jua',
    )..addFont(rootBundle.load('assets/fonts/Jua-Regular.ttf'))).load();
  });
  testWidgets('Figma baseline cards, three readings and exact sample logs', (
    tester,
  ) async {
    await open(tester);
    expect(tester.getRect(key('header')), const Rect.fromLTWH(24, 58, 342, 44));
    expect(tester.getRect(key('tabs')), const Rect.fromLTWH(24, 120, 342, 45));
    expect(
      tester.getRect(key('current')),
      const Rect.fromLTWH(24, 183, 342, 142),
    );
    expect(tester.getRect(key('week')), const Rect.fromLTWH(24, 343, 342, 181));
    expect(tester.getRect(key('logs')), const Rect.fromLTWH(24, 542, 342, 150));
    for (final text in [
      '건강 관리',
      '욱이 사육장 · 오늘 오전 9:00',
      '쿨존 낮음',
      '핫존',
      '31.5',
      '쿨존',
      '22.0',
      '습도',
      '38',
      '최근 7일 · 쿨존 온도',
      '초록 띠는 적정 범위(24–27°C)예요',
      '10월 20일',
      '31.5 / 22.0°C · 38%',
      '10월 19일',
      '31.0 / 23.5°C · 36%',
      '10월 18일',
      '30.5 / 25.0°C · 35%',
    ]) {
      expect(find.text(text), findsOneWidget);
    }
    expect(
      (tester.widget<DecoratedBox>(key('metric_1')).decoration as BoxDecoration)
          .color,
      const Color(0xFFF3E2C2),
    );
    expect(
      tester.widget<AppGlassSurface>(key('current')).borderRadius,
      BorderRadius.circular(22),
    );
    expect(find.text('9:41'), findsNothing);
  });
  testWidgets(
    'graph uses all three local original vectors at original geometry',
    (tester) async {
      await open(tester);
      expect(
        tester.getRect(key('graph')),
        const Rect.fromLTWH(43, 389, 304, 90),
      );
      final parts = find.descendant(
        of: key('graph'),
        matching: find.byType(SvgPicture),
      );
      expect(parts, findsNWidgets(3));
      expect(tester.getSize(parts.at(0)), const Size(304, 30));
      expect(tester.getSize(parts.at(1)).width, closeTo(287.618, 0.001));
      expect(tester.getSize(parts.at(1)).height, closeTo(38.454, 0.001));
      expect(tester.getSize(parts.at(2)).width, closeTo(7.94771, 0.001));
      expect(tester.getSize(parts.at(2)).height, closeTo(8, 0.001));
      for (final name in ['band', 'line', 'dot']) {
        expect(
          (await rootBundle.load(
            'assets/images/health_environment_$name.svg',
          )).lengthInBytes,
          greaterThan(0),
        );
      }
      final image = tester.widget<Image>(find.byType(Image));
      expect(
        (image.image as AssetImage).assetName,
        'assets/images/batch_cleaning_background.png',
      );
    },
  );
  testWidgets(
    'selected environment tab, preview-only semantics and minimum touch areas',
    (tester) async {
      final handle = tester.ensureSemantics();
      await open(tester);
      for (var i = 0; i < 4; i++) {
        expect(
          tester
              .getSemantics(key('tab_$i'))
              .getSemanticsData()
              .flagsCollection
              .isSelected,
          i == 3 ? ui.Tristate.isTrue : ui.Tristate.isFalse,
        );
      }
      for (final id in ['back', 'record', 'tab_0', 'tab_1', 'tab_2', 'tab_3']) {
        final size = tester.getSize(key(id));
        expect(size.width, greaterThanOrEqualTo(44));
        expect(size.height, greaterThanOrEqualTo(44));
      }
      expect(tester.getSemantics(key('metric_0')).label, contains('디자인 예시'));
      expect(tester.getSemantics(key('graph')).label, contains('실제 측정이 아닙니다'));
      expect(tester.getSemantics(key('log_0')).label, contains('디자인 예시 기록'));
      handle.dispose();
    },
  );
  testWidgets(
    'record and other tabs only show notices and do not change readings',
    (tester) async {
      final handle = tester.ensureSemantics();
      await open(tester);
      await tester.tap(key('record'));
      await tester.tap(key('record'));
      await tester.pumpAndSettle();
      expect(find.text(healthEnvironmentRecordNotice), findsOneWidget);
      for (var i = 0; i < 3; i++) {
        await tester.tap(key('tab_$i'));
        await tester.pumpAndSettle();
        expect(find.text('다른 탭은 아직 연결되지 않았습니다.'), findsOneWidget);
        expect(find.byType(HealthEnvironmentScreen), findsOneWidget);
        expect(find.text('31.5'), findsOneWidget);
      }
      expect(
        tester
            .getSemantics(key('tab_3'))
            .getSemanticsData()
            .flagsCollection
            .isSelected,
        ui.Tristate.isTrue,
      );
      handle.dispose();
    },
  );
  testWidgets(
    'notice, cancel, repeated entry protection and both back methods',
    (tester) async {
      await open(tester, home: const Entry());
      await tester.tap(find.text('열기'));
      await tester.tap(find.text('열기'), warnIfMissed: false);
      await tester.pumpAndSettle();
      expect(find.text(healthEnvironmentPreviewNotice), findsOneWidget);
      expect(find.byType(HealthEnvironmentScreen), findsNothing);
      await tester.tap(find.text('취소'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('열기'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('미리보기 열기'));
      await tester.pumpAndSettle();
      await tester.tap(key('back'));
      await tester.pumpAndSettle();
      expect(find.byType(Entry), findsOneWidget);
      await tester.tap(find.text('열기'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('미리보기 열기'));
      await tester.pumpAndSettle();
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(find.byType(Entry), findsOneWidget);
    },
  );
  testWidgets('standalone preview gate and login return', (tester) async {
    await open(tester, home: const HealthEnvironmentPreviewHost());
    expect(find.text(healthEnvironmentPreviewNotice), findsOneWidget);
    await tester.tap(find.text('미리보기 열기'));
    await tester.pumpAndSettle();
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.byType(LoginScreen), findsOneWidget);
  });
  for (final size in [
    const Size(390, 844),
    const Size(360, 800),
    const Size(320, 640),
  ]) {
    for (final scale in [1.0, 1.5, 2.0]) {
      testWidgets('responsive $size text $scale scroll and safe area', (
        tester,
      ) async {
        await open(tester, size: size, scale: scale);
        expect(tester.takeException(), isNull);
        await tester.ensureVisible(key('log_2'));
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
        expect(
          tester.getRect(key('logs')).right,
          lessThanOrEqualTo(size.width - 24),
        );
        expect(
          tester.getRect(key('log_2')).bottom,
          lessThanOrEqualTo(size.height - 24),
        );
        for (final part in ['metric_0', 'metric_1', 'metric_2', 'graph']) {
          expect(
            tester.getSize(key(part)).width,
            lessThanOrEqualTo(size.width - 48),
          );
        }
      });
    }
  }
  testWidgets('normal app keeps original login entry', (tester) async {
    await tester.pumpWidget(const TailFriendsApp());
    await tester.pumpAndSettle();
    expect(find.byType(LoginScreen), findsOneWidget);
    expect(find.byType(HealthEnvironmentScreen), findsNothing);
  });
}
