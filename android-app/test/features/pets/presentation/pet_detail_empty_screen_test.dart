import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tail_friends/core/design_system/design_system.dart';
import 'package:tail_friends/features/auth/presentation/login_screen.dart';
import 'package:tail_friends/features/pets/presentation/pet_detail_empty_screen.dart';
import 'package:tail_friends/pet_detail_empty_preview.dart';

Finder k(String id) => find.byKey(ValueKey(id));
Future<void> open(
  WidgetTester t, {
  Size size = const Size(390, 844),
  double scale = 1,
  Widget home = const PetDetailEmptyScreen.preview(),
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

  testWidgets('scroll viewport stays outside Android system bars', (t) async {
    await open(t, size: const Size(320, 640), scale: 2);
    expect(t.getRect(k('content_scroll')).top, 54);
    expect(t.getRect(k('content_scroll')).bottom, 616);
    await t.drag(k('content_scroll'), const Offset(0, -4000));
    await t.pumpAndSettle();
    expect(t.getRect(k('content_scroll')).top, 54);
    expect(t.takeException(), isNull);
  });
  testWidgets('empty summaries, original hero geometry and no invented graph', (
    t,
  ) async {
    await open(t);
    expect(t.getRect(k('hero')), const Rect.fromLTWH(24, 54, 342, 230));
    expect(find.text('기록 없음'), findsNWidgets(3));
    expect(find.text('아직 기록이 없어요'), findsOneWidget);
    expect(find.text('체중을 두 번 이상 기록하면 그래프가 그려져요'), findsOneWidget);
    expect(find.text('위 버튼으로 첫 기록을 남겨 보세요'), findsOneWidget);
    for (final name in [
      '급여',
      '탈피',
      '체중',
      '청소',
      '환경',
      '성장 앨범',
      '합사 보기',
      '번식 기록',
      '쿨링(휴면) 모드',
    ]) {
      expect(find.text(name), findsWidgets);
    }
    expect(find.text('준비 중'), findsNWidgets(4));
  });
  testWidgets('all record buttons return notice without creating a record', (
    t,
  ) async {
    await open(t);
    for (var i = 0; i < 5; i++) {
      await t.ensureVisible(k('record_$i'));
      await t.tap(k('record_$i'));
      await t.pumpAndSettle();
      expect(find.text('아직 연결되지 않은 디자인 미리보기 기능입니다.'), findsOneWidget);
      final size = t.getSize(k('record_$i'));
      expect(size.width, greaterThanOrEqualTo(44));
      expect(size.height, greaterThanOrEqualTo(44));
      expect(find.text('기록 없음'), findsNWidgets(3));
    }
    expect(find.byType(PetDetailEmptyScreen), findsOneWidget);
  });
  testWidgets(
    'management remains unconnected, tap semantics and scroll accessible',
    (t) async {
      await open(t, size: const Size(320, 640), scale: 2);
      final handle = t.ensureSemantics();
      try {
        for (var i = 0; i < 4; i++) {
          await t.ensureVisible(k('manage_$i'));
          await t.tap(k('manage_$i'));
          await t.pumpAndSettle();
          expect(find.byType(PetDetailEmptyScreen), findsOneWidget);
          expect(t.takeException(), isNull);
          expect(t.getSize(k('manage_$i')).height, greaterThanOrEqualTo(44));
        }
        expect(find.text('기록 없음'), findsNWidgets(3));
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
      await open(t, home: const PetDetailEmptyScreenPreviewHost());
      expect(find.text(petDetailEmptyScreenPreviewNotice), findsOneWidget);
      await t.tap(find.text('취소'));
      await t.pumpAndSettle();
      expect(find.byType(PetDetailEmptyScreen), findsNothing);
      final c = t.element(find.byType(LoginScreen));
      final pending = showPetDetailEmptyScreenPreview(c);
      await showPetDetailEmptyScreenPreview(c);
      await t.pumpAndSettle();
      expect(find.byType(AlertDialog), findsOneWidget);
      await t.tap(find.text('미리보기 열기'));
      await t.pumpAndSettle();
      await showPetDetailEmptyScreenPreview(c);
      expect(find.byType(PetDetailEmptyScreen), findsOneWidget);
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
