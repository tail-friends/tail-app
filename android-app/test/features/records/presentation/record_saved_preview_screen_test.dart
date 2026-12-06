import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:tail_friends/core/design_system/design_system.dart';
import 'package:tail_friends/features/auth/presentation/login_screen.dart';
import 'package:tail_friends/features/home/presentation/home_screen.dart';
import 'package:tail_friends/features/records/presentation/record_saved_preview_screen.dart';
import 'package:tail_friends/record_saved_preview.dart';

Finder k(String key) => find.byKey(ValueKey(key));

Future<void> open(
  WidgetTester t, {
  Size size = const Size(390, 844),
  double scale = 1,
  Widget home = const RecordSavedPreviewScreen(),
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
      builder: (c, child) => MediaQuery(
        data: MediaQuery.of(c).copyWith(textScaler: TextScaler.linear(scale)),
        child: child!,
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
    'saved example reuses home and original static assets without creating records',
    (t) async {
      await open(t, size: const Size(390, 961));
      expect(find.byType(HomeScreen), findsOneWidget);
      for (final text in [
        '배부름',
        '냠냠, 잘 먹었어요',
        '다음 급여는 10월 24일이에요',
        '오늘 급여 완료 · 귀뚜라미 5마리',
        '급여 기록을 저장했어요',
      ]) {
        expect(find.text(text), findsOneWidget);
      }
      expect(find.byType(AppRecordRow), findsNWidgets(2));
      expect(t.getSize(k('home_hero_card')), const Size(342, 232));
      expect(t.getSize(k('home_avatar')), const Size(40, 40));
      expect(
        t.getRect(find.text('냠냠, 잘 먹었어요')).left,
        greaterThan(t.getRect(find.text('욱이')).right + 20),
      );
      expect(t.getSize(k('record_saved_toast')).height, 44);
      expect(
        t
            .widget<AppBottomNavigation>(find.byType(AppBottomNavigation))
            .currentTab,
        AppTab.habitat,
      );
      final assets = t
          .widgetList<SvgPicture>(find.byType(SvgPicture))
          .map((w) => w.bytesLoader)
          .whereType<SvgAssetLoader>()
          .map((l) => l.assetName)
          .toSet();
      expect(
        assets,
        containsAll([
          'assets/icons/record_saved_check.svg',
          'assets/icons/record_saved_status_dot.svg',
          'assets/icons/record_saved_sparkline.svg',
        ]),
      );
    },
  );

  testWidgets(
    'undo is a single informational dialog and static state remains unchanged',
    (t) async {
      await open(t);
      final undo = t.widget<GestureDetector>(k('record_saved_undo'));
      undo.onTap!();
      undo.onTap!();
      await t.pumpAndSettle();
      expect(find.byType(AlertDialog), findsOneWidget);
      expect(
        find.text('디자인 미리보기입니다. 실제 저장된 기록이 없어 되돌리기는 실행되지 않습니다.'),
        findsOneWidget,
      );
      await t.tap(find.text('확인'));
      await t.pumpAndSettle();
      expect(find.text('배부름'), findsOneWidget);
      expect(find.byType(AppRecordRow), findsNWidgets(2));
      expect(k('record_saved_toast'), findsOneWidget);
    },
  );

  for (final size in [
    const Size(390, 844),
    const Size(360, 800),
    const Size(320, 640),
  ]) {
    for (final scale in [1.0, 1.5, 2.0]) {
      testWidgets('scroll, toast, tabs and dialog $size/$scale', (t) async {
        await open(t, size: size, scale: scale);
        expect(t.takeException(), isNull);
        final toast = t.getRect(k('record_saved_toast'));
        final nav = t.getRect(k('home_bottom_navigation'));
        expect(toast.bottom, lessThanOrEqualTo(nav.top - 12));
        expect(toast.left, greaterThanOrEqualTo(24));
        expect(toast.right, lessThanOrEqualTo(size.width - 24));
        expect(
          t.getSize(k('record_saved_undo')).height,
          greaterThanOrEqualTo(44),
        );
        expect(
          t.getSize(k('record_saved_undo')).width,
          greaterThanOrEqualTo(44),
        );
        await t.drag(k('home_scroll_view'), const Offset(0, -1800));
        await t.pumpAndSettle();
        expect(t.getRect(k('home_bottom_navigation')), nav);
        expect(t.getRect(k('record_saved_toast')), toast);
        expect(t.takeException(), isNull);
        await t.tap(k('record_saved_undo'));
        await t.pumpAndSettle();
        expect(find.byType(AlertDialog), findsOneWidget);
        expect(t.takeException(), isNull);
        await t.binding.handlePopRoute();
        await t.pumpAndSettle();
      });
    }
  }

  testWidgets(
    'normal home and original home preview do not show a saved result',
    (t) async {
      await open(t, home: const HomeScreen());
      expect(find.text('욱이'), findsNothing);
      expect(k('record_saved_toast'), findsNothing);
      await open(t, home: const HomeScreen.preview());
      expect(find.text('배고파요'), findsOneWidget);
      expect(find.text('오늘 급여할 차례예요'), findsOneWidget);
      expect(k('record_saved_toast'), findsNothing);
      expect(t.getSize(k('home_hero_card')), const Size(342, 214));
    },
  );

  testWidgets('direct Android back safely returns to login', (t) async {
    await open(t);
    await t.binding.handlePopRoute();
    await t.pumpAndSettle();
    expect(find.byType(LoginScreen), findsOneWidget);
  });

  testWidgets(
    'preview notice may be cancelled without exposing static success',
    (t) async {
      await open(t, home: const RecordSavedPreviewHost());
      expect(find.text(recordSavedPreviewNotice), findsOneWidget);
      await t.tap(find.text('취소'));
      await t.pumpAndSettle();
      expect(find.byType(LoginScreen), findsOneWidget);
      expect(k('record_saved_toast'), findsNothing);
    },
  );

  testWidgets(
    'preview gate opens one saved example and back returns to login',
    (t) async {
      await open(t, home: const RecordSavedPreviewHost());
      await t.tap(find.text('미리보기 열기'));
      await t.pumpAndSettle();
      expect(find.byType(RecordSavedPreviewScreen), findsOneWidget);
      expect(k('record_saved_toast'), findsOneWidget);
      await t.binding.handlePopRoute();
      await t.pumpAndSettle();
      expect(find.byType(LoginScreen), findsOneWidget);
    },
  );
}
