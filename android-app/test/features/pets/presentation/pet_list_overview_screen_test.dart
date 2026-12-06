import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tail_friends/core/design_system/design_system.dart';
import 'package:tail_friends/features/pets/presentation/pet_list_overview_screen.dart';
import 'package:tail_friends/pet_list_overview_preview.dart' as preview;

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
      home: const PetListOverviewScreen.preview(),
    ),
  );
  await t.pumpAndSettle();
}

void main() {
  testWidgets('7개 개체와 실제 시안 값 및 선택 탭', (t) async {
    await host(t);
    expect(find.text('등록순 · 7마리'), findsOneWidget);
    for (final name in ['욱이', '치토', '레오', '세라', '토토', '루비', '하루']) {
      expect(find.text(name), findsOneWidget);
    }
    expect(find.text('체중 12% 감소'), findsOneWidget);
    expect(find.text('휴면 중'), findsOneWidget);
    expect(find.text('53.4g'), findsOneWidget);
    expect(
      t
          .widget<AppBottomNavigation>(find.byType(AppBottomNavigation))
          .currentTab,
      AppTab.pets,
    );
  });
  testWidgets('하단 고정·목록 스크롤·미연결 동작', (t) async {
    await host(t);
    final before = t.getTopLeft(find.byType(AppBottomNavigation));
    await t.ensureVisible(find.byKey(const ValueKey('pet_overview_6')));
    await t.pumpAndSettle();
    expect(t.getTopLeft(find.byType(AppBottomNavigation)), before);
    await t.tap(find.byKey(const ValueKey('pet_overview_6')));
    await t.pumpAndSettle();
    expect(
      find.text('개체 상세 연결은 준비 중입니다. 실제 개체 정보는 조회하지 않았습니다.'),
      findsOneWidget,
    );
  });
  testWidgets('휠 보기는 다른 화면을 임의 구현하지 않고 안내한다', (t) async {
    await host(t);
    await t.tap(find.byKey(const ValueKey('pet_list_loading_mode_wheel')));
    await t.pumpAndSettle();
    expect(find.text('휠 보기는 별도 디자인 미리보기에서 확인해 주세요.'), findsOneWidget);
    expect(find.text('등록순 · 7마리'), findsOneWidget);
  });
  testWidgets('미리보기 안내와 시스템 뒤로가기', (t) async {
    await t.pumpWidget(
      MaterialApp(theme: AppTheme.mist, home: const preview.PreviewHost()),
    );
    await t.pumpAndSettle();
    expect(find.text('디자인 미리보기'), findsOneWidget);
    await t.tap(find.text('미리보기 열기'));
    await t.pumpAndSettle();
    await t.binding.handlePopRoute();
    await t.pumpAndSettle();
    expect(find.byType(PetListOverviewScreen), findsNothing);
  });
  for (final size in [
    const Size(390, 844),
    const Size(360, 800),
    const Size(320, 640),
  ]) {
    for (final scale in [1.0, 1.5, 2.0]) {
      testWidgets('반응형 스크롤 $size × $scale', (t) async {
        await host(t, size: size, scale: scale);
        await t.ensureVisible(find.byKey(const ValueKey('pet_overview_6')));
        await t.pumpAndSettle();
        expect(t.takeException(), isNull);
      });
    }
  }
}
