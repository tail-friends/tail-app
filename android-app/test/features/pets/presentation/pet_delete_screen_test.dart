import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tail_friends/core/design_system/design_system.dart';
import 'package:tail_friends/features/auth/presentation/login_screen.dart';
import 'package:tail_friends/features/pets/presentation/pet_delete_screen.dart';
import 'package:tail_friends/pet_delete_preview.dart';

Finder k(String id) => find.byKey(ValueKey(id));
Future<void> open(
  WidgetTester t, {
  Size size = const Size(390, 844),
  double scale = 1,
  Widget home = const PetDeleteScreen.preview(),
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

  testWidgets('character edit pill stays at the trailing edge at design size', (
    t,
  ) async {
    await open(t);
    final edit = t.getRect(k('character_edit'));
    expect(edit.right, closeTo(390 - 24 - 17, 1));
    expect(edit.height, greaterThanOrEqualTo(44));
  });

  testWidgets('static fields and cancel/reopen preserve example data', (
    t,
  ) async {
    await open(t);
    expect(find.text('욱이'), findsOneWidget);
    await t.ensureVisible(k('cancel_delete'));
    await t.tap(k('cancel_delete'));
    await t.pumpAndSettle();
    expect(k('confirmation'), findsNothing);
    await t.tap(k('reopen'));
    await t.pumpAndSettle();
    expect(k('confirmation'), findsOneWidget);
    expect(find.text('욱이'), findsOneWidget);
  });
  testWidgets('delete never changes examples and double click opens once', (
    t,
  ) async {
    await open(t);
    await t.ensureVisible(k('delete'));
    final gesture = t.widget<GestureDetector>(k('delete'));
    gesture.onTap!();
    gesture.onTap!();
    await t.pumpAndSettle();
    expect(find.byType(AlertDialog), findsOneWidget);
    expect(
      find.text('삭제 기능은 아직 연결되지 않았습니다. 실제 개체·사진·일정·기록은 변경되지 않았습니다.'),
      findsOneWidget,
    );
    await t.tap(find.text('확인'));
    await t.pumpAndSettle();
    expect(k('confirmation'), findsOneWidget);
    expect(find.text('욱이'), findsOneWidget);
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
        final back = t.getSize(k('back'));
        expect(back.width, greaterThanOrEqualTo(44));
        expect(back.height, greaterThanOrEqualTo(44));
      });
    }
  }
  testWidgets(
    'preview notice, cancellation, duplicate entry and Android back',
    (t) async {
      await open(t, home: const PetDeleteScreenPreviewHost());
      expect(find.text(petDeleteScreenPreviewNotice), findsOneWidget);
      await t.tap(find.text('취소'));
      await t.pumpAndSettle();
      expect(find.byType(PetDeleteScreen), findsNothing);
      final c = t.element(find.byType(LoginScreen));
      final pending = showPetDeleteScreenPreview(c);
      await showPetDeleteScreenPreview(c);
      await t.pumpAndSettle();
      expect(find.byType(AlertDialog), findsOneWidget);
      await t.tap(find.text('미리보기 열기'));
      await t.pumpAndSettle();
      await showPetDeleteScreenPreview(c);
      expect(find.byType(PetDeleteScreen), findsOneWidget);
      await t.binding.handlePopRoute();
      await t.pumpAndSettle();
      await pending;
      expect(find.byType(LoginScreen), findsOneWidget);
    },
  );
  testWidgets('direct back safely returns to login', (t) async {
    await open(t);
    await t.tap(k('back'));
    await t.pumpAndSettle();
    expect(find.byType(LoginScreen), findsOneWidget);
  });
}
