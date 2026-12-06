import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tail_friends/core/design_system/design_system.dart';
import 'package:tail_friends/features/auth/presentation/login_screen.dart';
import 'package:tail_friends/features/pets/presentation/cleaning_stool_screen.dart';
import 'package:tail_friends/cleaning_stool_preview.dart';

Finder k(String id) => find.byKey(ValueKey(id));
Future<void> open(
  WidgetTester t, {
  Size size = const Size(390, 844),
  double scale = 1,
  Widget home = const CleaningStoolScreen.preview(),
}) async {
  t.view.physicalSize = size;
  t.view.devicePixelRatio = 1;
  t.view.padding = const FakeViewPadding(top: 54, bottom: 24);
  t.view.viewPadding = const FakeViewPadding(top: 54, bottom: 24);
  addTearDown(t.view.resetPhysicalSize);
  addTearDown(t.view.resetDevicePixelRatio);
  addTearDown(t.view.resetPadding);
  addTearDown(t.view.resetViewPadding);
  await t.pumpWidget(
    MaterialApp(
      theme: AppTheme.mist,
      builder: (c, ch) => MediaQuery(
        data: MediaQuery.of(c).copyWith(textScaler: TextScaler.linear(scale)),
        child: ch!,
      ),
      home: home,
    ),
  );
  await t.pumpAndSettle();
}

void main() {
  setUpAll(() async {
    await (FontLoader(
      'Jua',
    )..addFont(rootBundle.load('assets/fonts/Jua-Regular.ttf'))).load();
  });

  testWidgets(
    'scope and stool choices, memo counter and no save side effects',
    (t) async {
      await open(t);
      expect(find.text('청소 · 배변'), findsOneWidget);
      expect(find.text('은신처 이끼 교체'), findsOneWidget);
      await t.tap(k('scope_1'));
      await t.tap(k('stool_1'));
      await t.pumpAndSettle();
      await t.enterText(find.byType(TextField), '메모 변경');
      await t.pumpAndSettle();
      t.testTextInput.hide();
      await t.pumpAndSettle();
      await t.ensureVisible(k('save'));
      final save = t.widget<AppButton>(k('save'));
      save.onPressed!();
      save.onPressed!();
      await t.pumpAndSettle();
      expect(find.byType(AlertDialog), findsOneWidget);
      expect(find.text('UI 미리보기입니다. 실제 기록은 저장되지 않았습니다.'), findsOneWidget);
      await t.tap(find.text('확인'));
      await t.pumpAndSettle();
      expect(find.text('메모 변경'), findsOneWidget);
    },
  );
  testWidgets('memo limits input to200 characters', (t) async {
    await open(t);
    await t.enterText(find.byType(TextField), '가' * 201);
    await t.pumpAndSettle();
    expect(
      t.widget<TextField>(find.byType(TextField)).controller!.text.length,
      200,
    );
  });
  testWidgets('X closes preview safely', (t) async {
    await open(t);
    await t.tap(k('close'));
    await t.pumpAndSettle();
    expect(find.byType(LoginScreen), findsOneWidget);
  });
  testWidgets('outside and Android back dismiss without records', (t) async {
    await open(t);
    await t.tapAt(const Offset(5, 65));
    await t.pumpAndSettle();
    expect(find.byType(LoginScreen), findsOneWidget);
    await open(t);
    await t.binding.handlePopRoute();
    await t.pumpAndSettle();
    expect(find.byType(LoginScreen), findsOneWidget);
  });

  for (final size in [
    const Size(390, 844),
    const Size(360, 800),
    const Size(320, 640),
  ]) {
    for (final scale in [1.0, 1.5, 2.0]) {
      testWidgets('responsive $size / $scale', (t) async {
        await open(t, size: size, scale: scale);
        expect(t.takeException(), isNull);
        await t.drag(k('content_scroll'), const Offset(0, -1800));
        await t.pumpAndSettle();
        expect(t.takeException(), isNull);
        final back = t.getSize(k('close'));
        expect(back.width, greaterThanOrEqualTo(44));
        expect(back.height, greaterThanOrEqualTo(44));
      });
    }
  }
  testWidgets(
    'preview notice, cancellation, duplicate entry and Android back',
    (t) async {
      await open(t, home: const CleaningStoolScreenPreviewHost());
      expect(find.text(cleaningStoolScreenPreviewNotice), findsOneWidget);
      await t.tap(find.text('취소'));
      await t.pumpAndSettle();
      expect(find.byType(CleaningStoolScreen), findsNothing);
      final c = t.element(find.byType(LoginScreen));
      final pending = showCleaningStoolScreenPreview(c);
      await showCleaningStoolScreenPreview(c);
      await t.pumpAndSettle();
      expect(find.byType(AlertDialog), findsOneWidget);
      await t.tap(find.text('미리보기 열기'));
      await t.pumpAndSettle();
      await showCleaningStoolScreenPreview(c);
      expect(find.byType(CleaningStoolScreen), findsOneWidget);
      await t.binding.handlePopRoute();
      await t.pumpAndSettle();
      await pending;
      expect(find.byType(LoginScreen), findsOneWidget);
    },
  );
}
