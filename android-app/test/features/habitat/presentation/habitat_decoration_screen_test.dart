import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tail_friends/core/design_system/design_system.dart';
import 'package:tail_friends/features/auth/presentation/login_screen.dart';
import 'package:tail_friends/features/habitat/presentation/habitat_decoration_screen.dart';
import 'package:tail_friends/habitat_decoration_preview.dart';
import 'package:tail_friends/main.dart';

Finder key(String id) => find.byKey(ValueKey('decor_$id'));

Future<void> open(
  WidgetTester tester, {
  Size size = const Size(390, 844),
  double scale = 1,
  Widget home = const HabitatDecorationScreen.preview(),
}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  tester.view.padding = const FakeViewPadding(top: 54, bottom: 24);
  tester.view.viewPadding = const FakeViewPadding(top: 54, bottom: 24);
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
  addTearDown(tester.view.resetPadding);
  addTearDown(tester.view.resetViewPadding);
  await tester.pumpWidget(
    MaterialApp(
      theme: AppTheme.mist,
      builder: (context, child) => MediaQuery(
        data: MediaQuery.of(
          context,
        ).copyWith(textScaler: TextScaler.linear(scale)),
        child: child!,
      ),
      home: home,
    ),
  );
  await tester.pumpAndSettle();
}

class Entry extends StatelessWidget {
  const Entry({super.key});
  @override
  Widget build(BuildContext context) => Scaffold(
    body: TextButton(
      onPressed: () => showHabitatDecorationPreview(context),
      child: const Text('열기'),
    ),
  );
}

