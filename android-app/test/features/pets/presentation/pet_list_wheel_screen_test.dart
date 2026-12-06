import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tail_friends/core/design_system/design_system.dart';
import 'package:tail_friends/features/pets/presentation/pet_list_wheel_screen.dart';
import 'package:tail_friends/pet_list_wheel_preview.dart' as preview;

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
      home: const PetListWheelScreen.preview(),
    ),
  );
  await t.pumpAndSettle();
}

String selected(WidgetTester t) =>
    t.widget<Text>(find.byKey(const ValueKey('wheel_selected_name'))).data!;
void main() {
  testWidgets('선택 휠 탭을 흰색과 그림자로 강조하고 원호를 자르지 않는다', (t) async {
    await host(t);
    final selected = find.byKey(const ValueKey('wheel_mode_휠'));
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
    expect(decoration.boxShadow, isNotEmpty);
    expect(t.getSize(selected).height, greaterThanOrEqualTo(44));
    expect(
      t
          .widget<SingleChildScrollView>(
            find.byKey(const ValueKey('wheel_scroll')),
          )
          .clipBehavior,
      Clip.none,
    );
  });
  testWidgets('7개 한 글자 아바타와 기본 욱이 선택 및 탭 상태', (t) async {
    await host(t);
    expect(find.text('함께하는 친구 7마리'), findsOneWidget);
    expect(selected(t), '욱이');
    for (var i = 0; i < 7; i++) {
      expect(find.byKey(ValueKey('wheel_pet_$i')), findsOneWidget);
    }
    expect(find.text('급여 오늘 · 탈피 12일 전 · 52g'), findsOneWidget);
    expect(
      t
          .widget<AppBottomNavigation>(find.byType(AppBottomNavigation))
          .currentTab,
      AppTab.pets,
    );
  });
  testWidgets('로컬 탭 및 드래그는 선택만 변경한다', (t) async {
    await host(t);
    await t.tap(find.byKey(const ValueKey('wheel_pet_2')));
    await t.pumpAndSettle();
    expect(selected(t), '치토');
    await t.drag(
      find.byKey(const ValueKey('pet_wheel_drag')),
      const Offset(0, -70),
    );
    await t.pumpAndSettle();
    expect(selected(t), isNot('치토'));
    expect(find.byType(PetListWheelScreen), findsOneWidget);
  });
  testWidgets('목록 및 상세 버튼은 미연결 안내만 제공', (t) async {
    await host(t);
    await t.tap(find.byKey(const ValueKey('wheel_mode_목록')));
    await t.pumpAndSettle();
    expect(find.text('목록 보기는 별도 디자인 미리보기에서 확인해 주세요.'), findsOneWidget);
    await t.ensureVisible(find.byKey(const ValueKey('wheel_selected_card')));
    await t.tap(find.byKey(const ValueKey('wheel_selected_card')));
    await t.pumpAndSettle();
    expect(find.text('개체 상세 연결은 준비 중입니다.'), findsOneWidget);
  });
  testWidgets('안내 후 진입·시스템 뒤로가기', (t) async {
    await t.pumpWidget(
      MaterialApp(theme: AppTheme.mist, home: const preview.PreviewHost()),
    );
    await t.pumpAndSettle();
    expect(find.text('디자인 미리보기'), findsOneWidget);
    await t.tap(find.text('미리보기 열기'));
    await t.pumpAndSettle();
    await t.binding.handlePopRoute();
    await t.pumpAndSettle();
    expect(find.byType(PetListWheelScreen), findsNothing);
  });
  for (final size in [
    const Size(390, 844),
    const Size(360, 800),
    const Size(320, 640),
  ]) {
    for (final scale in [1.0, 1.5, 2.0]) {
      testWidgets('반응형 휠 및 확대 목록 $size × $scale', (t) async {
        await host(t, size: size, scale: scale);
        await t.ensureVisible(
          find.byKey(const ValueKey('wheel_selected_card')),
        );
        await t.pumpAndSettle();
        expect(t.takeException(), isNull);
      });
    }
  }
}
