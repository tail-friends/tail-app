import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tail_friends/core/design_system/design_system.dart';
import 'package:tail_friends/features/records/presentation/records_list_screen.dart';
import 'package:tail_friends/features/records/presentation/record_pet_picker_sheet.dart';
import 'package:tail_friends/records_list_preview.dart' as preview;

Future<void> host(
  WidgetTester t, {
  Size size = const Size(390, 844),
  double scale = 1,
  bool examples = true,
}) async {
  t.view.physicalSize = size;
  t.view.devicePixelRatio = 1;
  t.view.padding = const FakeViewPadding(top: 24, bottom: 24);
  addTearDown(t.view.resetPhysicalSize);
  addTearDown(t.view.resetDevicePixelRatio);
  addTearDown(t.view.resetPadding);
  await t.pumpWidget(
    MaterialApp(
      theme: AppTheme.mist,
      builder: (c, child) => MediaQuery(
        data: MediaQuery.of(c).copyWith(textScaler: TextScaler.linear(scale)),
        child: child!,
      ),
      home: examples
          ? const RecordsListScreen.preview()
          : const RecordsListScreen(),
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
  testWidgets('원본 날짜별 여섯 기록과 헤더 표시', (t) async {
    await host(t);
    expect(find.text('기록 전체'), findsOneWidget);
    expect(find.byType(AppRecordRow), findsNWidgets(6));
    for (final text in [
      '오늘 · 10월 20일',
      '10월 17일',
      '10월 13일',
      '10월 8일',
      '53.4g · +1.4g',
      '귀뚜라미 5마리 · 칼슘',
      '귀뚜라미 5마리 · 잘 받아먹음',
      '52.0g · +1g',
      '완전 탈피 · 발가락 확인',
      '밀웜 4마리',
    ]) {
      expect(find.text(text), findsOneWidget);
    }
  });
  testWidgets('일반 빈 상태는 예시 이름과 기록을 노출하지 않는다', (t) async {
    await host(t, examples: false);
    expect(find.text('아직 기록이 없어요'), findsOneWidget);
    expect(find.text('욱이'), findsNothing);
    expect(find.byType(AppRecordRow), findsNothing);
    await tap(t, 'records_pet_filter');
    expect(find.byType(RecordPetPickerSheet), findsNothing);
    expect(find.text('친구 선택 기능은 아직 연결되지 않았습니다.'), findsOneWidget);
  });
  testWidgets('종류 필터는 로컬 기록만 걸러내고 전체로 복원', (t) async {
    await host(t);
    for (final item in [
      ('feeding', 3),
      ('shedding', 1),
      ('weight', 2),
      ('memo', 0),
      ('all', 6),
    ]) {
      await tap(t, 'records_filter_${item.$1}');
      expect(find.byType(AppRecordRow), findsNWidgets(item.$2));
      final semantics = t.getSemantics(
        find.byKey(ValueKey('records_filter_${item.$1}')),
      );
      expect(
        semantics,
        matchesSemantics(
          isButton: true,
          isSelected: true,
          hasSelectedState: true,
          isEnabled: true,
          hasEnabledState: true,
          hasTapAction: true,
          label: switch (item.$1) {
            'feeding' => '급여',
            'shedding' => '탈피',
            'weight' => '체중',
            'memo' => '메모',
            _ => '전체',
          },
        ),
      );
    }
  });
  testWidgets('친구 변경·전체 선택·빈 상태와 필터 조합', (t) async {
    await host(t);
    await tap(t, 'records_pet_filter');
    expect(find.byType(RecordPetPickerSheet), findsOneWidget);
    await tap(t, 'record_pet_picker_tap_chito');
    expect(find.text('아직 기록이 없어요'), findsOneWidget);
    await tap(t, 'records_filter_weight');
    expect(find.text('아직 기록이 없어요'), findsOneWidget);
    await tap(t, 'records_pet_filter');
    await tap(t, 'record_pet_picker_tap_allFriends');
    expect(find.byType(AppRecordRow), findsNWidgets(2));
    await tap(t, 'records_filter_all');
    expect(find.byType(AppRecordRow), findsNWidgets(6));
  });
  testWidgets('친구 선택 취소와 중복 진입 방지', (t) async {
    await host(t);
    final f = find.byKey(const ValueKey('records_pet_filter'));
    await t.tap(f);
    await t.tap(f, warnIfMissed: false);
    await t.pumpAndSettle();
    expect(find.byType(RecordPetPickerSheet), findsOneWidget);
    await tap(t, 'record_pet_picker_close');
    expect(find.text('욱이'), findsOneWidget);
    expect(find.byType(AppRecordRow), findsNWidgets(6));
    await tap(t, 'records_pet_filter');
    await t.binding.handlePopRoute();
    await t.pumpAndSettle();
    expect(find.text('욱이'), findsOneWidget);
  });
  testWidgets('기록 탭은 수정 화면이나 실제 데이터 변경 없이 안내', (t) async {
    await host(t);
    await t.tap(find.text('53.4g · +1.4g'));
    await t.pumpAndSettle();
    expect(find.text('기록 수정 기능은 이 미리보기에서 연결되지 않았습니다.'), findsOneWidget);
    expect(find.byType(AppRecordRow), findsNWidgets(6));
  });
  testWidgets('미리보기 사전 안내 후 진입과 헤더·시스템 복귀', (t) async {
    await t.pumpWidget(
      MaterialApp(theme: AppTheme.mist, home: const preview.PreviewHost()),
    );
    await t.pumpAndSettle();
    expect(find.textContaining('디자인은 최종 승인 전'), findsOneWidget);
    await t.tap(find.text('미리보기 열기'));
    await t.pumpAndSettle();
    await tap(t, 'records_back');
    expect(find.byType(RecordsListScreen), findsNothing);
    await host(t);
    expect(find.byType(RecordsListScreen), findsOneWidget);
  });
  testWidgets('시스템 뒤로가기는 Preview Host로 복귀', (t) async {
    await t.pumpWidget(
      MaterialApp(theme: AppTheme.mist, home: const preview.PreviewHost()),
    );
    await t.pumpAndSettle();
    await t.tap(find.text('미리보기 열기'));
    await t.pumpAndSettle();
    await t.binding.handlePopRoute();
    await t.pumpAndSettle();
    expect(find.byType(RecordsListScreen), findsNothing);
    expect(find.byType(preview.PreviewHost), findsOneWidget);
  });
  testWidgets('필터·뒤로가기 터치 영역은 최소 44px', (t) async {
    await host(t);
    for (final key in [
      'records_back',
      'records_pet_filter',
      'records_filter_memo',
    ]) {
      final f = find.byKey(ValueKey(key));
      expect(t.getSize(f).width, greaterThanOrEqualTo(44));
      expect(t.getSize(f).height, greaterThanOrEqualTo(44));
    }
  });
  for (final size in [
    const Size(390, 844),
    const Size(360, 800),
    const Size(320, 640),
  ]) {
    for (final scale in [1.0, 1.5, 2.0]) {
      testWidgets('스크롤·SafeArea·확대 글씨 $size $scale', (t) async {
        await host(t, size: size, scale: scale);
        await t.ensureVisible(find.text('밀웜 4마리'));
        await t.pumpAndSettle();
        expect(t.takeException(), isNull);
        await tap(t, 'records_filter_memo');
        expect(find.text('아직 기록이 없어요'), findsOneWidget);
        expect(t.takeException(), isNull);
      });
    }
  }
}
