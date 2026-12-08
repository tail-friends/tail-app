import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tail_friends/core/design_system/design_system.dart';
import 'package:tail_friends/features/pets/presentation/feeding_cycle_settings_screen.dart';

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
      home: const FeedingCycleSettingsScreen.preview(),
    ),
  );
  await t.pumpAndSettle();
}

void main() {
  testWidgets('알림 시간과 다음 급여의 왼쪽 라벨을 같은 위치에 정렬한다', (t) async {
    await host(t);
    expect(
      t.getTopLeft(find.text('다음 급여')).dx,
      closeTo(t.getTopLeft(find.text('알림 시간')).dx, 0.01),
    );
  });
  testWidgets('초기 주기 및 예시 날짜와 시간 표시', (t) async {
    await host(t);
    expect(find.byKey(const ValueKey('feeding_cycle_sheet')), findsOneWidget);
    expect(find.text('4일마다'), findsOneWidget);
    expect(find.text('오후 8:00'), findsOneWidget);
    expect(find.text('10월 24일 (토)'), findsOneWidget);
  });
  testWidgets('휠 선택을 로컬로 반환하고 저장 안내만 표시', (t) async {
    await host(t);
    await t.drag(
      find.byKey(const ValueKey('feeding_cycle_wheel')),
      const Offset(0, -78),
    );
    await t.pumpAndSettle();
    await t.ensureVisible(find.byKey(const ValueKey('feeding_cycle_save')));
    await t.tap(find.byKey(const ValueKey('feeding_cycle_save')));
    await t.pumpAndSettle();
    expect(find.byKey(const ValueKey('feeding_cycle_sheet')), findsNothing);
    expect(find.text('UI 미리보기입니다. 실제 급여 주기나 알림은 저장되지 않았습니다.'), findsOneWidget);
    expect(find.text('10월 24일 (토)'), findsNothing);
  });
  testWidgets('닫기 및 시스템 취소는 원래 4일을 보존한다', (t) async {
    await host(t);
    await t.tap(find.byKey(const ValueKey('feeding_cycle_close')));
    await t.pumpAndSettle();
    expect(find.text('4일'), findsOneWidget);
  });
  testWidgets('기존 시간 시트를 재사용하고 취소를 반영한다', (t) async {
    await host(t);
    await t.ensureVisible(find.byKey(const ValueKey('feeding_cycle_time')));
    await t.tap(find.byKey(const ValueKey('feeding_cycle_time')));
    await t.pumpAndSettle();
    expect(
      find.byKey(const ValueKey('notification_time_sheet')),
      findsOneWidget,
    );
    await t.binding.handlePopRoute();
    await t.pumpAndSettle();
    expect(find.text('오후 8:00'), findsOneWidget);
  });
  for (final size in [
    const Size(390, 844),
    const Size(360, 800),
    const Size(320, 640),
  ]) {
    for (final scale in [1.0, 1.5, 2.0]) {
      testWidgets('레이아웃과 스크롤 $size × $scale', (t) async {
        await host(t, size: size, scale: scale);
        await t.ensureVisible(find.byKey(const ValueKey('feeding_cycle_save')));
        await t.pumpAndSettle();
        expect(t.takeException(), isNull);
      });
    }
  }
}
