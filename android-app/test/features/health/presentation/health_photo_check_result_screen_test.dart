import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tail_friends/core/design_system/design_system.dart';
import 'package:tail_friends/features/auth/presentation/login_screen.dart';
import 'package:tail_friends/features/health/presentation/health_photo_check_result_screen.dart';
import 'package:tail_friends/health_photo_check_result_preview.dart';
import 'package:tail_friends/main.dart';

Finder key(String id) => find.byKey(ValueKey('result_$id'));
Future<void> open(
  WidgetTester tester, {
  Size size = const Size(390, 844),
  double scale = 1,
  Widget home = const HealthPhotoCheckResultScreen.preview(),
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
      onPressed: () => showHealthPhotoCheckResultPreview(context),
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
  testWidgets('original geometry, 72px avatar and reference disclaimer', (
    tester,
  ) async {
    await open(tester);
    expect(tester.getRect(key('header')), const Rect.fromLTWH(24, 58, 342, 44));
    expect(
      tester.getRect(key('identity')),
      const Rect.fromLTWH(24, 120, 342, 72),
    );
    expect(tester.getSize(key('avatar')), const Size(72, 72));
    final avatar =
        tester.widget<Container>(key('avatar')).decoration as BoxDecoration;
    expect(avatar.color, const Color(0xFF2F6B57));
    expect(avatar.borderRadius, BorderRadius.circular(14));
    expect(
      tester.getRect(key('items')),
      const Rect.fromLTWH(24, 210, 342, 325),
    );
    expect(
      tester.getRect(key('disclaimer')),
      const Rect.fromLTWH(24, 553, 342, 62),
    );
    expect(
      tester.getRect(key('actions')),
      const Rect.fromLTWH(24, 633, 342, 48),
    );
    expect(find.text('사진 건강 체크'), findsOneWidget);
    expect(find.text('욱'), findsOneWidget);
    expect(find.text('욱이 · 10월 20일 사진'), findsOneWidget);
    expect(find.text('5개 항목 중 확인 필요 1개'), findsOneWidget);
    expect(find.text('이 결과는 참고용이에요. 이상이 의심되면 특수동물 병원에 문의하세요.'), findsOneWidget);
    expect(find.text('9:41'), findsNothing);
  });
  testWidgets('five exact sample rows and independent 1/3/1 badge colors', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    await open(tester);
    const examples = [
      (
        '남은 허물',
        '발가락에 허물이 남아 보여요',
        '확인 필요',
        Color(0xFFFBEBD3),
        Color(0xFF96570C),
      ),
      ('눈 상태', '또렷하고 감기지 않았어요', '양호', Color(0xFFE4EEDF), Color(0xFF336B41)),
      ('꼬리 두께', '이전 사진과 비슷해요', '양호', Color(0xFFE4EEDF), Color(0xFF336B41)),
      ('체형', '척추·골반이 드러나지 않아요', '양호', Color(0xFFE4EEDF), Color(0xFF336B41)),
      ('피부', '사진이 흐려 판단하기 어려워요', '판단 불가', Color(0xFFF3EFE6), Color(0xFF6B675E)),
    ];
    for (var i = 0; i < examples.length; i++) {
      final e = examples[i];
      expect(find.text(e.$1), findsOneWidget);
      expect(find.text(e.$2), findsOneWidget);
      expect(
        (tester.widget<DecoratedBox>(key('status_$i')).decoration
                as BoxDecoration)
            .color,
        e.$4,
      );
      final text = tester.widget<Text>(
        find.descendant(of: key('status_$i'), matching: find.byType(Text)),
      );
      expect(text.data, e.$3);
      expect(text.style!.color, e.$5);
      expect(tester.getSemantics(key('row_$i')).label, contains('디자인 예시'));
    }
    expect(find.text('확인 필요'), findsOneWidget);
    expect(find.text('양호'), findsNWidgets(3));
    expect(find.text('판단 불가'), findsOneWidget);
    semantics.dispose();
  });
  testWidgets('retake and record only notify and preserve sample results', (
    tester,
  ) async {
    await open(tester);
    for (final (id, notice) in [
      ('retake', healthPhotoResultRetakeNotice),
      ('record', healthPhotoResultRecordNotice),
    ]) {
      await tester.tap(key(id));
      await tester.tap(key(id));
      await tester.pumpAndSettle();
      expect(find.text(notice), findsOneWidget);
      expect(find.byType(HealthPhotoCheckResultScreen), findsOneWidget);
      expect(find.text('양호'), findsNWidgets(3));
      final size = tester.getSize(key(id));
      expect(size.width, greaterThanOrEqualTo(44));
      expect(size.height, greaterThanOrEqualTo(44));
    }
    expect(tester.getSize(key('back')), const Size(44, 44));
  });
  testWidgets(
    'notice, cancel, repeated entry guard, back button and Android back',
    (tester) async {
      await open(tester, home: const Entry());
      await tester.tap(find.text('열기'));
      await tester.tap(find.text('열기'), warnIfMissed: false);
      await tester.pumpAndSettle();
      expect(find.text(healthPhotoResultPreviewNotice), findsOneWidget);
      expect(find.byType(HealthPhotoCheckResultScreen), findsNothing);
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
    },
  );
  testWidgets('standalone preview gate and safe login return', (tester) async {
    await open(tester, home: const HealthPhotoCheckResultPreviewHost());
    expect(find.text(healthPhotoResultPreviewNotice), findsOneWidget);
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
        expect(
          find.text(scale > 1 ? '진료 기록\n남기기' : '진료 기록 남기기'),
          findsOneWidget,
        );
        expect(tester.takeException(), isNull);
        await tester.ensureVisible(key('record'));
        await tester.pumpAndSettle();
        await tester.tap(key('record'));
        await tester.pumpAndSettle();
        expect(find.text(healthPhotoResultRecordNotice), findsOneWidget);
        expect(tester.takeException(), isNull);
        expect(
          tester.getRect(key('items')).right,
          lessThanOrEqualTo(size.width - 24),
        );
      });
    }
  }
  testWidgets('normal app keeps login entry', (tester) async {
    await tester.pumpWidget(const TailFriendsApp());
    await tester.pumpAndSettle();
    expect(find.byType(LoginScreen), findsOneWidget);
    expect(find.byType(HealthPhotoCheckResultScreen), findsNothing);
  });
}
