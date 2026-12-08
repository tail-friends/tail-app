import '../../../core/debug_preview/ui_preview_navigation.dart';
import 'dart:math' as math;
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_svg/flutter_svg.dart';
import '../../../core/design_system/design_system.dart';
import '../../../core/design_system/widgets/app_glass_surface.dart';
import '../../auth/presentation/login_screen.dart';

const weightTrendScreenPreviewNotice =
    '이 화면은 Figma 디자인 미리보기입니다. 체중·변화량·건강한 증가 문구·그래프·기록은 정적인 예시이며 실제 건강 판단이 아닙니다. 기간은 선택 표시만 바뀌고 실제 측정 조회·추이 계산·기록 저장을 실행하지 않습니다.';
final _openNavigators = Expando<bool>();
Future<void> showWeightTrendScreenPreview(BuildContext context) async {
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
        content: const Text(weightTrendScreenPreviewNotice),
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
      builder: (_) => const WeightTrendScreen.preview(),
    );
    await nav.push(route);
    await route.completed;
  } finally {
    _openNavigators[nav] = false;
  }
}

class WeightTrendScreen extends StatefulWidget {
  const WeightTrendScreen.preview({super.key});
  @override
  State<WeightTrendScreen> createState() => _PreviewState();
}

class _PreviewState extends State<WeightTrendScreen> {
  final _messenger = GlobalKey<ScaffoldMessengerState>();
  bool _leaving = false;
  int _period = 1;
  static const _periods = ['1M', '6M', '1Y', '전체'];
  static const _measurements = [
    ('10월 20일', '53.4g  (+1.4)'),
    ('10월 13일', '52.0g  (+1.0)'),
    ('10월 6일', '51.0g  (+0.9)'),
    ('9월 29일', '50.1g  (+0.6)'),
  ];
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
        SnackBar(
          behavior: SnackBarBehavior.floating,
          margin: const EdgeInsets.fromLTRB(24, 0, 24, 110),
          content: Text(message),
        ),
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
            child: Text('체중', textAlign: TextAlign.center, style: _text(14)),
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
                  'assets/images/weight_trend_background.png',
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
                                const SizedBox(height: 2),
                                Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    FittedBox(
                                      fit: BoxFit.scaleDown,
                                      alignment: Alignment.centerLeft,
                                      child: Row(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.baseline,
                                        textBaseline: TextBaseline.alphabetic,
                                        children: [
                                          Text(
                                            '53.4',
                                            style: _text(40).copyWith(
                                              height: 46 / 40,
                                              letterSpacing: -1.2,
                                            ),
                                          ),
                                          const SizedBox(width: 3),
                                          Text(
                                            'g',
                                            style: _text(
                                              12,
                                              const Color(0xFF6B675E),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      '6개월 동안 +12.4g · 건강한 증가 범위예요',
                                      style: _text(11, const Color(0xFF336B41)),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 20),
                                _glass(
                                  Row(
                                    children: [
                                      for (var i = 0; i < 4; i++)
                                        Expanded(child: _periodTab(i)),
                                    ],
                                  ),
                                  radius: 999,
                                ),
                                const SizedBox(height: 18),
                                _chart(),
                                const SizedBox(height: 20),
                                Text(
                                  '측정 기록',
                                  style: _text(12, const Color(0xFF6B675E)),
                                ),
                                const SizedBox(height: 20),
                                _glass(
                                  Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.stretch,
                                    children: [
                                      for (
                                        var i = 0;
                                        i < _measurements.length;
                                        i++
                                      ) ...[
                                        if (i > 0)
                                          const Divider(
                                            height: 1,
                                            thickness: 1,
                                            color: Color(0xFFE6E1D6),
                                          ),
                                        ConstrainedBox(
                                          constraints: const BoxConstraints(
                                            minHeight: 48,
                                          ),
                                          child: Padding(
                                            padding: const EdgeInsets.symmetric(
                                              horizontal: 17,
                                              vertical: 14,
                                            ),
                                            child: LayoutBuilder(
                                              builder: (context, box) {
                                                final date = Text(
                                                  _measurements[i].$1,
                                                  style: _text(
                                                    13,
                                                    const Color(0xFF6B675E),
                                                  ),
                                                );
                                                final weight = Text(
                                                  _measurements[i].$2,
                                                  style: _text(13),
                                                );
                                                return MediaQuery.textScalerOf(
                                                          context,
                                                        ).scale(13) >
                                                        19
                                                    ? Column(
                                                        crossAxisAlignment:
                                                            CrossAxisAlignment
                                                                .start,
                                                        children: [
                                                          date,
                                                          const SizedBox(
                                                            height: 8,
                                                          ),
                                                          weight,
                                                        ],
                                                      )
                                                    : Row(
                                                        children: [
                                                          Expanded(child: date),
                                                          const SizedBox(
                                                            width: 12,
                                                          ),
                                                          weight,
                                                        ],
                                                      );
                                              },
                                            ),
                                          ),
                                        ),
                                      ],
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(height: 6),
                        AppButton(
                          key: const ValueKey('record'),
                          label: '체중 기록하기',
                          variant: AppButtonVariant.secondary,
                          textStyle: _text(14),
                          onPressed: () => openUiPreviewOr(
                            context,
                            '04-2',
                            () => _notice('체중 기록 기능은 아직 연결되지 않았습니다.'),
                          ),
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

  Widget _periodTab(int i) => Semantics(
    button: true,
    selected: _period == i,
    label: _periods[i],
    onTap: () => setState(() => _period = i),
    excludeSemantics: true,
    child: InkWell(
      key: ValueKey('period_$i'),
      onTap: () => setState(() => _period = i),
      borderRadius: BorderRadius.circular(999),
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 44),
        child: Padding(
          padding: const EdgeInsets.all(4),
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: _period == i ? Colors.white : Colors.transparent,
              borderRadius: BorderRadius.circular(999),
              border: _period == i
                  ? Border.all(color: const Color(0xE6E6E1D6))
                  : null,
            ),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 9),
              child: Text(
                _periods[i],
                textAlign: TextAlign.center,
                style: _text(
                  12,
                  _period == i
                      ? const Color(0xFF2B2A26)
                      : const Color(0xFF736E65),
                ),
              ),
            ),
          ),
        ),
      ),
    ),
  );
  Widget _vector(String name, double width, double height) => SvgPicture.asset(
    'assets/images/weight_trend_$name.svg',
    key: ValueKey('vector_$name'),
    width: width,
    height: height,
    excludeFromSemantics: true,
  );
  Widget _tooltip() => DecoratedBox(
    decoration: BoxDecoration(
      color: const Color(0xFF2B2A26),
      borderRadius: BorderRadius.circular(999),
    ),
    child: Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      child: Text('9월 · 50.1g', style: _text(11, Colors.white)),
    ),
  );
  Widget _chart() {
    final large = MediaQuery.textScalerOf(context).scale(11) > 14;
    return Semantics(
      label:
          '디자인 예시 정적 체중 그래프. 최대53.4g, 최소41.0g, 9월50.1g. 기간 변경은 실제 데이터를 조회하지 않습니다.',
      child: _glass(
        Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            AspectRatio(
              key: const ValueKey('chart_art'),
              aspectRatio: 342 / 179,
              child: FittedBox(
                child: SizedBox(
                  width: 342,
                  height: 179,
                  child: Stack(
                    children: [
                      Positioned(
                        left: 19,
                        top: 48.5,
                        child: _vector('grid', 304, 91),
                      ),
                      Positioned(
                        left: 22.92258,
                        top: 39,
                        child: _vector('area', 296.155, 120),
                      ),
                      Positioned(
                        left: 22.17258,
                        top: 38.25,
                        child: _vector('line', 297.655, 109.5),
                      ),
                      Positioned(
                        left: 263.66129,
                        top: 59,
                        child: _vector('cursor', 1, 100),
                      ),
                      Positioned(
                        left: 259.48871,
                        top: 54.25,
                        child: _vector('point', 9.34516, 9.5),
                      ),
                      Positioned(
                        left: 315.15484,
                        top: 35,
                        child: _vector('last', 7.84516, 8),
                      ),
                      if (!large)
                        Positioned(left: 209, top: 21, child: _tooltip()),
                      Positioned(
                        left: 16,
                        top: 16,
                        child: _vector('bounds', 308, 150),
                      ),
                      if (!large) ...[
                        Positioned(
                          left: 20,
                          top: 20,
                          child: Text(
                            '최대 53.4g',
                            style: _text(11, const Color(0xFF736E65)),
                          ),
                        ),
                        Positioned(
                          left: 20,
                          top: 128,
                          child: Text(
                            '최소 41.0g',
                            style: _text(11, const Color(0xFF736E65)),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ),
            if (large)
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 19,
                  vertical: 10,
                ),
                child: Wrap(
                  spacing: 12,
                  runSpacing: 8,
                  children: [
                    Text('최대 53.4g', style: _text(11, const Color(0xFF736E65))),
                    Text('최소 41.0g', style: _text(11, const Color(0xFF736E65))),
                    _tooltip(),
                  ],
                ),
              ),
            Padding(
              padding: const EdgeInsets.fromLTRB(19, 0, 19, 19),
              child: Wrap(
                alignment: WrapAlignment.spaceBetween,
                spacing: 12,
                runSpacing: 8,
                children: [
                  for (final month in ['5월', '6월', '7월', '8월', '9월', '10월'])
                    Text(month, style: _text(11, const Color(0xFF736E65))),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
