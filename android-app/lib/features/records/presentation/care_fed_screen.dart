import '../../../core/debug_preview/ui_preview_navigation.dart';
import 'dart:math' as math;
import 'widgets/dial_asset_shadow.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_svg/flutter_svg.dart';
import '../../../core/design_system/design_system.dart';
import '../../../core/design_system/widgets/app_glass_surface.dart';
import '../../auth/presentation/login_screen.dart';

const careFedScreenPreviewNotice =
    '이 화면은 Figma 디자인 미리보기입니다. 개체·날짜·다음 급여까지 4일·방금·성공 문구는 정적 예시입니다. 실제 급여 기록 저장·되돌리기·날짜 계산·API·알림은 실행되지 않습니다.';
final _openNavigators = Expando<bool>();
Future<void> showCareFedScreenPreview(BuildContext context) async {
  if (!kDebugMode || !context.mounted) return;
  final nav = Navigator.of(context);
  if (_openNavigators[nav] == true) return;
  _openNavigators[nav] = true;
  try {
    final accepted = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        title: const Text('디자인 미리보기'),
        scrollable: true,
        content: const Text(careFedScreenPreviewNotice),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(c, false),
            child: const Text('취소'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(c, true),
            child: const Text('미리보기 열기'),
          ),
        ],
      ),
    );
    if (accepted != true || !context.mounted || !nav.mounted) return;
    final route = MaterialPageRoute<void>(
      builder: (_) => const CareFedScreen.preview(),
    );
    await nav.push(route);
    await route.completed;
  } finally {
    _openNavigators[nav] = false;
  }
}

class CareFedScreen extends StatefulWidget {
  const CareFedScreen.preview({super.key});
  @override
  State<CareFedScreen> createState() => _PreviewState();
}

class _PreviewState extends State<CareFedScreen> {
  final _messenger = GlobalKey<ScaffoldMessengerState>();
  bool _leaving = false;

  TextStyle _text(double size, [Color color = const Color(0xFF2B2A26)]) =>
      AppTypography.bodyRegular.copyWith(
        fontFamily: 'Jua',
        fontSize: size,
        height:
            (size == 11
                ? 14
                : size == 13
                ? 19
                : size == 14
                ? 20
                : size == 16
                ? 22
                : size + 4) /
            size,
        color: color,
        letterSpacing: size == 14 ? -0.2 : 0,
      );
  void _notice([String message = '아직 연결되지 않은 디자인 미리보기 기능입니다.']) {
    _messenger.currentState
      ?..removeCurrentSnackBar()
      ..showSnackBar(
        SnackBar(behavior: SnackBarBehavior.floating, content: Text(message)),
      );
  }

  void _back() {
    if (_leaving) return;
    _leaving = true;
    _messenger.currentState?.removeCurrentSnackBar();
    final nav = Navigator.of(context);
    if (nav.canPop()) {
      nav.pop();
    } else {
      nav.pushReplacement<void, void>(
        MaterialPageRoute(builder: (_) => const LoginScreen()),
      );
    }
  }

  Widget _glass(
    Widget child, {
    EdgeInsetsGeometry padding = EdgeInsets.zero,
    double radius = 22,
    Gradient? gradient,
  }) => AppGlassSurface(
    borderRadius: BorderRadius.circular(radius),
    padding: padding,
    gradient: gradient ?? AppColors.glassSoftGradient,
    child: child,
  );

