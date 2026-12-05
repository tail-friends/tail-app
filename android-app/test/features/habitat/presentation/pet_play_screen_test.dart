import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tail_friends/core/design_system/design_system.dart';
import 'package:tail_friends/features/auth/presentation/login_screen.dart';
import 'package:tail_friends/features/habitat/presentation/pet_play_screen.dart';
import 'package:tail_friends/pet_play_preview.dart';

Finder k(String id) => find.byKey(ValueKey(id));
Future<void> open(
  WidgetTester t, {
  Size size = const Size(390, 844),
  double scale = 1,
  Widget home = const PetPlayScreen.preview(),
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

  testWidgets('static source icons, three food examples and blank character', (
    t,
  ) async {
    await open(t);
    for (final name in ['photo', 'heart', 'cricket', 'tap']) {
      expect(
        (await rootBundle.load(
          'assets/images/pet_play_$name.svg',
        )).lengthInBytes,
        greaterThan(0),
      );
    }
    expect(t.getSize(k('photo')), const Size(28, 24));
    expect(t.getSize(k('heart')), const Size(22, 20));
    expect(t.getSize(k('tap')), const Size(44, 44));
    for (var i = 0; i < 3; i++) {
      expect(t.getSize(k('cricket_$i')), const Size(16, 10));
    }
    expect(
      t.getTopLeft(k('heart')) - t.getTopLeft(k('stage')),
      const Offset(238, 272),
    );
    expect(
      t.getTopLeft(k('cricket_0')) - t.getTopLeft(k('stage')),
      const Offset(96, 440),
    );
    expect(find.text('3마리 먹었어요'), findsOneWidget);
    expect(
      t.getRect(find.text('화면 속 급여는 실제 기록에 자동 저장되지 않아요')).bottom,
      lessThanOrEqualTo(810),
    );
    expect(k('virtual_food'), findsNothing);
  });
  testWidgets(
    'floor tap moves only one virtual food and record does not save',
    (t) async {
      await open(t);
      await t.tapAt(t.getTopLeft(k('stage')) + const Offset(120, 180));
      await t.pumpAndSettle();
      expect(k('virtual_food'), findsOneWidget);
      expect(
        t.getTopLeft(k('virtual_food')) - t.getTopLeft(k('stage')),
        const Offset(120, 180),
      );
      await t.tapAt(t.getTopLeft(k('stage')) + const Offset(150, 200));
      await t.pumpAndSettle();
      expect(k('virtual_food'), findsOneWidget);
      expect(find.text('3마리 먹었어요'), findsOneWidget);
      await t.ensureVisible(k('record'));
      await t.tap(k('record'));
      await t.pumpAndSettle();
      expect(find.text('화면 속 급여는 실제 기록에 저장되지 않았습니다.'), findsOneWidget);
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
      await open(t, home: const PetPlayScreenPreviewHost());
      expect(find.text(petPlayScreenPreviewNotice), findsOneWidget);
      await t.tap(find.text('취소'));
      await t.pumpAndSettle();
      expect(find.byType(PetPlayScreen), findsNothing);
      final c = t.element(find.byType(LoginScreen));
      final pending = showPetPlayScreenPreview(c);
      await showPetPlayScreenPreview(c);
      await t.pumpAndSettle();
      expect(find.byType(AlertDialog), findsOneWidget);
      await t.tap(find.text('미리보기 열기'));
      await t.pumpAndSettle();
      await showPetPlayScreenPreview(c);
      expect(find.byType(PetPlayScreen), findsOneWidget);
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
