import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tail_friends/core/design_system/design_system.dart';
import 'package:tail_friends/features/records/presentation/care_dial_main_screen.dart';
import 'package:tail_friends/features/records/presentation/feeding_dial_screen.dart';
import 'package:tail_friends/care_dial_main_preview.dart' as preview;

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
      home: const CareDialMainScreen.preview(),
    ),
  );
  await t.pumpAndSettle();
}

void main() {
  testWidgets('선택 탭과 44px 터치 영역 및 다이얼 양쪽 눈금을 유지한다', (t) async {
    await host(t);
    final selected = find.byKey(const ValueKey('care_period_오늘'));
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
    expect(
      t.widget<Text>(find.text('다음 급여까지')).style!.color,
      const Color(0xFF736E65),
    );
    expect(decoration.boxShadow, isNotEmpty);
    expect(t.getSize(selected).height, greaterThanOrEqualTo(44));
    expect(
      t
          .widget<SingleChildScrollView>(
            find.byKey(const ValueKey('care_main_scroll')),
          )
          .clipBehavior,
      Clip.none,
    );
  });
  testWidgets('시안의 시간·주기·범례와 기록 탭을 표시한다', (t) async {
    await host(t);
    for (final text in [
      '오늘 욱이를\n돌봐줄 시간이에요',
      '다음 급여까지',
      '3일 18시간 전',
      '귀뚜라미 5',
      '96시간',
      '급여',
      '탈피',
      '체중',
    ]) {
      expect(find.text(text), findsOneWidget);
    }
    expect(
      t
          .widget<AppBottomNavigation>(find.byType(AppBottomNavigation))
          .currentTab,
      AppTab.records,
    );
  });
  testWidgets('미연결 주간 탭은 실제 날짜나 기록을 변경하지 않는다', (t) async {
    await host(t);
    await t.tap(find.byKey(const ValueKey('care_period_주간')));
    await t.pumpAndSettle();
    expect(
      find.text('별도 디자인 미리보기에서 확인할 수 있는 기능입니다. 실제 기록이나 알림은 변경되지 않았습니다.'),
      findsOneWidget,
    );
    expect(find.text('96시간'), findsOneWidget);
  });
  testWidgets('급여 미리보기 재사용과 중복 진입 방지', (t) async {
    await host(t);
    final button = find.byKey(const ValueKey('care_main_record'));
    await t.ensureVisible(button);
    await t.tap(button);
    await t.tap(button, warnIfMissed: false);
    await t.pumpAndSettle();
    expect(find.byType(AlertDialog), findsOneWidget);
    await t.tap(find.text('미리보기 열기'));
    await t.pumpAndSettle();
    expect(find.byType(FeedingDialScreen), findsOneWidget);
    await t.binding.handlePopRoute();
    await t.pumpAndSettle();
    expect(find.byType(CareDialMainScreen), findsOneWidget);
  });
  testWidgets('독립 Debug 안내와 뒤로가기', (t) async {
    await t.pumpWidget(
      MaterialApp(theme: AppTheme.mist, home: const preview.PreviewHost()),
    );
    await t.pumpAndSettle();
    expect(find.text('디자인 미리보기'), findsOneWidget);
    await t.tap(find.text('미리보기 열기'));
    await t.pumpAndSettle();
    await t.binding.handlePopRoute();
    await t.pumpAndSettle();
    expect(find.byType(CareDialMainScreen), findsNothing);
  });
  for (final size in [
    const Size(390, 844),
    const Size(360, 800),
    const Size(320, 640),
  ]) {
    for (final scale in [1.0, 1.5, 2.0]) {
      testWidgets('다이얼 반응형 $size × $scale', (t) async {
        await host(t, size: size, scale: scale);
        await t.ensureVisible(find.byKey(const ValueKey('care_main_record')));
        await t.pumpAndSettle();
        expect(t.takeException(), isNull);
      });
    }
  }
}
