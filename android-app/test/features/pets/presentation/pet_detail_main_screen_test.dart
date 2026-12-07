import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tail_friends/core/design_system/design_system.dart';
import 'package:tail_friends/features/pets/presentation/pet_detail_main_screen.dart';
import 'package:tail_friends/pet_detail_main_preview.dart' as preview;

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
      home: const PetDetailMainScreen.preview(),
    ),
  );
  await t.pumpAndSettle();
}

void main() {
  testWidgets('시안 개체·요약·최근 기록·관리 메뉴 표시', (t) async {
    await host(t);
    for (final text in [
      '욱이',
      '사막 · 평소',
      '오늘 밥 먹는 날!',
      '4일 주기',
      '평균 21일',
      '53.4g',
      '체중 변화',
      '최근 53.4g (+1.4g)',
      '성장 앨범',
      '합사 보기',
      '번식 기록',
      '쿨링(휴면) 모드',
    ]) {
      expect(find.text(text), findsOneWidget);
    }
    expect(find.text('준비 중'), findsNWidgets(4));
  });
  testWidgets('급여 등 5개 기록 버튼은 실제 데이터 변경 없이 안내', (t) async {
    await host(t);
    for (final key in ['feed', 'shed', 'weight', 'drop', 'thermo_small']) {
      final button = find.byKey(ValueKey('pet_detail_action_$key'));
      await t.ensureVisible(button);
      await t.tap(button);
      await t.pumpAndSettle();
      expect(
        find.text('디자인 미리보기입니다. 실제 개체·기록·사진·일정은 변경되지 않았습니다.'),
        findsOneWidget,
      );
    }
  });
  testWidgets('기록 삭제를 눌러도 예시 기록은 유지한다', (t) async {
    await host(t);
    final button = find.byTooltip('10.20 체중 기록 삭제 미리보기');
    await t.ensureVisible(button);
    await t.tap(button);
    await t.pumpAndSettle();
    expect(find.text('기록 삭제 기능은 아직 연결되지 않았습니다.'), findsOneWidget);
    expect(find.text('53.4g · +1.4g'), findsOneWidget);
  });
  testWidgets('독립 안내·헤더 뒤로가기', (t) async {
    await t.pumpWidget(
      MaterialApp(theme: AppTheme.mist, home: const preview.PreviewHost()),
    );
    await t.pumpAndSettle();
    expect(find.text('디자인 미리보기'), findsOneWidget);
    await t.tap(find.text('미리보기 열기'));
    await t.pumpAndSettle();
    await t.tap(find.byKey(const ValueKey('pet_detail_main_back')));
    await t.pumpAndSettle();
    expect(find.byType(PetDetailMainScreen), findsNothing);
  });
  for (final size in [
    const Size(390, 844),
    const Size(360, 800),
    const Size(320, 640),
  ]) {
    for (final scale in [1.0, 1.5, 2.0]) {
      testWidgets('상세 스크롤 및 확대 $size × $scale', (t) async {
        await host(t, size: size, scale: scale);
        await t.ensureVisible(
          find.byKey(const ValueKey('pet_detail_manage_쿨링(휴면) 모드')),
        );
        await t.pumpAndSettle();
        expect(t.takeException(), isNull);
      });
    }
  }
}
