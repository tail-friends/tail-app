import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tail_friends/core/design_system/design_system.dart';
import 'package:tail_friends/features/auth/presentation/login_screen.dart';
import 'package:tail_friends/features/guide/presentation/husbandry_guide_screen.dart';
import 'package:tail_friends/husbandry_guide_preview.dart';

Finder k(String id) => find.byKey(ValueKey(id));
Future<void> open(
  WidgetTester t, {
  Size size = const Size(390, 844),
  double scale = 1,
  Widget home = const HusbandryGuideScreen.preview(),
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

  testWidgets('original four source guide sections and one-letter avatar', (
    t,
  ) async {
    await open(t);
    expect(t.getRect(k('avatar')), const Rect.fromLTWH(24, 120, 52, 52));
    expect(t.getTopLeft(k('guide_0')), const Offset(24, 190));
    for (final value in [
      '레오파드 게코',
      '관리자 작성 · 2026.10.02 수정',
      '습성',
      '먹이',
      '환경',
      '건강',
      '야행성이며 온순해요. 꼬리에 영양을 저장해서 꼬리가 통통하면 건강한 편이에요.',
      '성체는 4일마다 귀뚜라미·밀웜 4~6마리. 칼슘 더스팅을 함께 해 주세요.',
      '핫존 30–32°C, 쿨존 24–27°C, 습도 30–40%. 탈피 때는 습식 은신처를 넣어 주세요.',
      '거식이 길어지거나 꼬리가 가늘어지면 특수동물 병원 진료를 권해요.',
    ]) {
      expect(find.text(value), findsOneWidget);
    }
    expect(
      find.descendant(of: k('avatar'), matching: find.byType(Image)),
      findsNothing,
    );
    expect(find.text('레'), findsOneWidget);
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
      await open(t, home: const HusbandryGuideScreenPreviewHost());
      expect(find.text(husbandryGuideScreenPreviewNotice), findsOneWidget);
      await t.tap(find.text('취소'));
      await t.pumpAndSettle();
      expect(find.byType(HusbandryGuideScreen), findsNothing);
      final c = t.element(find.byType(LoginScreen));
      final pending = showHusbandryGuideScreenPreview(c);
      await showHusbandryGuideScreenPreview(c);
      await t.pumpAndSettle();
      expect(find.byType(AlertDialog), findsOneWidget);
      await t.tap(find.text('미리보기 열기'));
      await t.pumpAndSettle();
      await showHusbandryGuideScreenPreview(c);
      expect(find.byType(HusbandryGuideScreen), findsOneWidget);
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
