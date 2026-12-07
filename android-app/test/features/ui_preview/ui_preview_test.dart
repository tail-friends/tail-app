import 'dart:convert';
import 'dart:io';
import 'dart:ui' show Tristate;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tail_friends/core/debug_preview/ui_preview_navigation.dart';
import 'package:tail_friends/core/design_system/design_system.dart';
import 'package:tail_friends/features/ui_preview/ui_preview_catalog.dart';
import 'package:tail_friends/ui_preview.dart';

Future<void> tick(WidgetTester t) async {
  for (var i = 0; i < 8; i++) {
    await t.pump(const Duration(milliseconds: 100));
  }
}

Future<void> host(
  WidgetTester t,
  String id, {
  double scale = 1,
  Size? size,
  bool integrated = false,
  List<String>? opened,
}) async {
  t.view.devicePixelRatio = 1;
  t.view.physicalSize =
      size ?? (scale == 1 ? const Size(390, 844) : const Size(320, 640));
  t.view.padding = const FakeViewPadding(top: 24, bottom: 24);
  await t.pumpWidget(
    MaterialApp(
      theme: AppTheme.mist,
      builder: (c, child) => MediaQuery(
        data: MediaQuery.of(c).copyWith(textScaler: TextScaler.linear(scale)),
        child: integrated
            ? UiPreviewNavigationScope(
                ids: uiPreviewCatalog.map((e) => e.id).toSet(),
                open: (c, id) async {
                  opened?.add(id);
                },
                child: child!,
              )
            : child!,
      ),
      home: Builder(
        builder: uiPreviewCatalog.singleWhere((e) => e.id == id).builder,
      ),
    ),
  );
  await tick(t);
  final allow = find.text('미리보기 열기');
  if (allow.hitTestable().evaluate().isNotEmpty) {
    await t.tap(allow.hitTestable().last);
    await tick(t);
  }
}

