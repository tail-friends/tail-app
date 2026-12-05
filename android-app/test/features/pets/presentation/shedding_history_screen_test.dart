import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tail_friends/core/design_system/design_system.dart';
import 'package:tail_friends/features/auth/presentation/login_screen.dart';
import 'package:tail_friends/features/pets/presentation/shedding_history_screen.dart';
import 'package:tail_friends/shedding_history_preview.dart';

Finder k(String id) => find.byKey(ValueKey(id));
Future<void> open(
  WidgetTester t, {
  Size size = const Size(390, 844),
  double scale = 1,
  Widget home = const SheddingHistoryScreen.preview(),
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

  testWidgets('source cycle, all21 segments and four static history rows', (
    t,
  ) async {
    await open(t);
    for (final value in [
      '평균 주기',
      '21일',
      '다음 예상',
      '10월 29일',
      '올해',
      '9회',
      '12 / 21일',
      '눈이 뿌옇게 변하면 탈피가 가까워진 신호예요',
      '10월 8일',
      '발가락 확인 완료',
      '9월 17일',
      '꼬리 끝 허물 제거',
      '8월 26일',
      '8월 4일',
    ]) {
      expect(find.text(value), findsOneWidget);
    }
    expect(find.text('완전 탈피'), findsNWidgets(3));
    expect(find.text('부분 탈피'), findsOneWidget);
    expect(t.getTopLeft(k('summary_0')), const Offset(24, 122));
    for (var i = 0; i < 21; i++) {
      expect(t.getSize(k('segment_$i')).height, 6);
      final d = t.widget<DecoratedBox>(
        find.descendant(
          of: k('segment_$i'),
          matching: find.byType(DecoratedBox),
        ),
      );
      expect(
        (d.decoration as BoxDecoration).color,
        i < 12 ? const Color(0xFF2B2A26) : const Color(0xFFE6E1D6),
      );
    }
  });
  testWidgets(
    'record notice does not calculate a new cycle or change history',
    (t) async {
      await open(t);
      await t.tap(k('record'));
      await t.pumpAndSettle();
      expect(find.text('탈피 기록 기능은 아직 연결되지 않았습니다.'), findsOneWidget);
      expect(find.text('12 / 21일'), findsOneWidget);
      expect(find.text('10월 29일'), findsOneWidget);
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
      await open(t, home: const SheddingHistoryScreenPreviewHost());
      expect(find.text(sheddingHistoryScreenPreviewNotice), findsOneWidget);
      await t.tap(find.text('취소'));
      await t.pumpAndSettle();
      expect(find.byType(SheddingHistoryScreen), findsNothing);
      final c = t.element(find.byType(LoginScreen));
      final pending = showSheddingHistoryScreenPreview(c);
      await showSheddingHistoryScreenPreview(c);
      await t.pumpAndSettle();
      expect(find.byType(AlertDialog), findsOneWidget);
      await t.tap(find.text('미리보기 열기'));
      await t.pumpAndSettle();
      await showSheddingHistoryScreenPreview(c);
      expect(find.byType(SheddingHistoryScreen), findsOneWidget);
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