void main() {
  setUpAll(() async {
    await (FontLoader(
      'Jua',
    )..addFont(rootBundle.load('assets/fonts/Jua-Regular.ttf'))).load();
  });

  testWidgets(
    'Figma baseline layout, sample values, item order and fixed action',
    (tester) async {
      await open(tester);
      expect(
        tester.getRect(key('header')),
        const Rect.fromLTWH(24, 58, 342, 44),
      );
      expect(
        tester.getRect(key('habitat')),
        const Rect.fromLTWH(24, 120, 342, 230),
      );
      expect(tester.getTopLeft(key('themes')), const Offset(24, 368));
      expect(
        tester.getRect(key('categories')),
        const Rect.fromLTWH(24, 418, 342, 44),
      );
      expect(
        tester.getRect(key('item_0')),
        const Rect.fromLTWH(24, 478, 167, 114),
      );
      expect(
        tester.getRect(key('item_1')),
        const Rect.fromLTWH(199, 478, 167, 118),
      );
      expect(
        tester.getRect(key('item_2')),
        const Rect.fromLTWH(24, 604, 167, 118),
      );
      expect(
        tester.getRect(key('item_3')),
        const Rect.fromLTWH(199, 604, 167, 118),
      );
      expect(
        tester.getRect(key('apply')),
        const Rect.fromLTWH(24, 760, 342, 50),
      );
      for (final value in [
        '사육장 꾸미기',
        '1,240P',
        '장식 3/20',
        '사막 · 평소',
        '모래 동굴',
        '보유',
        '코르크 은신처',
        '300P',
        '돌 은신처',
        '450P',
        '반쪽 통나무',
        '2,000P',
      ]) {
        expect(find.text(value), findsOneWidget);
      }
      final opacity = find.descendant(
        of: key('item_3'),
        matching: find.byType(Opacity),
      );
      expect(tester.widget<Opacity>(opacity).opacity, 0.55);
      expect(
        tester.getSize(key('empty_character')),
        const Size(58.177, 64.765),
      );
      expect(
        find.descendant(
          of: key('empty_character'),
          matching: find.byType(Image),
        ),
        findsNothing,
      );
    },
  );

  testWidgets(
    'all original local SVGs are nonempty and in their exact design slots',
    (tester) async {
      await open(tester);
      const slots = {
        'photo': ('photo', Size(28, 24), Offset(181, 223)),
        'rock': ('rock', Size(70, 34), Offset(254, 288)),
        'plant': ('plant', Size(40, 60), Offset(58, 260)),
        'placed_cave': ('cave', Size(80, 44), Offset(144, 296)),
        'cave': ('cave', Size(80, 44), Offset(67.5, 489)),
        'cork': ('cork', Size(80, 44), Offset(242.5, 491)),
        'stone': ('stone', Size(80, 44), Offset(67.5, 617)),
        'log': ('log', Size(80, 44), Offset(242.5, 617)),
      };
      for (final slot in slots.entries) {
        final f = key('asset_${slot.key}');
        expect(tester.getSize(f), slot.value.$2);
        expect(tester.getTopLeft(f), slot.value.$3);
        final svg = tester.widget<SvgPicture>(f);
        expect(
          (svg.bytesLoader as SvgAssetLoader).assetName,
          'assets/images/habitat_decoration_${slot.value.$1}.svg',
        );
        expect(
          (await rootBundle.load(
            'assets/images/habitat_decoration_${slot.value.$1}.svg',
          )).lengthInBytes,
          greaterThan(0),
        );
      }
      expect(
        (await rootBundle.load(
          'assets/images/health_photo_result_background.png',
        )).lengthInBytes,
        greaterThan(0),
      );
      final back = find.descendant(
        of: key('back'),
        matching: find.byType(SvgPicture),
      );
      expect(tester.getSize(back), const Size(16, 16));
      expect(
        (tester.widget<SvgPicture>(back).bytesLoader as SvgAssetLoader)
            .assetName,
        'assets/icons/terms_chevron_left.svg',
      );
      expect(
        tester.getRect(key('selection')),
        const Rect.fromLTWH(139, 290, 90, 54),
      );
    },
  );

  testWidgets('selected semantics and all controls have minimum 44px targets', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    try {
      await open(tester);
      for (final label in [
        '사막 · 평소, 디자인 예시',
        '은신처, 디자인 예시',
        '모래 동굴, 보유, 디자인 예시, 구매 미연결',
      ]) {
        expect(
          tester
              .getSemantics(find.bySemanticsLabel(label))
              .flagsCollection
              .isSelected,
          ui.Tristate.isTrue,
        );
      }
      expect(
        find.bySemanticsLabel('Figma 예시 사육장. 캐릭터 영역은 비어 있습니다.'),
        findsOneWidget,
      );
      for (final label in [
        '뒤로가기',
        '사막 · 평소, 디자인 예시',
        '은신처, 디자인 예시',
        '모래 동굴, 보유, 디자인 예시, 구매 미연결',
      ]) {
        expect(
          tester
              .getSemantics(find.bySemanticsLabel(label))
              .getSemanticsData()
              .hasAction(ui.SemanticsAction.tap),
          isTrue,
          reason: label,
        );
      }
      for (final id in [
        'back',
        'apply',
        for (var i = 0; i < 5; i++) 'theme_$i',
        for (var i = 0; i < 4; i++) 'category_$i',
        for (var i = 0; i < 4; i++) 'item_$i',
      ]) {
        final size = tester.getSize(key(id));
        expect(size.width, greaterThanOrEqualTo(44), reason: id);
        expect(size.height, greaterThanOrEqualTo(44), reason: id);
      }
    } finally {
      semantics.dispose();
    }
  });

  testWidgets(
    'every theme, category, item and apply action only gives a notice',
    (tester) async {
      await open(tester);
      for (final id in [
        for (var i = 0; i < 5; i++) 'theme_$i',
        for (var i = 0; i < 4; i++) 'category_$i',
        for (var i = 0; i < 4; i++) 'item_$i',
        'apply',
      ]) {
        await tester.ensureVisible(key(id));
        await tester.pumpAndSettle();
        await tester.tap(key(id));
        await tester.pumpAndSettle();
        expect(
          find.text(habitatDecorationUnavailableNotice),
          findsOneWidget,
          reason: id,
        );
        expect(find.text('1,240P'), findsOneWidget);
        expect(find.text('장식 3/20'), findsOneWidget);
        expect(find.text('보유'), findsOneWidget);
        await tester.pump(const Duration(seconds: 5));
        await tester.pumpAndSettle();
      }
      expect(find.byType(HabitatDecorationScreen), findsOneWidget);
    },
  );

  testWidgets(
    'notice cancel and duplicate guard persist until preview route closes',
    (tester) async {
      await open(tester, home: const Entry());
      final ctx = tester.element(find.text('열기'));
      final first = showHabitatDecorationPreview(ctx);
      await showHabitatDecorationPreview(ctx);
      await tester.pumpAndSettle();
      expect(find.byType(AlertDialog), findsOneWidget);
      expect(find.text(habitatDecorationPreviewNotice), findsOneWidget);
      await tester.tap(find.text('취소'));
      await tester.pumpAndSettle();
      await first;
      expect(find.byType(HabitatDecorationScreen), findsNothing);
      final next = showHabitatDecorationPreview(ctx);
      await tester.pumpAndSettle();
      await tester.tap(find.text('미리보기 열기'));
      await tester.pumpAndSettle();
      await showHabitatDecorationPreview(ctx);
      await tester.pumpAndSettle();
      expect(find.byType(AlertDialog), findsNothing);
      expect(find.byType(HabitatDecorationScreen), findsOneWidget);
      await tester.tap(key('back'));
      await tester.pumpAndSettle();
      await next;
      expect(find.text('열기'), findsOneWidget);
    },
  );

  testWidgets('standalone notice and Android back return safely to login', (
    tester,
  ) async {
    await open(tester, home: const HabitatDecorationPreviewHost());
    expect(find.text(habitatDecorationPreviewNotice), findsOneWidget);
    await tester.tap(find.text('미리보기 열기'));
    await tester.pumpAndSettle();
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.byType(LoginScreen), findsOneWidget);
    expect(find.byType(HabitatDecorationScreen), findsNothing);
  });

  testWidgets(
    'direct preview back returns to login, never reports a saved habitat',
    (tester) async {
      await open(tester);
      await tester.tap(key('apply'));
      await tester.pumpAndSettle();
      await tester.tap(key('back'));
      await tester.pumpAndSettle();
      expect(find.byType(LoginScreen), findsOneWidget);
      expect(find.text(habitatDecorationUnavailableNotice), findsNothing);
    },
  );

  for (final size in [
    const Size(390, 844),
    const Size(360, 800),
    const Size(320, 640),
  ]) {
    for (final scale in [1.0, 1.5, 2.0]) {
      testWidgets('scroll, fixed CTA and no overflow at $size / $scale', (
        tester,
      ) async {
        await open(tester, size: size, scale: scale);
        final button = tester.getRect(key('apply'));
        expect(button.bottom, lessThanOrEqualTo(size.height - 24));
        expect(button.left, 24);
        expect(tester.takeException(), isNull);
        await tester.drag(key('scroll'), const Offset(0, -1400));
        await tester.pumpAndSettle();
        expect(key('reward_example').hitTestable(), findsOneWidget);
        expect(tester.getRect(key('apply')), button);
        expect(tester.takeException(), isNull);
        await tester.tap(key('apply'));
        await tester.pumpAndSettle();
        expect(find.text(habitatDecorationUnavailableNotice), findsOneWidget);
      });
    }
  }

  testWidgets('ordinary app retains login entry', (tester) async {
    await open(tester, home: const TailFriendsApp());
    expect(find.byType(LoginScreen), findsOneWidget);
    expect(find.byType(HabitatDecorationScreen), findsNothing);
  });
}
