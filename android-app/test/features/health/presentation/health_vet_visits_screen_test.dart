import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tail_friends/core/design_system/design_system.dart';
import 'package:tail_friends/features/auth/presentation/login_screen.dart';
import 'package:tail_friends/features/health/presentation/health_vet_visits_screen.dart';
import 'package:tail_friends/health_vet_visits_preview.dart';
import 'package:tail_friends/main.dart';

Finder key(String id) => find.byKey(ValueKey('vet_list_$id'));
const examples = [
  ('10월 18일  치토 · 장내 기생충', '구충제 5일분 · 투약 일정 진행 중'),
  ('7월 2일  욱이 · 정기 검진', '이상 없음'),
  ('4월 11일  레오 · 탈피 부전', '발가락 허물 제거'),
];
Future<void> open(
  WidgetTester tester, {
  Size size = const Size(390, 844),
  double scale = 1,
  Widget home = const HealthVetVisitsScreen.preview(),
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
      onPressed: () => showHealthVetVisitsPreview(context),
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
  testWidgets(
    'Figma header, tabs, next card and three history rows with original local Chevrons',
    (tester) async {
      await open(tester);
      expect(
        tester.getRect(key('header')),
        const Rect.fromLTWH(24, 58, 342, 44),
      );
      expect(
        tester.getRect(key('tabs')),
        const Rect.fromLTWH(24, 120, 342, 45),
      );
      expect(
        tester.getRect(key('next')),
        const Rect.fromLTWH(24, 183, 342, 102),
      );
      expect(
        tester.getRect(key('visits')),
        const Rect.fromLTWH(24, 303, 342, 207),
      );
      expect(find.text('건강 관리'), findsOneWidget);
      expect(find.text('추가'), findsOneWidget);
      expect(find.text('다음 방문'), findsOneWidget);
      expect(find.text('11월 1일 (일) · 해든 특수동물병원'), findsOneWidget);
      expect(find.text('치토 · 하루 전에 알려드려요'), findsOneWidget);
      for (var i = 0; i < examples.length; i++) {
        expect(find.text(examples[i].$1), findsOneWidget);
        expect(find.text(examples[i].$2), findsOneWidget);
        final chevron = find.descendant(
          of: key('row_$i'),
          matching: find.byType(SvgPicture),
        );
        expect(tester.getSize(chevron), const Size(14, 14));
        if (i > 0) {
          expect(
            tester.getTopLeft(key('row_$i')).dy,
            greaterThan(tester.getTopLeft(key('row_${i - 1}')).dy),
          );
        }
      }
      expect(find.text('9:41'), findsNothing);
    },
  );
  testWidgets(
    'treatment selected semantics, example labels and 44px touch areas',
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
          i == 2 ? ui.Tristate.isTrue : ui.Tristate.isFalse,
        );
      }
      for (final id in [
        'back',
        'add',
        'tab_0',
        'tab_1',
        'tab_2',
        'tab_3',
        'row_0',
        'row_1',
        'row_2',
      ]) {
        final size = tester.getSize(key(id));
        expect(size.width, greaterThanOrEqualTo(44));
        expect(size.height, greaterThanOrEqualTo(44));
      }
      expect(
        tester.getSemantics(key('next')).label,
        contains('실제 예약이나 알림이 아닙니다'),
      );
      expect(tester.getSemantics(key('row_0')).label, contains('디자인 예시'));
      await tester.tap(key('tab_0'));
      await tester.pumpAndSettle();
      expect(find.text('다른 탭은 아직 연결되지 않았습니다.'), findsOneWidget);
      expect(
        tester
            .getSemantics(key('tab_2'))
            .getSemanticsData()
            .flagsCollection
            .isSelected,
        ui.Tristate.isTrue,
      );
      handle.dispose();
    },
  );
  testWidgets(
    'add and every row only notify without opening an input or detail route',
    (tester) async {
      await open(tester);
      await tester.tap(key('add'));
      await tester.tap(key('add'));
      await tester.pumpAndSettle();
      expect(find.text(healthVetVisitsAddNotice), findsOneWidget);
      for (var i = 0; i < 3; i++) {
        await tester.tap(key('row_$i'));
        await tester.pumpAndSettle();
        expect(find.text(healthVetVisitsDetailNotice), findsOneWidget);
        expect(find.byType(HealthVetVisitsScreen), findsOneWidget);
        for (final e in examples) {
          expect(find.text(e.$1), findsOneWidget);
          expect(find.text(e.$2), findsOneWidget);
        }
      }
    },
  );
  testWidgets('notice, cancellation, duplicate guard and both back methods', (
    tester,
  ) async {
    await open(tester, home: const Entry());
    await tester.tap(find.text('열기'));
    await tester.tap(find.text('열기'), warnIfMissed: false);
    await tester.pumpAndSettle();
    expect(find.text(healthVetVisitsPreviewNotice), findsOneWidget);
    expect(find.byType(HealthVetVisitsScreen), findsNothing);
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
  });
  testWidgets('standalone preview gate returns safely to login', (
    tester,
  ) async {
    await open(tester, home: const HealthVetVisitsPreviewHost());
    expect(find.text(healthVetVisitsPreviewNotice), findsOneWidget);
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
      testWidgets('responsive $size text $scale scroll and overflow', (
        tester,
      ) async {
        await open(tester, size: size, scale: scale);
        expect(tester.takeException(), isNull);
        await tester.ensureVisible(key('row_2'));
        await tester.pumpAndSettle();
        await tester.tap(key('row_2'));
        await tester.pumpAndSettle();
        expect(find.text(healthVetVisitsDetailNotice), findsOneWidget);
        expect(tester.takeException(), isNull);
        expect(
          tester.getRect(key('visits')).right,
          lessThanOrEqualTo(size.width - 24),
        );
      });
    }
  }
  testWidgets('normal app retains login entry', (tester) async {
    await tester.pumpWidget(const TailFriendsApp());
    await tester.pumpAndSettle();
    expect(find.byType(LoginScreen), findsOneWidget);
    expect(find.byType(HealthVetVisitsScreen), findsNothing);
  });
}
