import 'package:flutter/material.dart';
import 'dart:ui' as ui;
import 'package:flutter_test/flutter_test.dart';
import 'package:tail_friends/core/design_system/design_system.dart';
import 'package:tail_friends/features/records/presentation/record_edit_screen.dart';
import 'package:tail_friends/features/records/presentation/record_sheet_controls.dart';
import 'package:tail_friends/record_edit_preview.dart' as preview;

Future<void> host(
  WidgetTester t, {
  Size size = const Size(390, 844),
  double scale = 1,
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
      home: const RecordEditScreen.preview(),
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
  testWidgets('고정된 기록 종류·날짜와 원본 안내 및 미연결 문구', (t) async {
    await host(t);
    for (final value in [
      '기록 수정',
      '급여',
      '· 기록 종류는 바꿀 수 없어요',
      '10월 16일 (금)',
      '먹이 종류',
      '개수',
      '안 먹음',
      '첫 마리부터 바로 사냥',
      '저장하면 다음 급여일과 경고를 다시 계산해요',
      '디자인 미리보기 · 실제 저장과 재계산은 실행되지 않아요.',
    ]) {
      expect(find.text(value), findsOneWidget);
    }
    expect(find.byType(RecordTypeTabs), findsNothing);
    expect(find.bySemanticsLabel('급여량 5마리'), findsOneWidget);
    await t.tap(find.text('10월 16일 (금)'));
    await t.pumpAndSettle();
    expect(find.byType(DatePickerDialog), findsNothing);
  });
  testWidgets('먹이 선택은 단일 로컬 선택', (t) async {
    await host(t);
    await tap(t, 'record_edit_food_1');
    expect(
      t
          .getSemantics(find.byKey(const ValueKey('record_edit_food_1')))
          .flagsCollection
          .isSelected,
      ui.Tristate.isTrue,
    );
    expect(
      t
          .getSemantics(find.byKey(const ValueKey('record_edit_food_0')))
          .flagsCollection
          .isSelected,
      ui.Tristate.isFalse,
    );
    await tap(t, 'record_edit_food_2');
    expect(
      t
          .getSemantics(find.byKey(const ValueKey('record_edit_food_2')))
          .flagsCollection
          .isSelected,
      ui.Tristate.isTrue,
    );
  });
  testWidgets('수량 증가·감소·음수 방지', (t) async {
    await host(t);
    await tap(t, 'record_edit_plus');
    expect(find.bySemanticsLabel('급여량 6마리'), findsOneWidget);
    for (var i = 0; i < 7; i++) {
      await tap(t, 'record_edit_minus');
    }
    expect(find.bySemanticsLabel('급여량 0마리'), findsOneWidget);
    await tap(t, 'record_edit_plus');
    expect(find.bySemanticsLabel('급여량 1마리'), findsOneWidget);
  });
  testWidgets('안 먹음 선택은 입력을 비활성화하고 해제하면 이전 값 보존', (t) async {
    await host(t);
    await tap(t, 'record_edit_food_1');
    await tap(t, 'record_edit_plus');
    await tap(t, 'record_edit_refused');
    expect(find.bySemanticsLabel('급여량 0마리'), findsOneWidget);
    expect(
      t
          .getSemantics(find.byKey(const ValueKey('record_edit_refused')))
          .flagsCollection
          .isToggled,
      ui.Tristate.isTrue,
    );
    expect(
      t
          .getSemantics(find.byKey(const ValueKey('record_edit_plus')))
          .flagsCollection
          .isEnabled,
      ui.Tristate.isFalse,
    );
    await tap(t, 'record_edit_refused');
    expect(find.bySemanticsLabel('급여량 6마리'), findsOneWidget);
    expect(
      t
          .getSemantics(find.byKey(const ValueKey('record_edit_food_1')))
          .flagsCollection
          .isSelected,
      ui.Tristate.isTrue,
    );
  });
  testWidgets('메모 수정과 저장은 안내만 표시하며 입력 유지', (t) async {
    await host(t);
    await t.ensureVisible(find.byType(TextField));
    await t.enterText(find.byType(TextField), '수정한 예시 메모');
    t.testTextInput.hide();
    await t.pumpAndSettle();
    await tap(t, 'record_edit_save');
    expect(
      find.text('UI 미리보기입니다. 실제 기록은 저장되지 않았으며 다음 급여일과 경고도 다시 계산하지 않았습니다.'),
      findsOneWidget,
    );
    expect(find.text('수정한 예시 메모'), findsOneWidget);
    expect(find.text('10월 16일 (금)'), findsOneWidget);
  });
  testWidgets('작은 화면 키보드에서도 메모와 저장 접근 가능', (t) async {
    await host(t, size: const Size(320, 640));
    t.view.viewInsets = const FakeViewPadding(bottom: 260);
    addTearDown(t.view.resetViewInsets);
    await t.pumpAndSettle();
    await t.ensureVisible(find.byType(TextField));
    await t.tap(find.byType(TextField));
    await t.enterText(find.byType(TextField), '키보드 예시');
    await t.pumpAndSettle();
    expect(
      find.byKey(const ValueKey('record_edit_save')).hitTestable(),
      findsOneWidget,
    );
    expect(t.takeException(), isNull);
  });
  testWidgets('미리보기 사전 안내 및 헤더 뒤로가기', (t) async {
    await t.pumpWidget(
      MaterialApp(theme: AppTheme.mist, home: const preview.PreviewHost()),
    );
    await t.pumpAndSettle();
    expect(find.textContaining('실제 기록 저장·수정'), findsOneWidget);
    await t.tap(find.text('미리보기 열기'));
    await t.pumpAndSettle();
    await tap(t, 'record_edit_back');
    expect(find.byType(RecordEditScreen), findsNothing);
  });
  testWidgets('시스템 뒤로가기 복귀', (t) async {
    await t.pumpWidget(
      MaterialApp(theme: AppTheme.mist, home: const preview.PreviewHost()),
    );
    await t.pumpAndSettle();
    await t.tap(find.text('미리보기 열기'));
    await t.pumpAndSettle();
    await t.binding.handlePopRoute();
    await t.pumpAndSettle();
    expect(find.byType(RecordEditScreen), findsNothing);
  });
  testWidgets('30px 수량 외형은 양쪽 끝에 정렬하고 44px 터치는 유지', (t) async {
    await host(t);
    for (final key in ['minus', 'plus']) {
      final target = find.byKey(ValueKey('record_edit_$key'));
      final visual = find
          .descendant(of: target, matching: find.byType(Container))
          .first;
      expect(t.getSize(visual), const Size(30, 30));
      expect(t.getSize(target).width, greaterThanOrEqualTo(44));
      if (key == 'minus') {
        expect(t.getTopLeft(visual).dx, t.getTopLeft(target).dx);
      } else {
        expect(t.getTopRight(visual).dx, t.getTopRight(target).dx);
      }
    }
  });
  testWidgets('수량·체크·저장·뒤로가기 터치 영역 44px 이상', (t) async {
    await host(t);
    for (final key in ['back', 'food_0', 'minus', 'plus', 'refused', 'save']) {
      final f = find.byKey(ValueKey('record_edit_$key'));
      await t.ensureVisible(f);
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
      testWidgets('overflow·스크롤·고정 저장 $size $scale', (t) async {
        await host(t, size: size, scale: scale);
        await t.ensureVisible(
          find.byKey(const ValueKey('record_edit_preview_note')),
        );
        await t.pumpAndSettle();
        expect(
          find.byKey(const ValueKey('record_edit_save')).hitTestable(),
          findsOneWidget,
        );
        expect(t.takeException(), isNull);
        await tap(t, 'record_edit_save');
        expect(t.takeException(), isNull);
      });
    }
  }
}
