import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tail_friends/core/design_system/design_system.dart';
import 'package:tail_friends/core/design_system/widgets/app_glass_surface.dart';
import 'package:tail_friends/features/auth/presentation/login_screen.dart';
import 'package:tail_friends/features/health/presentation/vet_visit_record_screen.dart';
import 'package:tail_friends/main.dart';
import 'package:tail_friends/vet_visit_record_preview.dart';

Finder key(String id) => find.byKey(ValueKey('vet_record_$id'));
Finder appField(String label) => find.byWidgetPredicate(
  (widget) => widget is AppTextField && widget.label == label,
);
Finder field(String label) =>
    find.descendant(of: appField(label), matching: find.byType(TextFormField));
const examples = [
  ('병원명', '해든 특수동물병원'),
  ('방문일', '2026.10.18'),
  ('증상', '체중 감소, 활동량 저하'),
  ('진단', '경미한 장내 기생충'),
  ('처방', '구충제 5일분'),
  ('다음 방문일', '2026.11.01'),
];

Future<void> open(
  WidgetTester tester, {
  Size size = const Size(390, 844),
  double scale = 1,
  Widget home = const VetVisitRecordScreen.preview(),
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

Future<void> edit(WidgetTester tester, String label, String value) async {
  await tester.ensureVisible(field(label));
  await tester.enterText(field(label), value);
  await tester.testTextInput.receiveAction(TextInputAction.done);
  FocusManager.instance.primaryFocus?.unfocus();
  await tester.pumpAndSettle();
}

Future<void> save(WidgetTester tester) async {
  if (find.byType(SnackBar).evaluate().isNotEmpty) {
    await tester.pump(const Duration(seconds: 5));
    await tester.pumpAndSettle();
  }
  await tester.tap(key('save'));
  await tester.pumpAndSettle();
}

class Entry extends StatelessWidget {
  const Entry({super.key});
  @override
  Widget build(BuildContext context) => Scaffold(
    body: TextButton(
      onPressed: () => showVetVisitRecordPreview(context),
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
    'six reusable fields, original values and Figma baseline geometry',
    (tester) async {
      await open(tester);
      expect(find.byType(AppTextField), findsNWidgets(6));
      for (final e in examples) {
        final widget = tester.widget<AppTextField>(appField(e.$1));
        expect(widget.controller!.text, e.$2);
        expect(widget.labelSpacing, 6);
        final surface = find.descendant(
          of: appField(e.$1),
          matching: find.byType(AppGlassSurface),
        );
        expect(tester.getSize(surface), const Size(342, 49));
        expect(
          tester.widget<AppGlassSurface>(surface).borderRadius,
          BorderRadius.circular(12),
        );
      }
      expect(
        tester.getRect(key('header')),
        const Rect.fromLTWH(24, 58, 342, 44),
      );
      expect(
        tester.getRect(
          find.descendant(
            of: appField('병원명'),
            matching: find.byType(AppGlassSurface),
          ),
        ),
        const Rect.fromLTWH(24, 140, 342, 49),
      );
      expect(
        tester.getRect(key('schedule_card')),
        const Rect.fromLTWH(24, 557, 342, 63),
      );
      expect(
        tester.getRect(key('save')),
        const Rect.fromLTWH(24, 757, 342, 50),
      );
      expect(find.text('필수'), findsOneWidget);
      expect(find.text('다음 방문일 하루 전에 알려드려요'), findsOneWidget);
      expect(find.text('9:41'), findsNothing);
    },
  );
  testWidgets(
    'all text fields edit locally; repeated save only notifies and preserves content',
    (tester) async {
      await open(tester);
      for (final (label, value) in [
        ('병원명', '테스트 병원'),
        ('증상', '테스트 증상'),
        ('진단', '예시 입력'),
        ('처방', '처방 예시'),
        ('방문일', '2024.02.29'),
        ('다음 방문일', '2024.03.01'),
      ]) {
        await edit(tester, label, value);
        expect(
          tester.widget<AppTextField>(appField(label)).controller!.text,
          value,
        );
      }
      await save(tester);
      await save(tester);
      expect(find.text(vetVisitSaveNotice), findsOneWidget);
      expect(
        tester.widget<AppTextField>(appField('진단')).controller!.text,
        '예시 입력',
      );
    },
  );
  testWidgets(
    'visit date required and impossible dates block save, including non-leap days',
    (tester) async {
      await open(tester);
      await edit(tester, '방문일', '');
      await save(tester);
      expect(find.text('방문일을 입력해 주세요.'), findsOneWidget);
      expect(find.text(vetVisitSaveNotice), findsNothing);
      for (final value in [
        '2026-10-18',
        '2026.2.03',
        '2026.13.01',
        '2026.02.29',
        '2026.04.31',
        '0000.01.01',
      ]) {
        await edit(tester, '방문일', value);
        await save(tester);
        expect(
          tester.widget<AppTextField>(appField('방문일')).errorText,
          isNotNull,
        );
        expect(find.text(vetVisitSaveNotice), findsNothing);
      }
      await edit(tester, '방문일', '2024.02.29');
      await save(tester);
      expect(find.text(vetVisitSaveNotice), findsOneWidget);
    },
  );
  testWidgets(
    'optional next date accepts blank but rejects invalid nonempty date',
    (tester) async {
      await open(tester);
      await edit(tester, '다음 방문일', '2026.11.31');
      await save(tester);
      expect(
        tester.widget<AppTextField>(appField('다음 방문일')).errorText,
        isNotNull,
      );
      expect(find.text(vetVisitSaveNotice), findsNothing);
      await edit(tester, '다음 방문일', '');
      await save(tester);
      expect(find.text(vetVisitSaveNotice), findsOneWidget);
    },
  );
  testWidgets(
    'switch starts on, toggles through semantics, retains 40x24 visual and 44px target',
    (tester) async {
      final handle = tester.ensureSemantics();
      await open(tester);
      final node = tester.getSemantics(key('schedule_switch'));
      expect(
        node.getSemanticsData().flagsCollection.isToggled,
        ui.Tristate.isTrue,
      );
      expect(tester.getSize(key('schedule_switch')), const Size(44, 44));
      final image = find.descendant(
        of: key('schedule_switch'),
        matching: find.byType(Image),
      );
      expect(tester.getSize(image), const Size(40, 24));
      node.owner!.performAction(node.id, ui.SemanticsAction.tap);
      await tester.pump();
      expect(
        tester
            .getSemantics(key('schedule_switch'))
            .getSemanticsData()
            .flagsCollection
            .isToggled,
        ui.Tristate.isFalse,
      );
      await save(tester);
      expect(find.text(vetVisitSaveNotice), findsOneWidget);
      expect(
        tester
            .getSemantics(key('schedule_switch'))
            .getSemanticsData()
            .flagsCollection
            .isToggled,
        ui.Tristate.isFalse,
      );
      handle.dispose();
    },
  );
  testWidgets(
    'notice, cancellation, duplicate entry guard, back and reset on reentry',
    (tester) async {
      await open(tester, home: const Entry());
      await tester.tap(find.text('열기'));
      await tester.tap(find.text('열기'), warnIfMissed: false);
      await tester.pumpAndSettle();
      expect(find.text(vetVisitPreviewNotice), findsOneWidget);
      expect(find.byType(VetVisitRecordScreen), findsNothing);
      await tester.tap(find.text('취소'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('열기'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('미리보기 열기'));
      await tester.pumpAndSettle();
      await edit(tester, '병원명', '임시 병원');
      await tester.ensureVisible(key('back'));
      await tester.tap(key('back'));
      await tester.pumpAndSettle();
      expect(find.byType(Entry), findsOneWidget);
      await tester.tap(find.text('열기'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('미리보기 열기'));
      await tester.pumpAndSettle();
      expect(
        tester.widget<AppTextField>(appField('병원명')).controller!.text,
        '해든 특수동물병원',
      );
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(find.byType(Entry), findsOneWidget);
    },
  );
  testWidgets('standalone gate safely returns to login', (tester) async {
    await open(tester, home: const VetVisitRecordPreviewHost());
    expect(find.text(vetVisitPreviewNotice), findsOneWidget);
    await tester.tap(find.text('미리보기 열기'));
    await tester.pumpAndSettle();
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.byType(LoginScreen), findsOneWidget);
  });
  for (final size in [
    const Size(390, 844),
    const Size(360, 800),
    const Size(320, 640),
  ]) {
    for (final scale in [1.0, 1.5, 2.0]) {
      testWidgets('responsive $size text $scale scroll and keyboard', (
        tester,
      ) async {
        await open(tester, size: size, scale: scale);
        expect(tester.takeException(), isNull);
        final button = tester.getRect(key('save'));
        await tester.ensureVisible(field('다음 방문일'));
        await tester.pumpAndSettle();
        expect(tester.getRect(key('save')), button);
        tester.view.viewInsets = const FakeViewPadding(bottom: 260);
        addTearDown(tester.view.resetViewInsets);
        await tester.pumpAndSettle();
        await tester.showKeyboard(field('다음 방문일'));
        await tester.ensureVisible(field('다음 방문일'));
        await tester.pumpAndSettle();
        final input = tester.getRect(field('다음 방문일'));
        expect(input.bottom, lessThanOrEqualTo(size.height - 260));
        expect(tester.takeException(), isNull);
        expect(
          tester.getRect(key('save')).right,
          lessThanOrEqualTo(size.width - 24),
        );
      });
    }
  }
  testWidgets(
    'AppTextField default spacing stays 8px and normal login remains unchanged',
    (tester) async {
      await open(
        tester,
        home: const Scaffold(body: AppTextField(label: '기존 입력')),
      );
      final label = tester.getRect(find.text('기존 입력'));
      final surface = tester.getRect(find.byType(AppGlassSurface));
      expect(surface.top - label.bottom, 8);
      await tester.pumpWidget(const TailFriendsApp());
      await tester.pumpAndSettle();
      expect(find.byType(LoginScreen), findsOneWidget);
    },
  );
}