void main() {
  test('카탈로그는 등록된 Figma 89개와 정확히 일치한다', () {
    final registry = jsonDecode(
      File('../project-status/data/designs.json').readAsStringSync(),
    );
    final rows = registry is List ? registry : registry['designs'] as List;
    final ids = rows.map((dynamic e) => e['figma_number']).toSet();
    expect(uiPreviewCatalog.map((e) => e.id).toSet(), ids);
    expect(uiPreviewCatalog.length, 89);
  });

  for (final entry in uiPreviewCatalog) {
    for (final size in [
      const Size(390, 844),
      const Size(360, 800),
      const Size(320, 640),
    ]) {
      for (final scale in [1.0, 1.5, 2.0]) {
        testWidgets(
          '${entry.id} ${entry.title}: ${size.width}×${size.height} 글자 $scale',
          (t) async {
            addTearDown(t.view.resetPhysicalSize);
            addTearDown(t.view.resetDevicePixelRatio);
            addTearDown(t.view.resetPadding);
            await host(t, entry.id, scale: scale, size: size);
            // Visit the bottom as well; offscreen content must remain layout-safe.
            for (final e in find.byType(Scrollable).evaluate().toList()) {
              if (!e.mounted) continue;
              final scroll = (e as StatefulElement).state as ScrollableState;
              if (scroll.position.hasContentDimensions &&
                  scroll.position.maxScrollExtent.isFinite &&
                  axisDirectionToAxis(scroll.axisDirection) == Axis.vertical) {
                scroll.position.jumpTo(scroll.position.maxScrollExtent);
              }
            }
            await tick(t);
            // Framework exceptions are deliberately not consumed: report full diagnostics.
            await t.pumpWidget(const SizedBox());
            await tick(t);
            expect(t.takeException(), isNull);
          },
        );
      }
    }
  }

  testWidgets('통합 미리보기는 안내 확인 전 진입을 막고 검색·진입·복귀한다', (t) async {
    t.view.devicePixelRatio = 1;
    t.view.physicalSize = const Size(390, 844);
    addTearDown(t.view.resetPhysicalSize);
    addTearDown(t.view.resetDevicePixelRatio);
    await t.pumpWidget(const UiPreviewApp());
    await tick(t);
    expect(
      t
          .widget<ListTile>(find.byKey(const ValueKey('ui_preview_entry_01')))
          .enabled,
      false,
    );
    await t.tap(find.byKey(const ValueKey('ui_preview_accept')));
    await t.enterText(find.byKey(const ValueKey('ui_preview_search')), '계정 관리');
    await tick(t);
    final entry = find.byKey(const ValueKey('ui_preview_entry_09-3'));
    await t.ensureVisible(entry);
    await t.tap(entry);
    await tick(t);
    expect(find.text('로그인 정보'), findsOneWidget);
    await t.binding.handlePopRoute();
    await tick(t);
    expect(find.byType(UiPreviewGallery), findsOneWidget);
    expect(t.takeException(), isNull);
  });

  testWidgets('점검 목록도 작은 화면·큰 글자에서 스크롤하고 진입할 수 있다', (t) async {
    t.view.devicePixelRatio = 1;
    t.view.physicalSize = const Size(320, 640);
    t.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(t.view.resetPhysicalSize);
    addTearDown(t.view.resetDevicePixelRatio);
    addTearDown(t.platformDispatcher.clearTextScaleFactorTestValue);
    await t.pumpWidget(const UiPreviewApp());
    await tick(t);
    final accept = find.byKey(const ValueKey('ui_preview_accept'));
    await t.ensureVisible(accept);
    await t.tap(accept);
    final search = find.byKey(const ValueKey('ui_preview_search'));
    await t.ensureVisible(search);
    await t.enterText(search, '09-17');
    await tick(t);
    final entry = find.byKey(const ValueKey('ui_preview_entry_09-17'));
    await t.ensureVisible(entry);
    await t.tap(entry);
    await tick(t);
    expect(find.text('PDF 리포트'), findsOneWidget);
    expect(t.takeException(), isNull);
  });

  for (final flow in [
    ('02', 'home_feeding_cta', '04'),
    ('02', 'home_weight_card', '05-3'),
    ('02', 'home_shed_card', '05-4'),
    ('02', 'home_all_records_button', '08'),
    ('06-0', 'pet_overview_0', '05'),
    ('06-0', 'pet_list_loading_mode_wheel', '06'),
    ('06', 'wheel_selected_card', '05'),
    ('05', 'pet_detail_action_feed', '05-a'),
    ('05', 'pet_detail_action_shed', '05-4'),
    ('05', 'pet_detail_action_weight', '05-3'),
    ('05', 'pet_detail_action_drop', '05-e'),
    ('05', 'pet_detail_action_thermo_small', '05-f'),
    ('05', 'pet_detail_manage_성장 앨범', '13'),
    ('05', 'pet_detail_manage_합사 보기', '12-3'),
    ('05', 'pet_detail_manage_번식 기록', '16'),
    ('05', 'pet_detail_manage_쿨링(휴면) 모드', '05-g'),
    ('07', 'care_period_주간', '07-1'),
    ('07-1', 'weekly_period_오늘', '07'),
    ('14', 'add', '14-1'),
    ('11', 'health_tab_1', '11-0'),
    ('11', 'health_tab_2', '11-3'),
    ('11', 'health_tab_3', '11-4'),
    ('11', 'health_action_사육 가이드', '15'),
    ('11', 'health_action_진료 기록', '11-2'),
    ('11-0', 'photo_tab_0', '11'),
    ('11-3', 'vet_list_tab_3', '11-4'),
    ('11-4', 'environment_tab_2', '11-3'),
    ('09', 'profile_menu_일정 · 재고', '14'),
    ('09', 'profile_menu_건강 관리', '11'),
    ('12', 'decor_item_1', '12-4'),
  ]) {
    testWidgets('${flow.$1} ${flow.$2} 실제 탭 → ${flow.$3}', (t) async {
      t.view.devicePixelRatio = 1;
      t.view.physicalSize = const Size(390, 844);
      addTearDown(t.view.resetPhysicalSize);
      addTearDown(t.view.resetDevicePixelRatio);
      final opened = <String>[];
      await t.pumpWidget(
        MaterialApp(
          theme: AppTheme.mist,
          builder: (c, child) => UiPreviewNavigationScope(
            ids: uiPreviewCatalog.map((e) => e.id).toSet(),
            open: (c, id) async {
              opened.add(id);
            },
            child: child!,
          ),
          home: Builder(
            builder: uiPreviewCatalog
                .singleWhere((e) => e.id == flow.$1)
                .builder,
          ),
        ),
      );
      await tick(t);
      final target = find.byKey(ValueKey(flow.$2));
      await t.ensureVisible(target);
      await tick(t);
      await t.tap(target);
      await tick(t);
      expect(opened, [flow.$3]);
      expect(t.takeException(), isNull);
    });
  }

  testWidgets('캘린더는 월 이동·날짜 선택·예시 오늘 복귀를 로컬 UI에서 처리한다', (t) async {
    addTearDown(t.view.resetPhysicalSize);
    addTearDown(t.view.resetDevicePixelRatio);
    addTearDown(t.view.resetPadding);
    await host(t, '07-2', integrated: true);
    await t.tap(find.byTooltip('다음 달'));
    await tick(t);
    expect(find.text('2026년 11월'), findsOneWidget);
    expect(find.byKey(const ValueKey('calendar_day_31')), findsNothing);
    await t.tap(find.byKey(const ValueKey('calendar_day_15')));
    await tick(t);
    expect(find.text('11월 15일 · 디자인 예시'), findsOneWidget);
    expect(find.text('53.4g · +1.4g'), findsNothing);
    await t.tap(find.byKey(const ValueKey('calendar_today')));
    await tick(t);
    expect(find.text('2026년 10월'), findsOneWidget);
    expect(find.text('10월 20일 화요일'), findsOneWidget);
    expect(t.takeException(), isNull);
  });

  testWidgets('사육장 테마·카테고리 선택은 저장 없이 UI만 바꾸고 재진입 시 초기화한다', (t) async {
    addTearDown(t.view.resetPhysicalSize);
    addTearDown(t.view.resetDevicePixelRatio);
    addTearDown(t.view.resetPadding);
    final semantics = t.ensureSemantics();
    await host(t, '12', integrated: true);
    final theme = find.byKey(const ValueKey('decor_theme_1'));
    await t.ensureVisible(theme);
    await t.tap(theme);
    await tick(t);
    expect(t.getSemantics(theme).flagsCollection.isSelected, Tristate.isTrue);
    final category = find.byKey(const ValueKey('decor_category_0'));
    await t.ensureVisible(category);
    await t.tap(category);
    await tick(t);
    expect(find.text('이 카테고리의 아이템 미리보기는 준비 중입니다.'), findsOneWidget);
    await t.pumpWidget(const SizedBox());
    await host(t, '12', integrated: true);
    expect(find.byKey(const ValueKey('decor_item_0')), findsOneWidget);
    semantics.dispose();
  });

  testWidgets('통합 화면 진입 중복 방지 및 중첩 이동 후 뒤로가기', (t) async {
    await t.pumpWidget(const UiPreviewApp());
    await tick(t);
    await t.tap(find.byKey(const ValueKey('ui_preview_accept')));
    await t.enterText(find.byKey(const ValueKey('ui_preview_search')), '02 ·');
    // Search by the exact screen title rather than matching numbered variants.
    await t.enterText(find.byKey(const ValueKey('ui_preview_search')), '02 홈');
    await tick(t);
    final entry = find.byKey(const ValueKey('ui_preview_entry_02'));
    await t.ensureVisible(entry);
    final repeat = t.widget<ListTile>(entry).onTap!;
    await t.tap(entry);
    repeat();
    await tick(t);
    final cta = find.byKey(const ValueKey('home_feeding_cta'));
    await t.ensureVisible(cta);
    await t.tap(cta);
    await tick(t);
    expect(find.text('기록 추가'), findsOneWidget);
    await t.binding.handlePopRoute(); // Sheet.
    await tick(t);
    await t.binding.handlePopRoute(); // Preview host.
    await tick(t);
    expect(find.byKey(const ValueKey('home_feeding_cta')), findsOneWidget);
    await t.binding.handlePopRoute(); // Home, no duplicate route remains.
    await tick(t);
    expect(find.byType(UiPreviewGallery), findsOneWidget);
    expect(t.takeException(), isNull);
  });
}