  Widget _header() => ConstrainedBox(
    key: const ValueKey('header'),
    constraints: const BoxConstraints(minHeight: 44),
    child: Row(
      children: [
        Stack(
          alignment: Alignment.center,
          children: [
            Positioned(
              left: 0,
              right: 0,
              child: SizedBox(
                key: const ValueKey('period_surface'),
                height: math.max(
                  36,
                  MediaQuery.textScalerOf(context).scale(16) + 20,
                ),
                child: _glass(const SizedBox.expand(), radius: 999),
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [_period('오늘', true), _period('주간', false)],
              ),
            ),
          ],
        ),
        const Spacer(),
        Semantics(
          button: true,
          label: UiPreviewNavigationScope.maybeOf(context) == null
              ? '달력 미연결 안내'
              : '케어 캘린더 미리보기',
          child: GestureDetector(
            key: const ValueKey('calendar'),
            onTap: () => openUiPreviewOr(
              context,
              '07-2',
              () => _notice('달력은 아직 연결되지 않았습니다.'),
            ),
            behavior: HitTestBehavior.opaque,
            child: SizedBox.square(
              dimension: 44,
              child: Center(
                child: _glass(
                  SizedBox.square(
                    dimension: 36,
                    child: Center(child: _asset('imgIconCalendar', 16, 16)),
                  ),
                  radius: 999,
                ),
              ),
            ),
          ),
        ),
      ],
    ),
  );
  @override
  Widget build(BuildContext context) {
    if (!kDebugMode) return const LoginScreen();
    return PopScope(
      canPop: Navigator.of(context).canPop(),
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _back();
      },
      child: AnnotatedRegion<SystemUiOverlayStyle>(
        value: const SystemUiOverlayStyle(
          statusBarColor: Colors.transparent,
          statusBarIconBrightness: Brightness.dark,
          systemNavigationBarColor: Colors.transparent,
          systemNavigationBarIconBrightness: Brightness.dark,
        ),
        child: ScaffoldMessenger(
          key: _messenger,
          child: Scaffold(
            backgroundColor: const Color(0xFFFAF7F0),
            body: Stack(
              fit: StackFit.expand,
              children: [
                Image.asset(
                  'assets/images/care_fed_background.png',
                  fit: BoxFit.cover,
                  excludeFromSemantics: true,
                ),
                SafeArea(
                  child: Padding(
                    padding: EdgeInsets.fromLTRB(
                      24,
                      math.max(4, 58 - MediaQuery.paddingOf(context).top),
                      24,
                      0,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        _header(),
                        const SizedBox(height: 16),
                        Expanded(
                          child: SingleChildScrollView(
                            key: const ValueKey('content_scroll'),
                            padding: const EdgeInsets.only(bottom: 18),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                Text(
                                  '욱이가 배불러요\n다음 급여는 10월 24일',
                                  style: _text(19).copyWith(
                                    height: 26 / 19,
                                    letterSpacing: -.4,
                                  ),
                                ),
                                const SizedBox(height: 8),
                                Wrap(
                                  spacing: 12,
                                  runSpacing: 6,
                                  children: [
                                    _legend('급여', 'imgEllipse'),
                                    _legend('탈피', 'imgEllipse1'),
                                    _legend('체중', 'imgEllipse2'),
                                  ],
                                ),
                                const SizedBox(height: 58),
                                _dial(),
                                const SizedBox(height: 10),
                                _summary(),
                                const SizedBox(height: 12),
                                AppButton(
                                  key: const ValueKey('records'),
                                  label: '기록 보기',
                                  backgroundColor: const Color(0xFF2F6B57),
                                  textStyle: _text(14, Colors.white),
                                  onPressed: () => openUiPreviewOr(
                                    context,
                                    '08',
                                    () => _notice('기록 보기는 아직 연결되지 않았습니다.'),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                        AppBottomNavigation(
                          currentTab: AppTab.records,
                          labelStyle: _text(10).copyWith(height: 13 / 10),
                          labelMaxLines: 2,
                          iconAssets: const {
                            AppTab.habitat:
                                'assets/images/care_fed_imgIconHome.svg',
                            AppTab.records:
                                'assets/images/care_fed_imgIconRecord.svg',
                            AppTab.pets:
                                'assets/images/care_fed_imgIconEgg.svg',
                            AppTab.profile:
                                'assets/images/care_fed_imgIconUser.svg',
                          },
                          onTabSelected: (_) => _notice('탭 이동은 아직 연결되지 않았습니다.'),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _asset(String name, double w, double h) => DialAssetShadow(
    assetName: name,
    child: SvgPicture.asset(
      'assets/images/care_fed_$name.svg',
      width: w,
      height: h,
      excludeFromSemantics: true,
    ),
  );
  Widget _period(String label, bool selected) => Semantics(
    button: true,
    selected: selected,
    label: label,
    onTap: () => _periodTap(label),
    excludeSemantics: true,
    child: GestureDetector(
      key: ValueKey(label),
      behavior: HitTestBehavior.opaque,
      onTap: () => _periodTap(label),
      child: SizedBox(
        height: math.max(44, MediaQuery.textScalerOf(context).scale(16) + 20),
        child: Center(
          child: Container(
            decoration: BoxDecoration(
              color: selected ? Colors.white : Colors.transparent,
              borderRadius: BorderRadius.circular(999),
              border: selected
                  ? Border.all(color: const Color(0xE6E6E1D6))
                  : null,
              boxShadow: selected
                  ? const [
                      BoxShadow(
                        color: Color(0x193D2E1F),
                        offset: Offset(0, 2),
                        blurRadius: 8,
                      ),
                    ]
                  : [],
            ),
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
            child: Text(
              label,
              style: _text(
                12,
                selected ? const Color(0xFF2B2A26) : const Color(0xFF736E65),
              ).copyWith(height: 16 / 12),
            ),
          ),
        ),
      ),
    ),
  );
  void _periodTap(String label) {
    if (label == '주간') {
      openUiPreviewOr(context, '07-1', () => _notice('주간 화면은 아직 연결되지 않았습니다.'));
    } else {
      _notice('현재 오늘의 정적 디자인 예시를 보고 있습니다.');
    }
  }

  Widget _legend(String name, String asset) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      _asset(asset, 6, 6),
      const SizedBox(width: 5),
      Text(
        name,
        style: _text(11, const Color(0xFF6B675E)).copyWith(height: 14 / 11),
      ),
    ],
  );
  Widget _dial() => LayoutBuilder(
    builder: (c, box) {
      final side = math.min(340.0, box.maxWidth);
      return Center(
        child: SizedBox.square(
          dimension: side,
          child: FittedBox(
            child: SizedBox.square(
              dimension: 340,
              child: Stack(
                clipBehavior: Clip.none,
                children: [
                  Positioned(
                    left: -24,
                    top: 0,
                    child: _asset('imgDialGlass', 388, 388),
                  ),
                  Positioned(
                    left: 192.4198763885498,
                    top: 31.62962010717392,
                    child: _asset('layer_6376', 2.39017, 8.88017),
                  ),
                  Positioned(
                    left: 203.65989357910155,
                    top: 34.26986948738098,
                    child: _asset('layer_6377', 3.07024, 8.73025),
                  ),
                  Positioned(
                    left: 169.2,
                    top: 29.1996,
                    child: _asset('layer_6374', 1.6, 13.6),
                  ),
                  Positioned(
                    left: 180.99999217987062,
                    top: 30.030280716228486,
                    child: _asset('layer_6375', 1.70006, 8.97006),
                  ),
                  Positioned(
                    left: 214.64985588378906,
                    top: 37.93992063045502,
                    child: _asset('layer_6378', 3.73028, 8.52027),
                  ),
                  Positioned(
                    left: 245.2101561126709,
                    top: 54.8202347530365,
                    child: _asset('layer_6381', 5.59008, 7.55009),
                  ),
                  Positioned(
                    left: 235.5,
                    top: 48.25968422336578,
                    child: _asset('layer_6380', 5.00017, 7.92017),
                  ),
                  Positioned(
                    left: 225.28975256347655,
                    top: 42.6197508392334,
                    child: _asset('layer_6379', 4.38024, 8.25024),
                  ),
                  Positioned(
                    left: 254.34988416290284,
                    top: 62.24979191284179,
                    child: _asset('layer_6382', 6.14002, 7.13002),
                  ),
                  Positioned(
                    left: 270.61978671875,
                    top: 79.50987600975037,
                    child: _asset('layer_6384', 7.13003, 6.14003),
                  ),
                  Positioned(
                    left: 262.8399705276489,
                    top: 70.50997318649291,
                    child: _asset('layer_6383', 6.65001, 6.65),
                  ),
                  Positioned(
                    left: 277.630240814209,
                    top: 89.20014551620483,
                    child: _asset('layer_6385', 7.55007, 5.59009),
                  ),
                  Positioned(
                    left: 283.8196925598144,
                    top: 99.5,
                    child: _asset('layer_6386', 7.92015, 5.00017),
                  ),
                  Positioned(
                    left: 293.5399292755127,
                    top: 121.61986752929687,
                    child: _asset('layer_6388', 8.52026, 3.73027),
                  ),
                  Positioned(
                    left: 289.1297548828125,
                    top: 110.32976223754883,
                    child: _asset('layer_6387', 8.25024, 4.38024),
                  ),
                  Positioned(
                    left: 296.9998682891846,
                    top: 133.26988471679687,
                    child: _asset('layer_6389', 8.73026, 3.07025),
                  ),
                  Positioned(
                    left: 299.4896099243164,
                    top: 145.18988066101073,
                    child: _asset('layer_6390', 8.88017, 2.39017),
                  ),
                  Positioned(
                    left: 301.0002809234619,
                    top: 157.29999523162843,
                    child: _asset('layer_6391', 8.97006, 1.70006),
                  ),
                  Positioned(
                    left: 297.1996,
                    top: 169.2,
                    child: _asset('layer_6392', 13.6, 1.6),
                  ),
                  Positioned(
                    left: 301.0002809234619,
                    top: 180.99999217987062,
                    child: _asset('layer_6393', 8.97006, 1.70006),
                  ),
                  Positioned(
                    left: 299.4896099243164,
                    top: 192.4198763885498,
                    child: _asset('layer_6394', 8.88017, 2.39017),
                  ),
                  Positioned(
                    left: 296.9998682891846,
                    top: 203.65989357910155,
                    child: _asset('layer_6395', 8.73026, 3.07024),
                  ),
                  Positioned(
                    left: 293.5399292755127,
                    top: 214.64985588378906,
                    child: _asset('layer_6396', 8.52026, 3.73028),
                  ),
                  Positioned(
                    left: 289.1297548828125,
                    top: 225.28975256347655,
                    child: _asset('layer_6397', 8.25024, 4.38024),
                  ),
                  Positioned(
                    left: 283.8196925598144,
                    top: 235.5,
                    child: _asset('layer_6398', 7.92015, 5.00017),
                  ),
                  Positioned(
                    left: 262.8399705276489,
                    top: 262.8399705276489,
                    child: _asset('layer_6401', 6.65001, 6.65001),
                  ),
                  Positioned(
                    left: 270.61978671875,
                    top: 254.34988416290284,
                    child: _asset('layer_6400', 7.13003, 6.14002),
                  ),
                  Positioned(
                    left: 277.630240814209,
                    top: 245.2101561126709,
                    child: _asset('layer_6399', 7.55007, 5.59008),
                  ),
                  Positioned(
                    left: 254.34988416290284,
                    top: 270.61978671875,
                    child: _asset('layer_6402', 6.14002, 7.13003),
                  ),
                  Positioned(
                    left: 235.5,
                    top: 283.8196925598144,
                    child: _asset('layer_6404', 5.00017, 7.92015),
                  ),
                  Positioned(
                    left: 225.28975256347655,
                    top: 289.1297548828125,
                    child: _asset('layer_6405', 4.38024, 8.25024),
                  ),
                  Positioned(
                    left: 245.2101561126709,
                    top: 277.630240814209,
                    child: _asset('layer_6403', 5.59008, 7.55007),
                  ),
                  Positioned(
                    left: 214.64985588378906,
                    top: 293.5399292755127,
                    child: _asset('layer_6406', 3.73028, 8.52026),
                  ),
                  Positioned(
                    left: 203.65989357910155,
                    top: 296.9998682891846,
                    child: _asset('layer_6407', 3.07024, 8.73026),
                  ),
                  Positioned(
                    left: 180.99999217987062,
                    top: 301.0002809234619,
                    child: _asset('layer_6409', 1.70006, 8.97006),
                  ),
                  Positioned(
                    left: 192.4198763885498,
                    top: 299.4896099243164,
                    child: _asset('layer_6408', 2.39017, 8.88017),
                  ),
                  Positioned(
                    left: 169.2,
                    top: 297.1996,
                    child: _asset('layer_6410', 1.6, 13.6),
                  ),
                  Positioned(
                    left: 157.29999523162843,
                    top: 301.0002809234619,
                    child: _asset('layer_6411', 1.70006, 8.97006),
                  ),
                  Positioned(
                    left: 145.18988066101073,
                    top: 299.4896099243164,
                    child: _asset('layer_6412', 2.39017, 8.88017),
                  ),
                  Positioned(
                    left: 133.26988471679687,
                    top: 296.9998682891846,
                    child: _asset('layer_6413', 3.07025, 8.73026),
                  ),
                  Positioned(
                    left: 121.61986752929687,
                    top: 293.5399292755127,
                    child: _asset('layer_6414', 3.73027, 8.52026),
                  ),
                  Positioned(
                    left: 110.32976223754883,
                    top: 289.1297548828125,
                    child: _asset('layer_6415', 4.38024, 8.25024),
                  ),
                  Positioned(
                    left: 99.5,
                    top: 283.8196925598144,
                    child: _asset('layer_6416', 5.00017, 7.92015),
                  ),
                  Positioned(
                    left: 89.20014551620483,
                    top: 277.630240814209,
                    child: _asset('layer_6417', 5.59009, 7.55007),
                  ),
                  Positioned(
                    left: 79.50987600975037,
                    top: 270.61978671875,
                    child: _asset('layer_6418', 6.14003, 7.13003),
                  ),
                  Positioned(
                    left: 70.50997318649291,
                    top: 262.8399705276489,
                    child: _asset('layer_6419', 6.65, 6.65001),
                  ),
                  Positioned(
                    left: 62.24979191284179,
                    top: 254.34988416290284,
                    child: _asset('layer_6420', 7.13002, 6.14002),
                  ),
                  Positioned(
                    left: 54.8202347530365,
                    top: 245.2101561126709,
                    child: _asset('layer_6421', 7.55009, 5.59008),
                  ),
                  Positioned(
                    left: 48.25968422336578,
                    top: 235.5,
                    child: _asset('layer_6422', 7.92017, 5.00017),
                  ),
                  Positioned(
                    left: 42.6197508392334,
                    top: 225.28975256347655,
                    child: _asset('layer_6423', 8.25024, 4.38024),
                  ),
                  Positioned(
                    left: 37.93992063045502,
                    top: 214.64985588378906,
                    child: _asset('layer_6424', 8.52027, 3.73028),
                  ),
                  Positioned(
                    left: 34.26986948738098,
                    top: 203.65989357910155,
                    child: _asset('layer_6425', 8.73025, 3.07024),
                  ),
                  Positioned(
                    left: 31.62962010717392,
                    top: 192.4198763885498,
                    child: _asset('layer_6426', 8.88017, 2.39017),
                  ),
                  Positioned(
                    left: 30.030280716228486,
                    top: 180.99999217987062,
                    child: _asset('layer_6427', 8.97006, 1.70006),
                  ),
                  Positioned(
                    left: 29.1996,
                    top: 169.2,
                    child: _asset('layer_6428', 13.6, 1.6),
                  ),
                  Positioned(
                    left: 30.030280716228486,
                    top: 157.29999523162843,
                    child: _asset('layer_6429', 8.97006, 1.70006),
                  ),
                  Positioned(
                    left: 31.62962010717392,
                    top: 145.18988066101073,
                    child: _asset('layer_6430', 8.88017, 2.39017),
                  ),
                  Positioned(
                    left: 34.26986948738098,
                    top: 133.26988471679687,
                    child: _asset('layer_6431', 8.73025, 3.07025),
                  ),
                  Positioned(
                    left: 37.93992063045502,
                    top: 121.61986752929687,
                    child: _asset('layer_6432', 8.52027, 3.73027),
                  ),
                  Positioned(
                    left: 42.6197508392334,
                    top: 110.32976223754883,
                    child: _asset('layer_6433', 8.25024, 4.38024),
                  ),
                  Positioned(
                    left: 54.8202347530365,
                    top: 89.20014551620483,
                    child: _asset('layer_6435', 7.55009, 5.59009),
                  ),
                  Positioned(
                    left: 48.25968422336578,
                    top: 99.5,
                    child: _asset('layer_6434', 7.92017, 5.00017),
                  ),
                  Positioned(
                    left: 62.24979191284179,
                    top: 79.50987600975037,
                    child: _asset('layer_6436', 7.13002, 6.14003),
                  ),
                  Positioned(
                    left: 70.50997318649291,
                    top: 70.50997318649291,
                    child: _asset('layer_6437', 6.65, 6.65),
                  ),
                  Positioned(
                    left: 79.50987600975037,
                    top: 62.24979191284179,
                    child: _asset('layer_6438', 6.14003, 7.13002),
                  ),
                  Positioned(
                    left: 99.5,
                    top: 48.25968422336578,
                    child: _asset('layer_6440', 5.00017, 7.92017),
                  ),
                  Positioned(
                    left: 89.20014551620483,
                    top: 54.8202347530365,
                    child: _asset('layer_6439', 5.59009, 7.55009),
                  ),
                  Positioned(
                    left: 133.26988471679687,
                    top: 34.26986948738098,
                    child: _asset('layer_6443', 3.07025, 8.73025),
                  ),
                  Positioned(
                    left: 110.32976223754883,
                    top: 42.6197508392334,
                    child: _asset('layer_6441', 4.38024, 8.25024),
                  ),
                  Positioned(
                    left: 157.29999523162843,
                    top: 30.030280716228486,
                    child: _asset('layer_6445', 1.70006, 8.97006),
                  ),
                  Positioned(
                    left: 169.2,
                    top: 29.1996,
                    child: _asset('layer_6446', 1.6, 13.6),
                  ),
                  Positioned(
                    left: 121.61986752929687,
                    top: 37.93992063045502,
                    child: _asset('layer_6442', 3.73027, 8.52027),
                  ),
                  Positioned(
                    left: 145.18988066101073,
                    top: 31.62962010717392,
                    child: _asset('layer_6444', 2.39017, 8.88017),
                  ),
                  Positioned(
                    left: 152.99984484863282,
                    top: 47.00004408493042,
                    child: _asset('layer_6447', 59.6811, 37.0411),
                  ),
                  Positioned(
                    left: 54,
                    top: 68,
                    child: _asset('imgDialCore', 232, 232),
                  ),
                  for (final tick in [
                    (163.5, 1.0, '0'),
                    (326.5, 163.0, '1일'),
                    (-5.5, 163.0, '3일'),
                    (160.5, 325.0, '2일'),
                  ])
                    Positioned(
                      left: tick.$1,
                      top: tick.$2,
                      child: Text(
                        tick.$3,
                        style: _text(
                          11,
                          const Color(0xFF736E65),
                        ).copyWith(height: 14 / 11),
                      ),
                    ),
                  Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          '다음 급여까지',
                          style: _text(
                            15,
                            const Color(0xFF736E65),
                          ).copyWith(height: 19 / 15),
                        ),
                        const SizedBox(height: 4),
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          crossAxisAlignment: CrossAxisAlignment.baseline,
                          textBaseline: TextBaseline.alphabetic,
                          children: [
                            Text(
                              '4',
                              style: _text(
                                28,
                              ).copyWith(height: 32 / 28, letterSpacing: -1),
                            ),
                            const SizedBox(width: 2),
                            Text(
                              '일',
                              style: _text(
                                12,
                                const Color(0xFF6B675E),
                              ).copyWith(height: 16 / 12),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      );
    },
  );
  Widget _info(String label, String value) => _glass(
    Column(
      children: [
        Text(
          label,
          textAlign: TextAlign.center,
          style: _text(11, const Color(0xFF736E65)).copyWith(height: 14 / 11),
        ),
        Text(
          value,
          textAlign: TextAlign.center,
          style: _text(13).copyWith(height: 19 / 13, letterSpacing: -.1),
        ),
      ],
    ),
    radius: 12,
    padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 9),
  );
  Widget _toast() => Semantics(
    label: 'Figma 정적 성공 메시지 예시. 실제 급여 기록을 저장하지 않았습니다.',
    child: Container(
      decoration: BoxDecoration(
        color: const Color(0xFF2B2A26),
        borderRadius: BorderRadius.circular(999),
        boxShadow: const [
          BoxShadow(
            color: Color(0x3314120F),
            offset: Offset(0, 10),
            blurRadius: 24,
          ),
        ],
      ),
      padding: const EdgeInsets.fromLTRB(16, 1, 8, 1),
      child: Wrap(
        alignment: WrapAlignment.center,
        crossAxisAlignment: WrapCrossAlignment.center,
        spacing: 10,
        children: [
          Text(
            '급여 기록을 저장했어요',
            style: _text(13, const Color(0xFFF3E2C2)).copyWith(height: 18 / 13),
          ),
          Semantics(
            button: true,
            label: '되돌리기 미연결 안내',
            child: GestureDetector(
              key: const ValueKey('undo'),
              behavior: HitTestBehavior.opaque,
              onTap: () => _notice('정적 디자인 예시입니다. 저장하거나 되돌린 실제 기록은 없습니다.'),
              child: ConstrainedBox(
                constraints: const BoxConstraints(minHeight: 44, minWidth: 44),
                child: Center(
                  widthFactor: 1,
                  heightFactor: 1,
                  child: Container(
                    decoration: BoxDecoration(
                      color: const Color(0x24FFFFFF),
                      borderRadius: BorderRadius.circular(999),
                    ),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 6,
                    ),
                    child: Text(
                      '되돌리기',
                      style: _text(
                        12,
                        const Color(0xFFF3E2C2),
                      ).copyWith(height: 17 / 12),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    ),
  );
  Widget _summary() => LayoutBuilder(
    builder: (c, box) {
      final normal =
          MediaQuery.textScalerOf(c).scale(11) <= 14 && box.maxWidth >= 310;
      final tiles = Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(child: _info('마지막 급여', '방금')),
          const SizedBox(width: 8),
          Expanded(child: _info('먹이', '귀뚜라미 5')),
          const SizedBox(width: 8),
          Expanded(child: _info('주기', '96시간')),
        ],
      );
      if (normal) {
        return ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 58),
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              tiles,
              Positioned(
                left: 0,
                right: 0,
                top: 13,
                child: Center(child: _toast()),
              ),
            ],
          ),
        );
      }
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _info('마지막 급여', '방금'),
          const SizedBox(height: 8),
          _info('먹이', '귀뚜라미 5'),
          const SizedBox(height: 8),
          _info('주기', '96시간'),
          const SizedBox(height: 10),
          _toast(),
        ],
      );
    },
  );
}
