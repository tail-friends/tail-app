import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tail_friends/core/design_system/design_system.dart';
import 'package:tail_friends/features/pets/presentation/pet_detail_health_warning_screen.dart';
import 'package:tail_friends/pet_detail_health_warning_preview.dart' as preview;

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
      home: const PetDetailHealthWarningScreen.preview(),
    ),
  );
  await t.pumpAndSettle();
}

Future<void> tap(WidgetTester t, String key) async {
  final f = find.byKey(ValueKey(key));
  await t.ensureVisible(f);
  await t.pumpAndSettle();
  await t.tap(f);
  await t.pumpAndSettle();
}

void main() {
  testWidgets('Figma 경고·날짜·요약·최근 기록은 고정 예시로 표시', (t) async {
    await host(t);
    for (final text in [
      '거식 경고 · 3번 연속 안 먹었어요',
      '10/12 · 10/16 · 10/20 안 먹음 기록',
      '8일 지남',
      '안 먹음 제외 · 10/8',
      '52.1g',
      '−0.4g',
      '최근 52.1g (−0.4g)',
      '최대 52.5g · 10월 13일',
      '배고파요…',
    ]) {
      expect(find.text(text), findsOneWidget);
    }
    expect(find.text('안 먹음'), findsNWidgets(2));
    expect(find.byType(AppRecordRow), findsNWidgets(3));
  });
  testWidgets('확인 후에도 경고·예시 기록은 그대로 유지', (t) async {
    await host(t);
    await tap(t, 'health_warning_확인');
    expect(find.text('디자인 미리보기입니다. 실제 건강 경고 상태는 변경되지 않았습니다.'), findsOneWidget);
    expect(find.byKey(const ValueKey('health_warning_card')), findsOneWidget);
    expect(find.text('안 먹음'), findsNWidgets(2));
  });
  testWidgets('진료 기록과 가이드는 실제 진단이나 저장 없이 미연결 안내', (t) async {
    await host(t);
    await tap(t, 'health_warning_진료 기록');
    expect(
      find.text('진료 기록 연결은 아직 준비 중입니다. 실제 건강 정보는 조회하거나 저장하지 않습니다.'),
      findsOneWidget,
    );
    await tap(t, 'health_warning_사육 가이드');
    expect(
      find.text('사육 가이드 연결은 아직 준비 중입니다. 이 경고는 진단이 아닌 Figma 예시입니다.'),
      findsOneWidget,
    );
    expect(find.byType(AppRecordRow), findsNWidgets(3));
  });
  testWidgets('독립 미리보기는 사전 안내 후 열리고 헤더로 복귀', (t) async {
    await t.pumpWidget(
      MaterialApp(theme: AppTheme.mist, home: const preview.PreviewHost()),
    );
    await t.pumpAndSettle();
    expect(find.textContaining('진단이 아닙니다'), findsOneWidget);
    await t.tap(find.text('미리보기 열기'));
    await t.pumpAndSettle();
    await tap(t, 'pet_detail_main_back');
    expect(find.byType(PetDetailHealthWarningScreen), findsNothing);
  });
  testWidgets('시스템 뒤로가기와 안전한 복귀', (t) async {
    await t.pumpWidget(
      MaterialApp(theme: AppTheme.mist, home: const preview.PreviewHost()),
    );
    await t.pumpAndSettle();
    await t.tap(find.text('미리보기 열기'));
    await t.pumpAndSettle();
    await t.binding.handlePopRoute();
    await t.pumpAndSettle();
    expect(find.byType(PetDetailHealthWarningScreen), findsNothing);
  });
  testWidgets('경고 버튼은 최소 44px 터치 영역', (t) async {
    await host(t);
    for (final key in ['확인', '진료 기록', '사육 가이드']) {
      final f = find.byKey(ValueKey('health_warning_$key'));
      await t.ensureVisible(f);
      expect(t.getSize(f).height, greaterThanOrEqualTo(44));
      expect(t.getSize(f).width, greaterThanOrEqualTo(44));
    }
  });
  for (final size in [
    const Size(390, 844),
    const Size(360, 800),
    const Size(320, 640),
  ]) {
    for (final scale in [1.0, 1.5, 2.0]) {
      testWidgets('overflow $size $scale', (t) async {
        await host(t, size: size, scale: scale);
        await tap(t, 'health_warning_확인');
        await t.ensureVisible(find.text('쿨링(휴면) 모드'));
        await t.pumpAndSettle();
        expect(t.takeException(), isNull);
      });
    }
  }
}
