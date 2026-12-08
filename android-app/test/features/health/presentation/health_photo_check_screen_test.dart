import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tail_friends/core/design_system/design_system.dart';
import 'package:tail_friends/features/auth/presentation/login_screen.dart';
import 'package:tail_friends/features/health/presentation/health_photo_check_screen.dart';
import 'package:tail_friends/health_photo_check_preview.dart';
import 'package:tail_friends/main.dart';

Finder key(String id) => find.byKey(ValueKey('photo_$id'));
Future<void> open(
  WidgetTester tester, {
  Size size = const Size(390, 844),
  double scale = 1,
  Widget home = const HealthPhotoCheckScreen.preview(),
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
      onPressed: () => showHealthPhotoCheckPreview(context),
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
  testWidgets('original geometry, local assets and fixture statuses', (
    tester,
  ) async {
    await open(tester);
    expect(tester.getRect(key('header')), const Rect.fromLTWH(24, 58, 342, 44));
    expect(tester.getRect(key('tabs')), const Rect.fromLTWH(24, 120, 342, 45));
    expect(
      tester.getRect(key('upload')),
      const Rect.fromLTWH(24, 183, 342, 205),
    );
    expect(
      tester.getRect(key('history')),
      const Rect.fromLTWH(24, 441, 342, 207),
    );
    expect(tester.getSize(key('camera_icon')), const Size(52, 52));
    expect(find.text('건강 관리'), findsOneWidget);
    expect(find.text('사진 한 장으로 건강 체크'), findsOneWidget);
    expect(find.text('남은 허물 · 눈 · 꼬리 두께 · 체형 · 피부를 살펴봐요'), findsOneWidget);
    expect(find.text('5개 항목'), findsNWidgets(3));
    final dates = ['10월 20일 · 욱이', '9월 28일 · 욱이', '9월 12일 · 치토'];
    final statuses = ['확인 필요 1', '모두 양호', '판단 불가 1'];
    final colors = [
      const Color(0xFFF3E2C2),
      const Color(0xFFE4EEDF),
      const Color(0xFFE6E1D6),
    ];
    for (var i = 0; i < 3; i++) {
      expect(find.text(dates[i]), findsOneWidget);
      expect(find.text(statuses[i]), findsOneWidget);
      expect(
        (tester.widget<DecoratedBox>(key('status_$i')).decoration
                as BoxDecoration)
            .color,
        colors[i],
      );
    }
    expect(find.text('AI 분석은 캐릭터 생성과 같은 하루 한도를 써요'), findsOneWidget);
    final icon = tester.widget<SvgPicture>(
      find.descendant(
        of: key('camera_icon'),
        matching: find.byType(SvgPicture),
      ),
    );
    expect(icon.width, 16);
    expect(icon.height, 16);
    expect(find.text('9:41'), findsNothing);
  });
  testWidgets(
    'selected photo tab and accessible buttons have at least 44px targets',
    (tester) async {
      final semantics = tester.ensureSemantics();
      await open(tester);
      for (var i = 0; i < 4; i++) {
        expect(
          tester
              .getSemantics(key('tab_$i'))
              .getSemanticsData()
              .flagsCollection
              .isSelected,
          i == 1 ? ui.Tristate.isTrue : ui.Tristate.isFalse,
        );
        final size = tester.getSize(key('tab_$i'));
        expect(size.width, greaterThanOrEqualTo(44));
        expect(size.height, greaterThanOrEqualTo(44));
      }
      for (final id in [
        'back',
        'button_카메라',
        'button_앨범',
        'history_0',
        'history_1',
        'history_2',
      ]) {
        final size = tester.getSize(key(id));
        expect(size.width, greaterThanOrEqualTo(44));
        expect(size.height, greaterThanOrEqualTo(44));
      }
      expect(tester.getSemantics(key('history_0')).label, contains('디자인 예시'));
      await tester.tap(key('tab_0'));
      await tester.pumpAndSettle();
      expect(find.text('다른 탭은 아직 연결되지 않았습니다.'), findsOneWidget);
      expect(
        tester
            .getSemantics(key('tab_1'))
            .getSemanticsData()
            .flagsCollection
            .isSelected,
        ui.Tristate.isTrue,
      );
      semantics.dispose();
    },
  );
  testWidgets(
    'camera, album and all history rows only notify without changing fixture content',
    (tester) async {
      await open(tester);
      for (final (id, notice) in [
        ('button_카메라', healthPhotoCameraNotice),
        ('button_앨범', healthPhotoAlbumNotice),
        ('history_0', healthPhotoHistoryNotice),
        ('history_1', healthPhotoHistoryNotice),
        ('history_2', healthPhotoHistoryNotice),
      ]) {
        await tester.ensureVisible(key(id));
        await tester.tap(key(id));
        await tester.pumpAndSettle();
        expect(find.text(notice), findsOneWidget);
        expect(find.byType(HealthPhotoCheckScreen), findsOneWidget);
        expect(find.text('확인 필요 1'), findsOneWidget);
      }
    },
  );
  testWidgets('notice, cancel, repeated entry guard and both back methods', (
    tester,
  ) async {
    await open(tester, home: const Entry());
    await tester.tap(find.text('열기'));
    await tester.tap(find.text('열기'), warnIfMissed: false);
    await tester.pumpAndSettle();
    expect(find.text(healthPhotoPreviewNotice), findsOneWidget);
    expect(find.byType(HealthPhotoCheckScreen), findsNothing);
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
  testWidgets('standalone preview is gated and returns to login', (
    tester,
  ) async {
    await open(tester, home: const HealthPhotoCheckPreviewHost());
    expect(find.text(healthPhotoPreviewNotice), findsOneWidget);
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
        await tester.ensureVisible(key('history_2'));
        await tester.pumpAndSettle();
        await tester.tap(key('history_2'));
        await tester.pumpAndSettle();
        expect(find.text(healthPhotoHistoryNotice), findsOneWidget);
        expect(tester.takeException(), isNull);
        expect(
          tester.getRect(key('history')).right,
          lessThanOrEqualTo(size.width - 24),
        );
      });
    }
  }
  testWidgets('normal app is still login', (tester) async {
    await tester.pumpWidget(const TailFriendsApp());
    await tester.pumpAndSettle();
    expect(find.byType(LoginScreen), findsOneWidget);
    expect(find.byType(HealthPhotoCheckScreen), findsNothing);
  });
}
