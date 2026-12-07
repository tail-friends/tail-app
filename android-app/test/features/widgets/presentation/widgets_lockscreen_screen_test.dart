import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tail_friends/core/design_system/design_system.dart';
import 'package:tail_friends/features/widgets/presentation/widgets_lockscreen_screen.dart';
import 'package:tail_friends/widgets_lockscreen_preview.dart' as preview;

Future<void> host(
  WidgetTester t, {
  Size size = const Size(390, 844),
  double scale = 1,
}) async {
  t.view.physicalSize = size;
  t.view.devicePixelRatio = 1;
  addTearDown(t.view.resetPhysicalSize);
  addTearDown(t.view.resetDevicePixelRatio);
  await t.pumpWidget(
    MaterialApp(
      theme: AppTheme.mist,
      builder: (c, child) => MediaQuery(
        data: MediaQuery.of(c).copyWith(textScaler: TextScaler.linear(scale)),
        child: child!,
      ),
      home: const WidgetsLockscreenScreen.preview(),
    ),
  );
  await t.pumpAndSettle();
}

void main() {
  testWidgets('시계·미니 위젯·홈 위젯의 정적 시안 표시', (t) async {
    await host(t);
    for (final text in [
      '욱이 오늘 급여',
      '10월 20일 화요일',
      '9:41',
      '욱이 · 오늘 급여',
      '레오 2일 지남 · 하루 D-2',
      '홈 화면 위젯 · 여러 마리면 보일 개체를 골라요',
    ]) {
      expect(find.text(text), findsOneWidget);
    }
    expect(find.byKey(const ValueKey('lock_widget_concept')), findsOneWidget);
    expect(find.byKey(const ValueKey('home_widget_concept')), findsOneWidget);
  });
  testWidgets('급여 완료는 상태 변경 대신 안내만 표시', (t) async {
    await host(t);
    final button = find.byKey(const ValueKey('widget_concept_feed'));
    await t.ensureVisible(button);
    await t.tap(button);
    await t.pumpAndSettle();
    expect(
      find.text('디자인 미리보기입니다. 실제 급여 기록이나 시스템 위젯은 변경되지 않았습니다.'),
      findsOneWidget,
    );
    expect(find.text('오늘 급여'), findsOneWidget);
  });
  testWidgets('원본 캐릭터 자리에는 임의 이미지가 없다', (t) async {
    await host(t);
    expect(find.byType(Image), findsOneWidget);
    final image = t.widget<Image>(find.byType(Image));
    expect(
      (image.image as AssetImage).assetName,
      'assets/images/widgets_lockscreen_background.png',
    );
    expect(
      t.getSize(find.byKey(const ValueKey('widget_concept_feed'))).height,
      greaterThanOrEqualTo(44),
    );
  });
  testWidgets('OS 기능이 아닌 디자인 안내 뒤 진입하고 뒤로가기', (t) async {
    await t.pumpWidget(
      MaterialApp(theme: AppTheme.mist, home: const preview.PreviewHost()),
    );
    await t.pumpAndSettle();
    expect(find.textContaining('실제 Android 홈/잠금 화면 위젯'), findsOneWidget);
    await t.tap(find.text('미리보기 열기'));
    await t.pumpAndSettle();
    await t.binding.handlePopRoute();
    await t.pumpAndSettle();
    expect(find.byType(WidgetsLockscreenScreen), findsNothing);
  });
  for (final size in [
    const Size(390, 844),
    const Size(360, 800),
    const Size(320, 640),
  ]) {
    for (final scale in [1.0, 1.5, 2.0]) {
      testWidgets('시안 스크롤과 확대 $size × $scale', (t) async {
        await host(t, size: size, scale: scale);
        await t.ensureVisible(
          find.byKey(const ValueKey('widget_concept_feed')),
        );
        await t.pumpAndSettle();
        expect(t.takeException(), isNull);
      });
    }
  }
}
