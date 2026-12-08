import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tail_friends/core/design_system/design_system.dart';
import 'package:tail_friends/features/records/presentation/care_calendar_screen.dart';
import 'package:tail_friends/care_calendar_preview.dart' as preview;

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
      home: const CareCalendarScreen.preview(),
    ),
  );
  await t.pumpAndSettle();
}

void main() {
  testWidgets('2026년 10월과 31개 날짜 및 20일 기록을 표시한다', (t) async {
    await host(t);
    expect(find.text('2026년 10월'), findsOneWidget);
    for (var day = 1; day <= 31; day++) {
      expect(find.byKey(ValueKey('calendar_day_$day')), findsOneWidget);
    }
    expect(find.text('10월 20일 화요일'), findsOneWidget);
    expect(find.text('53.4g · +1.4g'), findsOneWidget);
    expect(find.text('귀뚜라미 5마리 · 칼슘'), findsOneWidget);
  });
  testWidgets('날짜 선택과 예시 오늘 복원은 로컬 상태만 변경한다', (t) async {
    await host(t);
    await t.tap(find.byKey(const ValueKey('calendar_day_21')));
    await t.pumpAndSettle();
    expect(find.text('10월 21일 · 디자인 예시'), findsOneWidget);
    expect(find.text('선택한 날짜의 상세 기록은 디자인 예시가 제공되지 않았습니다.'), findsOneWidget);
    await t.tap(find.byKey(const ValueKey('calendar_today')));
    await t.pumpAndSettle();
    expect(find.text('10월 20일 화요일'), findsOneWidget);
  });
  testWidgets('월 이동은 미연결 안내만 표시한다', (t) async {
    await host(t);
    await t.tap(find.byTooltip('다음 달'));
    await t.pumpAndSettle();
    expect(
      find.text('다른 달 조회는 아직 연결되지 않았습니다. 예시 2026년 10월만 표시합니다.'),
      findsOneWidget,
    );
    expect(find.text('2026년 10월'), findsOneWidget);
  });
  testWidgets('독립 미리보기 안내와 뒤로가기', (t) async {
    await t.pumpWidget(
      MaterialApp(theme: AppTheme.mist, home: const preview.PreviewHost()),
    );
    await t.pumpAndSettle();
    expect(find.text('디자인 미리보기'), findsOneWidget);
    await t.tap(find.text('미리보기 열기'));
    await t.pumpAndSettle();
    await t.tap(find.byKey(const ValueKey('calendar_back')));
    await t.pumpAndSettle();
    expect(find.byType(CareCalendarScreen), findsNothing);
  });
  for (final size in [
    const Size(390, 844),
    const Size(360, 800),
    const Size(320, 640),
  ]) {
    for (final scale in [1.0, 1.5, 2.0]) {
      testWidgets('7열 및 큰 글씨 스크롤 $size × $scale', (t) async {
        await host(t, size: size, scale: scale);
        await t.ensureVisible(
          find.byKey(const ValueKey('calendar_selected_day')),
        );
        await t.pumpAndSettle();
        expect(t.takeException(), isNull);
        final day = t.getSize(find.byKey(const ValueKey('calendar_day_20')));
        expect(day.width, greaterThanOrEqualTo(44));
        expect(day.height, greaterThanOrEqualTo(44));
      });
    }
  }
}
