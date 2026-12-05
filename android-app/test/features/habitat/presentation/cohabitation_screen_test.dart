import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tail_friends/core/design_system/design_system.dart';
import 'package:tail_friends/features/auth/presentation/login_screen.dart';
import 'package:tail_friends/features/habitat/presentation/cohabitation_screen.dart';
import 'package:tail_friends/cohabitation_preview.dart';
import 'dart:ui' as ui;
import 'package:flutter_svg/flutter_svg.dart';

Finder k(String id) => find.byKey(ValueKey(id));
Future<void> open(
  WidgetTester t, {
  Size size = const Size(390, 844),
  double scale = 1,
  Widget home = const CohabitationScreen.preview(),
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
    'original habitat, empty characters and three selected display samples',
    (t) async {
      await open(t);
      expect(t.getRect(k('header')), const Rect.fromLTWH(24, 58, 342, 44));
      expect(t.getRect(k('habitat')), const Rect.fromLTWH(24, 120, 342, 300));
      expect(t.getSize(k('photo')), const Size(28, 24));
      expect(
        (await rootBundle.load(
          'assets/images/cohabitation_photo.svg',
        )).lengthInBytes,
        greaterThan(0),
      );
      expect(find.text('최대 4마리까지 함께 볼 수 있어요'), findsOneWidget);
      expect(find.text('실제 합사를 권하는 것은 아니에요 · 화면에서만 함께 보여요'), findsOneWidget);
      expect(find.byType(SvgPicture), findsNWidgets(2));
    },
  );
  testWidgets(
    'four local options toggle independently without creating animal images',
    (t) async {
      final handle = t.ensureSemantics();
      try {
        await open(t);
        for (final name in ['욱이', '레오', '하루']) {
          expect(
            t
                .getSemantics(find.bySemanticsLabel(name))
                .flagsCollection
                .isSelected,
            ui.Tristate.isTrue,
          );
        }
        expect(
          t
              .getSemantics(find.bySemanticsLabel('치토'))
              .flagsCollection
              .isSelected,
          ui.Tristate.isFalse,
        );
        await t.tap(k('pet_3'));
        await t.pumpAndSettle();
        expect(
          t
              .getSemantics(find.bySemanticsLabel('치토'))
              .flagsCollection
              .isSelected,
          ui.Tristate.isTrue,
        );
        for (var i = 0; i < 4; i++) {
          expect(t.getSize(k('pet_$i')).height, greaterThanOrEqualTo(44));
          expect(
            t
                .getSemantics(
                  find.bySemanticsLabel(['욱이', '레오', '하루', '치토'][i]),
                )
                .getSemanticsData()
                .hasAction(ui.SemanticsAction.tap),
            isTrue,
          );
          await t.tap(k('pet_$i'));
          await t.pumpAndSettle();
        }
        expect(t.takeException(), isNull);
        expect(find.byType(SvgPicture), findsNWidgets(2));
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
      await open(t, home: const CohabitationScreenPreviewHost());
      expect(find.text(cohabitationScreenPreviewNotice), findsOneWidget);
      await t.tap(find.text('취소'));
      await t.pumpAndSettle();
      expect(find.byType(CohabitationScreen), findsNothing);
      final c = t.element(find.byType(LoginScreen));
      final pending = showCohabitationScreenPreview(c);
      await showCohabitationScreenPreview(c);
      await t.pumpAndSettle();
      expect(find.byType(AlertDialog), findsOneWidget);
      await t.tap(find.text('미리보기 열기'));
      await t.pumpAndSettle();
      await showCohabitationScreenPreview(c);
      expect(find.byType(CohabitationScreen), findsOneWidget);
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
