import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tail_friends/core/design_system/design_system.dart';
import 'package:tail_friends/features/pets/presentation/pet_detail_record_delete_screen.dart';
import 'package:tail_friends/pet_detail_record_delete_preview.dart' as preview;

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
      home: const PetDetailRecordDeleteScreen.preview(),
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
  testWidgets('급여 행만 삭제 확인 상태이고 세 기록과 그래프는 유지', (t) async {
    await host(t);
    expect(
      find.byKey(const ValueKey('record_delete_confirm_1')),
      findsOneWidget,
    );
    expect(find.text('귀뚜라미 5마리'), findsOneWidget);
    expect(find.text('53.4g · +1.4g'), findsOneWidget);
    expect(find.text('52.0g · +0.5g'), findsOneWidget);
    expect(find.text('체중 변화'), findsOneWidget);
    expect(find.byKey(const ValueKey('record_delete_confirm_0')), findsNothing);
  });
  testWidgets('삭제 확인은 안내만 표시하며 기록 개수는 바뀌지 않는다', (t) async {
    await host(t);
    await tap(t, 'record_delete_confirm_1');
    expect(find.text('UI 미리보기입니다. 실제 기록은 삭제되지 않았습니다.'), findsOneWidget);
    expect(find.text('귀뚜라미 5마리'), findsOneWidget);
    expect(find.byType(AppRecordRow), findsNWidgets(3));
    expect(find.byKey(const ValueKey('record_delete_arm_1')), findsOneWidget);
  });
  testWidgets('다른 행 선택과 선택 행 재탭 취소', (t) async {
    await host(t);
    await tap(t, 'record_delete_arm_0');
    expect(
      find.byKey(const ValueKey('record_delete_confirm_0')),
      findsOneWidget,
    );
    expect(find.byKey(const ValueKey('record_delete_confirm_1')), findsNothing);
    await tap(t, 'record_delete_row_0');
    expect(find.text('삭제'), findsNothing);
  });
  testWidgets('뒤로가기는 먼저 삭제 선택을 취소하고 다음에 화면 복귀', (t) async {
    await t.pumpWidget(
      MaterialApp(
        theme: AppTheme.mist,
        home: Builder(
          builder: (c) => TextButton(
            onPressed: () => Navigator.of(c).push(
              MaterialPageRoute<void>(
                builder: (_) => const PetDetailRecordDeleteScreen.preview(),
              ),
            ),
            child: const Text('진입'),
          ),
        ),
      ),
    );
    await t.tap(find.text('진입'));
    await t.pumpAndSettle();
    await t.binding.handlePopRoute();
    await t.pumpAndSettle();
    expect(find.byType(PetDetailRecordDeleteScreen), findsOneWidget);
    expect(find.text('삭제'), findsNothing);
    await t.binding.handlePopRoute();
    await t.pumpAndSettle();
    expect(find.byType(PetDetailRecordDeleteScreen), findsNothing);
  });
  testWidgets('독립 미리보기 안내와 헤더 뒤로가기', (t) async {
    await t.pumpWidget(
      MaterialApp(theme: AppTheme.mist, home: const preview.PreviewHost()),
    );
    await t.pumpAndSettle();
    expect(find.text('디자인 미리보기'), findsOneWidget);
    await t.tap(find.text('미리보기 열기'));
    await t.pumpAndSettle();
    await tap(t, 'pet_detail_main_back');
    expect(find.text('삭제'), findsNothing);
    await tap(t, 'pet_detail_main_back');
    expect(find.byType(PetDetailRecordDeleteScreen), findsNothing);
  });
  testWidgets('삭제 터치 영역은 44px 이상', (t) async {
    await host(t);
    final f = find.byKey(const ValueKey('record_delete_confirm_1'));
    await t.ensureVisible(f);
    expect(t.getSize(f).height, greaterThanOrEqualTo(44));
    expect(t.getSize(f).width, greaterThanOrEqualTo(44));
  });
  for (final size in [
    const Size(390, 844),
    const Size(360, 800),
    const Size(320, 640),
  ]) {
    for (final scale in [1.0, 1.5, 2.0]) {
      testWidgets('overflow $size $scale', (t) async {
        await host(t, size: size, scale: scale);
        await tap(t, 'record_delete_confirm_1');
        await t.ensureVisible(find.text('쿨링(휴면) 모드'));
        await t.pumpAndSettle();
        expect(t.takeException(), isNull);
      });
    }
  }
}
