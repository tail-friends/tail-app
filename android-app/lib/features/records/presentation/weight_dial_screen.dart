import 'dart:math' as math;
import 'widgets/dial_asset_shadow.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_svg/flutter_svg.dart';
import '../../../core/design_system/design_system.dart';
import '../../../core/design_system/widgets/app_glass_surface.dart';
import '../../auth/presentation/login_screen.dart';

const weightDialScreenPreviewNotice =
    '이 화면은 Figma 디자인 미리보기입니다. 개체·지난 측정·측정 시각·증감은 예시이며 실제 체중 기록·건강 판정·알림·API·DB는 변경되지 않습니다. 다이얼의 50–55g 범위는 이 디자인 예시의 로컬 조작 범위입니다.';
final _openNavigators = Expando<bool>();
Future<void> showWeightDialScreenPreview(BuildContext context) async {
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
        content: const Text(weightDialScreenPreviewNotice),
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
      builder: (_) => const WeightDialScreen.preview(),
    );
    await nav.push(route);
    await route.completed;
  } finally {
    _openNavigators[nav] = false;
  }
}

class WeightDialScreen extends StatefulWidget {
  const WeightDialScreen.preview({super.key});
  @override
  State<WeightDialScreen> createState() => _PreviewState();
}

class _PreviewState extends State<WeightDialScreen> {
  final _messenger = GlobalKey<ScaffoldMessengerState>();
  bool _leaving = false;
  int _tenths = 534;
  bool _saving = false;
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
  Widget _pill(
    String label,
    VoidCallback action, {
    bool selected = false,
    Key? key,
  }) => Semantics(
    button: true,
    selected: selected,
    label: label,
    onTap: action,
    excludeSemantics: true,
    child: Material(
      color: Colors.transparent,
      child: InkWell(
        key: key,
        onTap: action,
        borderRadius: BorderRadius.circular(999),
        child: ConstrainedBox(
          constraints: const BoxConstraints(minWidth: 44, minHeight: 44),
          child: Align(
            alignment: Alignment.topCenter,
            widthFactor: 1,
            heightFactor: 1,
            child: AppGlassSurface(
              borderRadius: BorderRadius.circular(999),
              gradient: selected
                  ? const LinearGradient(colors: [Colors.white, Colors.white])
                  : AppColors.glassStrongGradient,
              borderColor: selected ? const Color(0xE6E6E1D6) : Colors.white,
              boxShadow: selected
                  ? const [
                      BoxShadow(
                        color: Color(0x193D2E1F),
                        offset: Offset(0, 2),
                        blurRadius: 8,
                      ),
                    ]
                  : const [],
              padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 8),
              child: Text(
                label,
                style: _text(
                  12,
                  selected ? const Color(0xFF2B2A26) : const Color(0xFF6B675E),
                ),
              ),
            ),
          ),
        ),
      ),
    ),
  );
  Widget _header() => ConstrainedBox(
    key: const ValueKey('header'),
    constraints: const BoxConstraints(minHeight: 44),
    child: Row(
      children: [
        Semantics(
          button: true,
          label: '뒤로가기',
          onTap: _back,
          excludeSemantics: true,
          child: GestureDetector(
            key: const ValueKey('back'),
            behavior: HitTestBehavior.opaque,
            onTap: _back,
            child: SizedBox.square(
              dimension: 44,
              child: Align(
                alignment: Alignment.centerLeft,
                child: _glass(
                  SizedBox.square(
                    dimension: 36,
                    child: Center(
                      child: SvgPicture.asset(
                        'assets/icons/terms_chevron_left.svg',
                        width: 16,
                        height: 16,
                        excludeFromSemantics: true,
                      ),
                    ),
                  ),
                  radius: 999,
                ),
              ),
            ),
          ),
        ),
        Expanded(
          child: Semantics(
            header: true,
            child: Text('체중 기록', textAlign: TextAlign.center, style: _text(14)),
          ),
        ),
        const SizedBox(width: 44),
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
                  'assets/images/weight_dial_background.png',
                  fit: BoxFit.cover,
                  excludeFromSemantics: true,
                ),
                SafeArea(
                  child: Padding(
                    padding: EdgeInsets.fromLTRB(
                      24,
                      math.max(4, 58 - MediaQuery.paddingOf(context).top),
                      24,
                      10,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        _header(),
                        const SizedBox(height: 18),
                        Expanded(
                          child: SingleChildScrollView(
                            key: const ValueKey('content_scroll'),
                            padding: const EdgeInsets.only(bottom: 18),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                Text(
                                  '욱이 · 지난 측정 52.0g (10월 13일)',
                                  style: _text(
                                    11,
                                    const Color(0xFF736E65),
                                  ).copyWith(height: 16 / 11),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  '다이얼을 돌려 0.1g씩',
                                  style: _text(19).copyWith(
                                    height: 26 / 19,
                                    letterSpacing: -0.3,
                                  ),
                                ),
                                const SizedBox(height: 18),
                                _dial(),
                                const SizedBox(height: 18),
                                Wrap(
                                  alignment: WrapAlignment.center,
                                  spacing: 10,
                                  runSpacing: 8,
                                  children: [
                                    _pill(
                                      '−0.1',
                                      () => _change(_tenths - 1),
                                      key: const ValueKey('minus'),
                                    ),
                                    _pill(
                                      '+0.1',
                                      () => _change(_tenths + 1),
                                      key: const ValueKey('plus'),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 9),
                                _glass(
                                  Padding(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 17,
                                      vertical: 5,
                                    ),
                                    child: ConstrainedBox(
                                      constraints: const BoxConstraints(
                                        minHeight: 44,
                                      ),
                                      child: Center(
                                        child: SizedBox(
                                          width: double.infinity,
                                          child: Wrap(
                                            alignment:
                                                WrapAlignment.spaceBetween,
                                            spacing: 12,
                                            runSpacing: 8,
                                            children: [
                                              Text(
                                                '측정 시각',
                                                style: _text(
                                                  13,
                                                ).copyWith(height: 18 / 13),
                                              ),
                                              Text(
                                                '오늘 오전 9:12',
                                                style: _text(
                                                  13,
                                                  const Color(0xFF6B675E),
                                                ).copyWith(height: 18 / 13),
                                              ),
                                            ],
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(height: 6),
                        AppButton(
                          key: const ValueKey('save'),
                          label: '저장',
                          backgroundColor: const Color(0xFF2F6B57),
                          textStyle: _text(14, Colors.white),
                          onPressed: _save,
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

  Future<void> _save() async {
    if (_saving) return;
    _saving = true;
    try {
      await showDialog<void>(
        context: context,
        builder: (c) => AlertDialog(
          scrollable: true,
          content: const Text('UI 미리보기입니다. 실제 체중 기록은 저장되지 않았습니다.'),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(c),
              child: const Text('확인'),
            ),
          ],
        ),
      );
    } finally {
      _saving = false;
    }
  }

  Widget _asset(String name, double w, double h) => DialAssetShadow(
    assetName: name,
    child: SvgPicture.asset(
      'assets/images/weight_dial_$name.svg',
      width: w,
      height: h,
      excludeFromSemantics: true,
    ),
  );
  void _change(int value) => setState(() => _tenths = value.clamp(500, 550));
  void _drag(Offset p, double side) {
    final q = p * (340 / side) - const Offset(170, 170);
    var angle = (math.atan2(q.dy, q.dx) * 180 / math.pi - 120 + 360) % 360;
    if (angle > 300) angle = angle > 330 ? 0 : 300;
    _change(500 + (angle / 6).round());
  }

  double _tickLeft(double original, String label) {
    final painter = TextPainter(
      text: TextSpan(
        text: label,
        style: _text(11, const Color(0xFF736E65)).copyWith(height: 16 / 11),
      ),
      textDirection: Directionality.of(context),
      textScaler: MediaQuery.textScalerOf(context),
    )..layout();
    return math.max(0, math.min(original, 340 - painter.width));
  }

  Widget _dial() => LayoutBuilder(
    builder: (context, c) {
      final side = math.min(340.0, c.maxWidth),
          theta = (120 + (_tenths - 500) * 6) * math.pi / 180;
      final knob = Offset(
        170 + 112 * math.cos(theta),
        170 + 112 * math.sin(theta),
      );
      return Center(
        child: Semantics(
          label: '체중 다이얼',
          value: '${(_tenths / 10).toStringAsFixed(1)} g',
          increasedValue:
              '${((_tenths + 1).clamp(500, 550) / 10).toStringAsFixed(1)} g',
          decreasedValue:
              '${((_tenths - 1).clamp(500, 550) / 10).toStringAsFixed(1)} g',
          onIncrease: () => _change(_tenths + 1),
          onDecrease: () => _change(_tenths - 1),
          child: RawGestureDetector(
            key: const ValueKey('dial'),
            behavior: HitTestBehavior.opaque,
            gestures: {
              _RingPan: GestureRecognizerFactoryWithHandlers<_RingPan>(
                () => _RingPan(),
                (recognizer) {
                  recognizer
                    ..accepts = (point) {
                      final radius =
                          (point * (340 / side) - const Offset(170, 170))
                              .distance;
                      return radius >= 90 && radius <= 135;
                    }
                    ..onStart = (d) {
                      _drag(d.localPosition, side);
                    }
                    ..onUpdate = (d) {
                      _drag(d.localPosition, side);
                    };
                },
              ),
            },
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
                        left: 99.1996,
                        top: 280.04997732543944,
                        child: _asset('layer_3371', 7.60027, 11.9903),
                      ),
                      Positioned(
                        left: 87.20991859741211,
                        top: 276.2898774505615,
                        child: _asset('layer_3372', 5.70008, 7.47007),
                      ),
                      Positioned(
                        left: 65.45985087890625,
                        top: 257.82977768707275,
                        child: _asset('layer_3374', 6.94001, 6.35),
                      ),
                      Positioned(
                        left: 75.8197748374939,
                        top: 267.59985918273924,
                        child: _asset('layer_3373', 6.35001, 6.94),
                      ),
                      Positioned(
                        left: 56.23987087898254,
                        top: 247.08991666259766,
                        child: _asset('layer_3375', 7.47007, 5.70007),
                      ),
                      Positioned(
                        left: 48.25968422336578,
                        top: 235.5,
                        child: _asset('layer_3376', 7.92017, 5.00017),
                      ),
                      Positioned(
                        left: 41.599996417999265,
                        top: 223.18982744140624,
                        child: _asset('layer_3377', 8.31025, 4.25025),
                      ),
                      Positioned(
                        left: 36.35002346668244,
                        top: 210.28981803894044,
                        child: _asset('layer_3378', 8.61027, 3.47027),
                      ),
                      Positioned(
                        left: 32.559520500183105,
                        top: 196.93983798980713,
                        child: _asset('layer_3379', 8.8202, 2.6702),
                      ),
                      Positioned(
                        left: 30.26994552974701,
                        top: 183.29992694854735,
                        child: _asset('layer_3380', 8.95008, 1.83008),
                      ),
                      Positioned(
                        left: 29.1996,
                        top: 169.2,
                        child: _asset('layer_3381', 13.6, 1.6),
                      ),
                      Positioned(
                        left: 30.26994552974701,
                        top: 154.86991901397704,
                        child: _asset('layer_3382', 8.95008, 1.83008),
                      ),
                      Positioned(
                        left: 32.559520500183105,
                        top: 140.38983493804932,
                        child: _asset('layer_3383', 8.8202, 2.6702),
                      ),
                      Positioned(
                        left: 48.25968422336578,
                        top: 99.5,
                        child: _asset('layer_3386', 7.92017, 5.00017),
                      ),
                      Positioned(
                        left: 36.35002346668244,
                        top: 126.23982261657714,
                        child: _asset('layer_3384', 8.61027, 3.47027),
                      ),
                      Positioned(
                        left: 41.599996417999265,
                        top: 112.55982255859375,
                        child: _asset('layer_3385', 8.31025, 4.25025),
                      ),
                      Positioned(
                        left: 65.45985087890625,
                        top: 75.8197748374939,
                        child: _asset('layer_3388', 6.94001, 6.35001),
                      ),
                      Positioned(
                        left: 56.23987087898254,
                        top: 87.20991859741211,
                        child: _asset('layer_3387', 7.47007, 5.70008),
                      ),
                      Positioned(
                        left: 75.8197748374939,
                        top: 65.45985087890625,
                        child: _asset('layer_3389', 6.35001, 6.94001),
                      ),
                      Positioned(
                        left: 87.20991859741211,
                        top: 56.23987087898254,
                        child: _asset('layer_3390', 5.70008, 7.47007),
                      ),
                      Positioned(
                        left: 99.1996,
                        top: 47.95997012901306,
                        child: _asset('layer_3391', 7.60027, 11.9903),
                      ),
                      Positioned(
                        left: 112.55982255859375,
                        top: 41.599996417999265,
                        child: _asset('layer_3392', 4.25025, 8.31025),
                      ),
                      Positioned(
                        left: 126.23982261657714,
                        top: 36.35002346668244,
                        child: _asset('layer_3393', 3.47027, 8.61027),
                      ),
                      Positioned(
                        left: 140.38983493804932,
                        top: 32.559520500183105,
                        child: _asset('layer_3394', 2.6702, 8.8202),
                      ),
                      Positioned(
                        left: 154.86991901397704,
                        top: 30.26994552974701,
                        child: _asset('layer_3395', 1.83008, 8.95008),
                      ),
                      Positioned(
                        left: 169.5,
                        top: 29.5,
                        child: _asset('layer_3396', 1.0, 9.0),
                      ),
                      Positioned(
                        left: 183.29992694854735,
                        top: 30.26994552974701,
                        child: _asset('layer_3397', 1.83008, 8.95008),
                      ),
                      Positioned(
                        left: 196.93983798980713,
                        top: 32.559520500183105,
                        child: _asset('layer_3398', 2.6702, 8.8202),
                      ),
                      Positioned(
                        left: 210.28981803894044,
                        top: 36.35002346668244,
                        child: _asset('layer_3399', 3.47027, 8.61027),
                      ),
                      Positioned(
                        left: 223.18982744140624,
                        top: 41.599996417999265,
                        child: _asset('layer_3400', 4.25025, 8.31025),
                      ),
                      Positioned(
                        left: 233.1996,
                        top: 47.95997012901306,
                        child: _asset('layer_3401', 7.60027, 11.9903),
                      ),
                      Positioned(
                        left: 247.08991666259766,
                        top: 56.23987087898254,
                        child: _asset('layer_3402', 5.70007, 7.47007),
                      ),
                      Positioned(
                        left: 267.59985918273924,
                        top: 75.8197748374939,
                        child: _asset('layer_3404', 6.94, 6.35001),
                      ),
                      Positioned(
                        left: 257.82977768707275,
                        top: 65.45985087890625,
                        child: _asset('layer_3403', 6.35, 6.94001),
                      ),
                      Positioned(
                        left: 276.2898774505615,
                        top: 87.20991859741211,
                        child: _asset('layer_3405', 7.47007, 5.70008),
                      ),
                      Positioned(
                        left: 283.8196925598144,
                        top: 99.5,
                        child: _asset('layer_3406', 7.92015, 5.00017),
                      ),
                      Positioned(
                        left: 290.0899925048828,
                        top: 112.55982255859375,
                        child: _asset('layer_3407', 8.31025, 4.25025),
                      ),
                      Positioned(
                        left: 300.7799430114746,
                        top: 154.86991901397704,
                        child: _asset('layer_3410', 8.95009, 1.83008),
                      ),
                      Positioned(
                        left: 295.0400325073242,
                        top: 126.23982261657714,
                        child: _asset('layer_3408', 8.61025, 3.47027),
                      ),
                      Positioned(
                        left: 298.6195146484375,
                        top: 140.38983493804932,
                        child: _asset('layer_3409', 8.82021, 2.6702),
                      ),
                      Positioned(
                        left: 297.1996,
                        top: 169.2,
                        child: _asset('layer_3411', 13.6, 1.6),
                      ),
                      Positioned(
                        left: 295.0400325073242,
                        top: 210.28981803894044,
                        child: _asset('layer_3414', 8.61025, 3.47027),
                      ),
                      Positioned(
                        left: 300.7799430114746,
                        top: 183.29992694854735,
                        child: _asset('layer_3412', 8.95009, 1.83008),
                      ),
                      Positioned(
                        left: 298.6195146484375,
                        top: 196.93983798980713,
                        child: _asset('layer_3413', 8.82021, 2.6702),
                      ),
                      Positioned(
                        left: 290.0899925048828,
                        top: 223.18982744140624,
                        child: _asset('layer_3415', 8.31025, 4.25025),
                      ),
                      Positioned(
                        left: 276.2898774505615,
                        top: 247.08991666259766,
                        child: _asset('layer_3417', 7.47007, 5.70007),
                      ),
                      Positioned(
                        left: 283.8196925598144,
                        top: 235.5,
                        child: _asset('layer_3416', 7.92015, 5.00017),
                      ),
                      Positioned(
                        left: 267.59985918273924,
                        top: 257.82977768707275,
                        child: _asset('layer_3418', 6.94, 6.35),
                      ),
                      Positioned(
                        left: 257.82977768707275,
                        top: 267.59985918273924,
                        child: _asset('layer_3419', 6.35, 6.94),
                      ),
                      Positioned(
                        left: 233.1996,
                        top: 280.04997732543944,
                        child: _asset('layer_3421', 7.60027, 11.9903),
                      ),
                      Positioned(
                        left: 247.08991666259766,
                        top: 276.2898774505615,
                        child: _asset('layer_3420', 5.70007, 7.47007),
                      ),
                      Positioned(
                        left: 51.011159472656246,
                        top: 51.99700335388184,
                        child: _asset('layer_3422', 238.0, 222.996),
                      ),
                      if (_tenths == 534)
                        Positioned(
                          left: 40.999656242370605,
                          top: 44.99980992126465,
                          child: _asset('layer_3423', 236.627, 243.008),
                        )
                      else
                        Positioned.fill(
                          child: CustomPaint(painter: _WeightArc(_tenths)),
                        ),
                      Positioned(
                        left: 58,
                        top: 72,
                        child: _asset('imgDialCore', 224, 224),
                      ),
                      Positioned(
                        left: knob.dx - 25,
                        top: knob.dy - 21,
                        child: _asset('imgKnob', 50, 50),
                      ),
                      Positioned(
                        left: knob.dx - 4,
                        top: knob.dy - 4,
                        child: _asset('imgKnobDot', 8, 8),
                      ),
                      for (final v in [
                        (83.5, 300.56, '50'),
                        (3.5, 162.0, '51'),
                        (83.5, 23.44, '52'),
                        (243.5, 23.44, '53'),
                        (323.5, 162.0, '54'),
                        (243.5, 300.56, '55'),
                      ])
                        Positioned(
                          left: _tickLeft(v.$1, v.$3),
                          top: v.$2,
                          child: Text(
                            v.$3,
                            key: ValueKey('tick_${v.$3}'),
                            style: _text(
                              11,
                              const Color(0xFF736E65),
                            ).copyWith(height: 16 / 11),
                          ),
                        ),
                      Center(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            FittedBox(
                              fit: BoxFit.scaleDown,
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                crossAxisAlignment: CrossAxisAlignment.baseline,
                                textBaseline: TextBaseline.alphabetic,
                                children: [
                                  Text(
                                    (_tenths / 10).toStringAsFixed(1),
                                    key: const ValueKey('weight'),
                                    style: _text(42).copyWith(
                                      height: 48 / 42,
                                      letterSpacing: -.3,
                                    ),
                                  ),
                                  const SizedBox(width: 3),
                                  Text(
                                    'g',
                                    style: _text(
                                      13,
                                      const Color(0xFF6B675E),
                                    ).copyWith(height: 18 / 13),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(height: 4),
                            Container(
                              decoration: BoxDecoration(
                                color: const Color(0xFFE4EEDF),
                                borderRadius: BorderRadius.circular(999),
                              ),
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 3,
                              ),
                              child: Text(
                                '${_tenths >= 520 ? '+' : ''}${((_tenths - 520) / 10).toStringAsFixed(1)}g',
                                key: const ValueKey('difference'),
                                style: _text(
                                  11,
                                  const Color(0xFF2F6B57),
                                ).copyWith(height: 16 / 11),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      );
    },
  );
}

class _WeightArc extends CustomPainter {
  const _WeightArc(this.value);
  final int value;
  @override
  void paint(Canvas canvas, Size size) {
    if (value == 500) return;
    final r = Rect.fromCircle(center: const Offset(170, 170), radius: 112);
    canvas.drawArc(
      r.shift(const Offset(0, 4)),
      120 * math.pi / 180,
      (value - 500) * 6 * math.pi / 180,
      false,
      Paint()
        ..color = const Color(0x592F6B57)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 10
        ..strokeCap = StrokeCap.round
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 6),
    );
    final p = Paint()
      ..shader = const LinearGradient(
        colors: [Color(0xFF5A9E82), Color(0xFF2F6B57)],
      ).createShader(r)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 10
      ..strokeCap = StrokeCap.round;
    canvas.drawArc(
      r,
      120 * math.pi / 180,
      (value - 500) * 6 * math.pi / 180,
      false,
      p,
    );
  }

  @override
  bool shouldRepaint(_WeightArc old) => value != old.value;
}

class _RingPan extends PanGestureRecognizer {
  bool Function(Offset)? accepts;
  @override
  bool isPointerAllowed(PointerEvent event) =>
      super.isPointerAllowed(event) &&
      (accepts?.call(event.localPosition) ?? false);
}
