import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tail_friends/core/design_system/design_system.dart';
import 'package:tail_friends/features/auth/presentation/login_screen.dart';
import 'package:tail_friends/features/growth/presentation/growth_album_screen.dart';
import 'package:tail_friends/growth_album_preview.dart';
import 'dart:ui' as ui;

Finder k(String id) => find.byKey(ValueKey(id));
Future<void> open(
  WidgetTester t, {
  Size size = const Size(390, 844),
  double scale = 1,
  Widget home = const GrowthAlbumScreen.preview(),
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
    'four source album entries use gradient placeholders without invented photos',
    (t) async {
      await open(t);
      for (final value in [
        '2026.10.20',
        '53.4g',
        '2026.06.02',
        '46.0g',
        '2025.01.15',
        '22.8g',
        '2024.08.01',
        '4.1g',
        '체중 그래프의 점을 누르면 그 무렵 사진이 떠요',
      ]) {
        expect(find.text(value), findsOneWidget);
      }
      for (var i = 0; i < 4; i++) {
        expect(t.getSize(k('thumb_$i')), const Size(84, 84));
        expect(
          find.descendant(of: k('thumb_$i'), matching: find.byType(Image)),
          findsNothing,
        );
      }
      expect(t.getTopLeft(k('thumb_0')), const Offset(39, 185));
    },
  );
  testWidgets(
    'stage chips and add photo stay local and do not create a photo route',
    (t) async {
      final handle = t.ensureSemantics();
      try {
        await open(t);
        for (var i = 0; i < 3; i++) {
          await t.tap(k('phase_$i'));
          await t.pumpAndSettle();
          expect(
            t
                .getSemantics(
                  find.bySemanticsLabel(['해칭', '준성체', '성체'][i]).first,
                )
                .flagsCollection
                .isSelected,
            ui.Tristate.isTrue,
          );
          expect(find.text('2024.08.01'), findsOneWidget);
        }
        await t.tap(k('add_photo'));
        await t.pumpAndSettle();
        expect(find.text('사진 추가 기능은 아직 연결되지 않았습니다.'), findsOneWidget);
        expect(find.byType(GrowthAlbumScreen), findsOneWidget);
      } finally {
        handle.dispose();
      }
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
      await open(t, home: const GrowthAlbumScreenPreviewHost());
      expect(find.text(growthAlbumScreenPreviewNotice), findsOneWidget);
      await t.tap(find.text('취소'));
      await t.pumpAndSettle();
      expect(find.byType(GrowthAlbumScreen), findsNothing);
      final c = t.element(find.byType(LoginScreen));
      final pending = showGrowthAlbumScreenPreview(c);
      await showGrowthAlbumScreenPreview(c);
      await t.pumpAndSettle();
      expect(find.byType(AlertDialog), findsOneWidget);
      await t.tap(find.text('미리보기 열기'));
      await t.pumpAndSettle();
      await showGrowthAlbumScreenPreview(c);
      expect(find.byType(GrowthAlbumScreen), findsOneWidget);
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
