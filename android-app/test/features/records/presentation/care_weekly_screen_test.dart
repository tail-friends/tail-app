import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tail_friends/core/design_system/design_system.dart';
import 'package:tail_friends/features/records/presentation/care_weekly_screen.dart';
import 'package:tail_friends/care_weekly_preview.dart' as preview;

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
      home: const CareWeeklyScreen.preview(),
    ),
  );
  await t.pumpAndSettle();
}

void main() {
  testWidgets('주간 선택 탭은 원본의 흰색/그림자와 44px 터치를 유지한다', (t) async {
    await host(t);
    final selected = find.byKey(const ValueKey('weekly_period_주간'));
    final decoration =
        t
                .widget<Container>(
                  find
                      .descendant(
                        of: selected,
                        matching: find.byType(Container),
                      )
                      .first,
                )
                .decoration!
            as BoxDecoration;
    expect(decoration.color, Colors.white);
    expect(decoration.boxShadow, isNotEmpty);
    expect(t.getSize(selected).height, greaterThanOrEqualTo(44));
  });
  testWidgets('주간 범위·요일·정적 집계값 표시', (t) async {
    await host(t);
    for (final text in [
      '이번 주 욱이는\n잘 지냈어요',
      '10월 14일 – 10월 20일',
      '기록한 날 4일 / 7일',
      '탈피 예정 · 10월 29일',
      '다음 주쯤 탈피가 예상돼요',
    ]) {
      expect(find.text(text), findsOneWidget);
    }
    for (var day = 14; day <= 20; day++) {
      expect(find.text('$day'), findsOneWidget);
    }
    expect(
      t
          .widget<AppBottomNavigation>(find.byType(AppBottomNavigation))
          .currentTab,
      AppTab.records,
    );
  });
  testWidgets('급여 3일·체중 2일·탈피 0회는 원본 정적 셀과 일치', (t) async {
    await host(t);
    final semantics = t.ensureSemantics();
    expect(find.bySemanticsLabel('10월 14일 급여, 기록 있음, 디자인 예시'), findsOneWidget);
    expect(find.bySemanticsLabel('10월 15일 체중, 기록 있음, 디자인 예시'), findsOneWidget);
    expect(find.bySemanticsLabel('10월 20일 탈피, 기록 없음, 디자인 예시'), findsOneWidget);
    semantics.dispose();
  });
  testWidgets('미연결 탭을 눌러도 주간 값 유지', (t) async {
    await host(t);
    await t.tap(find.byKey(const ValueKey('weekly_period_오늘')));
    await t.pumpAndSettle();
    expect(
      find.text('별도 디자인 미리보기 기능입니다. 실제 기록이나 예측은 변경되지 않았습니다.'),
      findsOneWidget,
    );
    expect(find.text('기록한 날 4일 / 7일'), findsOneWidget);
  });
  testWidgets('독립 안내와 시스템 복귀', (t) async {
    await t.pumpWidget(
      MaterialApp(theme: AppTheme.mist, home: const preview.PreviewHost()),
    );
    await t.pumpAndSettle();
    expect(find.text('디자인 미리보기'), findsOneWidget);
    await t.tap(find.text('미리보기 열기'));
    await t.pumpAndSettle();
    await t.binding.handlePopRoute();
    await t.pumpAndSettle();
    expect(find.byType(CareWeeklyScreen), findsNothing);
  });
  for (final size in [
    const Size(390, 844),
    const Size(360, 800),
    const Size(320, 640),
  ]) {
    for (final scale in [1.0, 1.5, 2.0]) {
      testWidgets('주간 격자 스크롤 및 overflow $size × $scale', (t) async {
        await host(t, size: size, scale: scale);
        await t.ensureVisible(find.text('다음 주쯤 탈피가 예상돼요'));
        await t.pumpAndSettle();
        await t.drag(
          find.byKey(const ValueKey('care_week_grid_scroll')),
          const Offset(-500, 0),
        );
        await t.pumpAndSettle();
        expect(t.takeException(), isNull);
      });
    }
  }
}
