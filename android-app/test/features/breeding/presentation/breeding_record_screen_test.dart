import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tail_friends/core/design_system/design_system.dart';
import 'package:tail_friends/features/auth/presentation/login_screen.dart';
import 'package:tail_friends/features/breeding/presentation/breeding_record_screen.dart';
import 'package:tail_friends/breeding_record_preview.dart';

Finder k(String id) => find.byKey(ValueKey(id));
Future<void> open(
  WidgetTester t, {
  Size size = const Size(390, 844),
  double scale = 1,
  Widget home = const BreedingRecordScreen.preview(),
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

  testWidgets('source parent, egg and incubation samples remain static', (
    t,
  ) async {
    await open(t);
    for (final value in [
      '암컷',
      '수컷',
      '욱이 (내 개체)',
      '썬 (외부 개체)',
      '메이팅일',
      '2026.08.10',
      '산란일 · 알',
      '2026.09.04 · 2개',
      '인큐베이션 온도',
      '29.5°C',
      '예상 해칭일',
      '2026.10.30',
      '해칭까지 D-10',
      '해칭하면 새끼를 개체로 바로 등록해요',
    ]) {
      expect(find.text(value), findsOneWidget);
    }
    expect(t.getRect(k('header')), const Rect.fromLTWH(24, 58, 342, 44));
    expect(
      t.getRect(k('register_baby')),
      const Rect.fromLTWH(24, 760, 342, 50),
    );
  });
  testWidgets(
    'register action never creates a real pet or changes the countdown',
    (t) async {
      await open(t);
      await t.tap(k('register_baby'));
      await t.pumpAndSettle();
      expect(find.text('아기 개체 등록 기능은 아직 연결되지 않았습니다.'), findsOneWidget);
      expect(find.text('해칭까지 D-10'), findsOneWidget);
      expect(find.byType(BreedingRecordScreen), findsOneWidget);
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
      await open(t, home: const BreedingRecordScreenPreviewHost());
      expect(find.text(breedingRecordScreenPreviewNotice), findsOneWidget);
      await t.tap(find.text('취소'));
      await t.pumpAndSettle();
      expect(find.byType(BreedingRecordScreen), findsNothing);
      final c = t.element(find.byType(LoginScreen));
      final pending = showBreedingRecordScreenPreview(c);
      await showBreedingRecordScreenPreview(c);
      await t.pumpAndSettle();
      expect(find.byType(AlertDialog), findsOneWidget);
      await t.tap(find.text('미리보기 열기'));
      await t.pumpAndSettle();
      await showBreedingRecordScreenPreview(c);
      expect(find.byType(BreedingRecordScreen), findsOneWidget);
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
