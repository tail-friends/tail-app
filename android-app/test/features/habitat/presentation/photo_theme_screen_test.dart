import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tail_friends/core/design_system/design_system.dart';
import 'package:tail_friends/features/auth/presentation/login_screen.dart';
import 'package:tail_friends/features/habitat/presentation/photo_theme_screen.dart';
import 'package:tail_friends/photo_theme_preview.dart';

Finder k(String id) => find.byKey(ValueKey(id));
Future<void> open(
  WidgetTester t, {
  Size size = const Size(390, 844),
  double scale = 1,
  Widget home = const PhotoThemeScreen.preview(),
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

  testWidgets('source gradient, extracted samples and original vector slots', (
    t,
  ) async {
    await open(t);
    expect(
      t.getRect(k('source_photo')),
      const Rect.fromLTWH(24, 120, 342, 170),
    );
    for (final value in [
      '원본 사진',
      '읽어낸 요소',
      '바닥재',
      '샌드 매트',
      '벽 색',
      '짙은 회갈색',
      '주요 장식',
      '바위 2 · 은신처 1 · 식물 1',
      '2D 배경 미리보기',
    ]) {
      expect(find.text(value), findsOneWidget);
    }
    for (final id in ['floor', 'wall', 'photo', 'rock', 'hide']) {
      expect(
        (await rootBundle.load(
          'assets/images/photo_theme_$id.svg',
        )).lengthInBytes,
        greaterThan(0),
      );
    }
    expect(t.getSize(k('swatch_0')), const Size(18, 18));
    expect(t.getSize(k('swatch_1')), const Size(18, 18));
    expect(t.getSize(k('rock')), const Size(70, 34));
    expect(t.getSize(k('hide')), const Size(80, 44));
    expect(t.getSize(k('photo_icon')), const Size(28, 24));
    expect(
      t.getTopLeft(k('rock')) - t.getTopLeft(k('habitat')),
      const Offset(40, 100),
    );
    expect(
      t.getTopLeft(k('hide')) - t.getTopLeft(k('habitat')),
      const Offset(210, 104),
    );
  });
  testWidgets('retry and apply only show notices with samples unchanged', (
    t,
  ) async {
    await open(t);
    await t.tap(k('retry'));
    await t.pumpAndSettle();
    expect(find.text('디자인 미리보기에서는 사진 분석을 다시 실행하지 않습니다.'), findsOneWidget);
    await t.tap(k('apply'));
    await t.pumpAndSettle();
    expect(find.text('테마 적용 기능은 아직 연결되지 않았습니다.'), findsOneWidget);
    expect(find.text('샌드 매트'), findsOneWidget);
    expect(find.byType(PhotoThemeScreen), findsOneWidget);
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
      await open(t, home: const PhotoThemeScreenPreviewHost());
      expect(find.text(photoThemeScreenPreviewNotice), findsOneWidget);
      await t.tap(find.text('취소'));
      await t.pumpAndSettle();
      expect(find.byType(PhotoThemeScreen), findsNothing);
      final c = t.element(find.byType(LoginScreen));
      final pending = showPhotoThemeScreenPreview(c);
      await showPhotoThemeScreenPreview(c);
      await t.pumpAndSettle();
      expect(find.byType(AlertDialog), findsOneWidget);
      await t.tap(find.text('미리보기 열기'));
      await t.pumpAndSettle();
      await showPhotoThemeScreenPreview(c);
      expect(find.byType(PhotoThemeScreen), findsOneWidget);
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
