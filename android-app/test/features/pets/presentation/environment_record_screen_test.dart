import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tail_friends/core/design_system/design_system.dart';
import 'package:tail_friends/features/auth/presentation/login_screen.dart';
import 'package:tail_friends/features/pets/presentation/environment_record_screen.dart';
import 'package:tail_friends/environment_record_preview.dart';

Finder k(String id) => find.byKey(ValueKey(id));
Future<void> open(
  WidgetTester t, {
  Size size = const Size(390, 844),
  double scale = 1,
  Widget home = const EnvironmentRecordScreen.preview(),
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
  testWidgets('environment hint follows the original 270px text width', (
    t,
  ) async {
    await open(t);
    final hint = find.text('쿨존이 낮아서 캐릭터가 웅크리고 있어요. 적당해지면 바스킹 바위로 올라가요.');
    expect(t.getSize(hint).width, 270);
  });
  setUpAll(() async {
    await (FontLoader(
      'Jua',
    )..addFont(rootBundle.load('assets/fonts/Jua-Regular.ttf'))).load();
  });

  testWidgets(
    'original readings, fixed warning and local edits do not calculate health',
    (t) async {
      await open(t);
      for (final value in ['31.5', '22.0', '38']) {
        expect(find.text(value), findsOneWidget);
      }
      expect(find.text('적정 범위 안'), findsNWidgets(2));
      expect(find.text('적정 24–27°C'), findsOneWidget);
      await t.enterText(k('value_1'), '25.0');
      await t.pumpAndSettle();
      t.testTextInput.hide();
      await t.pumpAndSettle();
      expect(find.text('25.0'), findsOneWidget);
      expect(find.text('적정 24–27°C'), findsOneWidget);
      await t.ensureVisible(k('save'));
      final save = t.widget<AppButton>(k('save'));
      save.onPressed!();
      save.onPressed!();
      await t.pumpAndSettle();
      expect(find.byType(AlertDialog), findsOneWidget);
      expect(find.text('UI 미리보기입니다. 실제 기록은 저장되지 않았습니다.'), findsOneWidget);
      await t.tap(find.text('확인'));
      await t.pumpAndSettle();
      expect(find.text('25.0'), findsOneWidget);
    },
  );
  testWidgets('close returns safely to login', (t) async {
    await open(t);
    await t.tap(k('close'));
    await t.pumpAndSettle();
    expect(find.byType(LoginScreen), findsOneWidget);
  });
  testWidgets('barrier and system back cancel preview', (t) async {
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
      await open(t, home: const EnvironmentRecordScreenPreviewHost());
      expect(find.text(environmentRecordScreenPreviewNotice), findsOneWidget);
      await t.tap(find.text('취소'));
      await t.pumpAndSettle();
      expect(find.byType(EnvironmentRecordScreen), findsNothing);
      final c = t.element(find.byType(LoginScreen));
      final pending = showEnvironmentRecordScreenPreview(c);
      await showEnvironmentRecordScreenPreview(c);
      await t.pumpAndSettle();
      expect(find.byType(AlertDialog), findsOneWidget);
      await t.tap(find.text('미리보기 열기'));
      await t.pumpAndSettle();
      await showEnvironmentRecordScreenPreview(c);
      expect(find.byType(EnvironmentRecordScreen), findsOneWidget);
      await t.binding.handlePopRoute();
      await t.pumpAndSettle();
      await pending;
      expect(find.byType(LoginScreen), findsOneWidget);
    },
  );
}
