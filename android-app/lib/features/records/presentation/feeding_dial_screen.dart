import 'dart:math' as math;
import 'widgets/dial_asset_shadow.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_svg/flutter_svg.dart';
import '../../../core/design_system/design_system.dart';
import '../../../core/design_system/widgets/app_glass_surface.dart';
import '../../auth/presentation/login_screen.dart';

const feedingDialScreenPreviewNotice =
    '이 화면은 Figma 디자인 미리보기입니다. 개체·날짜·급여 수량·더스팅·안 먹음은 예시이며 로컬 UI만 변경됩니다. 실제 급여 기록·다음 급여일·일정 완료·건강 상태·알림·API·DB는 변경되지 않습니다.';
final _openNavigators = Expando<bool>();
Future<void> showFeedingDialScreenPreview(BuildContext context) async {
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
        content: const Text(feedingDialScreenPreviewNotice),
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
      builder: (_) => const FeedingDialScreen.preview(),
    );
    await nav.push(route);
    await route.completed;
  } finally {
    _openNavigators[nav] = false;
  }
}

class FeedingDialScreen extends StatefulWidget {
  const FeedingDialScreen.preview({super.key});
  @override
  State<FeedingDialScreen> createState() => _PreviewState();
}

class _PreviewState extends State<FeedingDialScreen> {
  final _messenger = GlobalKey<ScaffoldMessengerState>();
  bool _leaving = false;
  int _selectedFood = 0, _count = 5;
  bool _notEaten = false, _calcium = true, _saving = false;
  int get _display => _notEaten ? 0 : _count;
  static const _foods = ['귀뚜라미', '밀웜', '듀비아', '슈퍼웜'];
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
            child: Text('급여 기록', textAlign: TextAlign.center, style: _text(14)),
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
                  'assets/images/feeding_dial_background.png',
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
                                  '욱이 · 10월 20일 화요일',
                                  style: _text(
                                    11,
                                    const Color(0xFF736E65),
                                  ).copyWith(height: 16 / 11),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  '몇 마리 먹였나요?',
                                  style: _text(19).copyWith(
                                    height: 26 / 19,
                                    letterSpacing: -0.3,
                                  ),
                                ),
                                const SizedBox(height: 18),
                                Wrap(
                                  spacing: 8,
                                  runSpacing: 8,
                                  children: [
                                    for (var i = 0; i < 4; i++) _food(i),
                                  ],
                                ),
                                const SizedBox(height: 9),
                                _dial(),
                                const SizedBox(height: 18),
                                _glass(
                                  Column(
                                    children: [
                                      _option(
                                        '안 먹음',
                                        '체크하면 다음 급여일 계산에서 빠져요',
                                        _notEaten,
                                        (v) => setState(() => _notEaten = v),
                                        'not_eaten',
                                      ),
                                      const Divider(
                                        height: 1,
                                        thickness: 1,
                                        color: Color(0xFFE6E1D6),
                                      ),
                                      _option(
                                        '칼슘 더스팅',
                                        '오늘 일정과 함께 완료',
                                        _calcium,
                                        (v) => setState(() => _calcium = v),
                                        'calcium',
                                      ),
                                    ],
                                  ),
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 17,
                                    vertical: 5,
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
          content: const Text('UI 미리보기입니다. 실제 급여 기록은 저장되지 않았습니다.'),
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

  Widget _food(int i) => Semantics(
    button: true,
    selected: _selectedFood == i,
    label: _foods[i],
    excludeSemantics: true,
    onTap: () => setState(() => _selectedFood = i),
    child: GestureDetector(
      key: ValueKey('food_$i'),
      behavior: HitTestBehavior.opaque,
      onTap: () => setState(() => _selectedFood = i),
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 44, minWidth: 44),
        child: Align(
          alignment: Alignment.topCenter,
          widthFactor: 1,
          heightFactor: 1,
          child: AppGlassSurface(
            borderRadius: BorderRadius.circular(999),
            gradient: _selectedFood == i
                ? const LinearGradient(
                    colors: [Color(0xFF2F6B57), Color(0xFF2F6B57)],
                  )
                : AppColors.glassStrongGradient,
            borderColor: _selectedFood == i
                ? const Color(0xE6E6E1D6)
                : Colors.white,
            boxShadow: _selectedFood == i
                ? const [
                    BoxShadow(
                      color: Color(0x0F3D2E1F),
                      offset: Offset(0, 1),
                      blurRadius: 2,
                    ),
                    BoxShadow(
                      color: Color(0x193D2E1F),
                      offset: Offset(0, 2),
                      blurRadius: 8,
                    ),
                  ]
                : [],
            padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 9),
            child: Text(
              _foods[i],
              style: _text(
                12,
                _selectedFood == i ? Colors.white : const Color(0xFF6B675E),
              ).copyWith(height: 17 / 12),
            ),
          ),
        ),
      ),
    ),
  );
  Widget _vector(String name, double width, double height) => DialAssetShadow(
    assetName: name,
    child: SvgPicture.asset(
      'assets/images/feeding_dial_$name.svg',
      key: ValueKey('asset_$name'),
      width: width,
      height: height,
      excludeFromSemantics: true,
    ),
  );
  Widget _switch(bool value, VoidCallback tap, String key, String label) =>
      Semantics(
        label: label,
        toggled: value,
        onTap: tap,
        excludeSemantics: true,
        child: GestureDetector(
          key: ValueKey(key),
          behavior: HitTestBehavior.opaque,
          onTap: tap,
          child: SizedBox.square(
            dimension: 44,
            child: Center(
              child: SizedBox(
                width: 40,
                height: 24,
                child: Stack(
                  clipBehavior: Clip.none,
                  children: [
                    Positioned(
                      left: value ? -24 : 0,
                      top: value ? -14 : 0,
                      child: value
                          ? _vector('imgSwitchOn', 88, 72)
                          : _vector('imgSwitchOff', 40, 25),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      );
  Widget _option(
    String title,
    String hint,
    bool value,
    ValueChanged<bool> change,
    String key,
  ) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 10.5),
    child: Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: _text(13).copyWith(height: 18 / 13)),
              const SizedBox(height: 3),
              Text(
                hint,
                style: _text(
                  11,
                  const Color(0xFF736E65),
                ).copyWith(height: 16 / 11),
              ),
            ],
          ),
        ),
        const SizedBox(width: 12),
        _switch(value, () => change(!value), key, title),
      ],
    ),
  );
  void _adjust(int n) {
    if (_notEaten) return;
    setState(() => _count = n.clamp(0, 12));
  }

  void _point(Offset p, double size) {
    if (_notEaten) return;
    final q = p * (340 / size) - const Offset(170, 170);
    var angle = (math.atan2(q.dy, q.dx) * 180 / math.pi - 135 + 360) % 360;
    if (angle > 270) angle = angle > 315 ? 0 : 270;
    _adjust((angle / 270 * 12).round());
  }

  Widget _dial() => LayoutBuilder(
    builder: (context, box) {
      final size = math.min(340.0, box.maxWidth);
      final angle = (135 + _display * 22.5) * math.pi / 180;
      final center = Offset(
        170 + 112 * math.cos(angle),
        170 + 112 * math.sin(angle),
      );
      return Center(
        child: Semantics(
          label: '급여 수량 다이얼',
          value: '$_display 마리',
          increasedValue: '${(_count + 1).clamp(0, 12)} 마리',
          decreasedValue: '${(_count - 1).clamp(0, 12)} 마리',
          onIncrease: _notEaten ? null : () => _adjust(_count + 1),
          onDecrease: _notEaten ? null : () => _adjust(_count - 1),
          child: GestureDetector(
            key: const ValueKey('dial'),
            behavior: HitTestBehavior.opaque,
            onPanDown: (d) => _point(d.localPosition, size),
            onPanUpdate: (d) => _point(d.localPosition, size),
            child: SizedBox.square(
              dimension: size,
              child: FittedBox(
                child: SizedBox.square(
                  dimension: 340,
                  child: Stack(
                    clipBehavior: Clip.none,
                    children: [
                      Positioned(
                        left: -24,
                        top: 0,
                        child: _vector('imgDialGlass', 388, 388),
                      ),
                      Positioned(
                        left: 99.1996,
                        top: 280.04997732543944,
                        child: _vector('layer_3315', 7.60027, 11.9903),
                      ),
                      Positioned(
                        left: 74.91995802764893,
                        top: 266.8202778411865,
                        child: _vector('layer_3316', 6.40001, 6.9),
                      ),
                      Positioned(
                        left: 54.51983754577637,
                        top: 242.61985360107423,
                        child: _vector('layer_3317', 11.4301, 8.48014),
                      ),
                      Positioned(
                        left: 40.15969688873291,
                        top: 220.0098903137207,
                        child: _vector('layer_3318', 8.39026, 4.07027),
                      ),
                      Positioned(
                        left: 31.329282085990904,
                        top: 191.42981902313232,
                        child: _vector('layer_3319', 13.4103, 3.68027),
                      ),
                      Positioned(
                        left: 29.630000174045563,
                        top: 163.389980670166,
                        child: _vector('layer_3320', 9.00002, 1.35002),
                      ),
                      Positioned(
                        left: 33.97029044723511,
                        top: 132.96988506774903,
                        child: _vector('layer_3321', 13.1904, 4.7004),
                      ),
                      Positioned(
                        left: 45.32015468406677,
                        top: 104.86000527954101,
                        child: _vector('layer_3322', 8.09021, 4.69021),
                      ),
                      Positioned(
                        left: 61.94959993362427,
                        top: 79.20970002059937,
                        child: _vector('layer_3323', 10.8, 9.31004),
                      ),
                      Positioned(
                        left: 84.26984736099243,
                        top: 58.43025542526245,
                        child: _vector('layer_3324', 5.87005, 7.35005),
                      ),
                      Positioned(
                        left: 110.02995587921143,
                        top: 42.31996877746582,
                        child: _vector('layer_3325', 6.67038, 12.4704),
                      ),
                      Positioned(
                        left: 139.1998529777527,
                        top: 32.820159729003905,
                        child: _vector('layer_3326', 2.73022, 8.81021),
                      ),
                      Positioned(
                        left: 169.2,
                        top: 29.1996,
                        child: _vector('layer_3327', 1.6, 13.6),
                      ),
                      Positioned(
                        left: 198.0698655593872,
                        top: 32.820159729003905,
                        child: _vector('layer_3328', 2.73021, 8.81021),
                      ),
                      Positioned(
                        left: 223.29996135559082,
                        top: 42.31996877746582,
                        child: _vector('layer_3329', 6.67037, 12.4704),
                      ),
                      Positioned(
                        left: 249.8598521118164,
                        top: 58.43025542526245,
                        child: _vector('layer_3330', 5.87005, 7.35005),
                      ),
                      Positioned(
                        left: 267.2496033172607,
                        top: 79.20970002059937,
                        child: _vector('layer_3331', 10.8, 9.31004),
                      ),
                      Positioned(
                        left: 286.59015159606935,
                        top: 104.86000527954101,
                        child: _vector('layer_3332', 8.0902, 4.69021),
                      ),
                      Positioned(
                        left: 292.84030490112303,
                        top: 132.96988506774903,
                        child: _vector('layer_3333', 13.1904, 4.7004),
                      ),
                      Positioned(
                        left: 301.3699951171875,
                        top: 163.389980670166,
                        child: _vector('layer_3334', 9.00002, 1.35002),
                      ),
                      Positioned(
                        left: 295.2592797241211,
                        top: 191.42981902313232,
                        child: _vector('layer_3335', 13.4103, 3.68027),
                      ),
                      Positioned(
                        left: 291.44971028137206,
                        top: 220.0098903137207,
                        child: _vector('layer_3336', 8.39025, 4.07027),
                      ),
                      Positioned(
                        left: 274.0498451965332,
                        top: 242.61985360107423,
                        child: _vector('layer_3337', 11.4301, 8.48014),
                      ),
                      Positioned(
                        left: 258.6799518280029,
                        top: 266.8202778411865,
                        child: _vector('layer_3338', 6.40001, 6.9),
                      ),
                      Positioned(
                        left: 233.1996,
                        top: 280.04997732543944,
                        child: _vector('layer_3339', 7.60027, 11.9903),
                      ),
                      Positioned(
                        left: 51.011159472656246,
                        top: 51.99700335388184,
                        child: _vector('layer_3340', 238.0, 222.996),
                      ),
                      if (_display == 5)
                        Positioned(
                          left: 40.999089500427246,
                          top: 53.51938975219726,
                          child: _vector('layer_3341', 103.139, 216.671),
                        )
                      else
                        Positioned.fill(
                          child: CustomPaint(
                            painter: _ProgressPainter(_display),
                          ),
                        ),
                      Positioned(
                        left: 58,
                        top: 72,
                        child: _vector('imgDialCore', 224, 224),
                      ),
                      Positioned(
                        left: center.dx - 25,
                        top: center.dy - 21,
                        child: _vector('imgKnob', 50, 50),
                      ),
                      Positioned(
                        left: center.dx - 4,
                        top: center.dy - 4,
                        child: _vector('imgKnobDot', 8, 8),
                      ),
                      for (final tick in [
                        (86.5, 300.56, '0'),
                        (11.95, 120.59, '3'),
                        (166.5, 2.0, '6'),
                        (321.05, 120.59, '9'),
                        (243.5, 300.56, '12'),
                      ])
                        Positioned(
                          left: tick.$1,
                          top: tick.$2,
                          child: Text(
                            tick.$3,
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
                            Row(
                              mainAxisSize: MainAxisSize.min,
                              crossAxisAlignment: CrossAxisAlignment.baseline,
                              textBaseline: TextBaseline.alphabetic,
                              children: [
                                Text(
                                  '$_display',
                                  key: const ValueKey('quantity'),
                                  style: _text(48).copyWith(
                                    height: 54 / 48,
                                    letterSpacing: -0.3,
                                  ),
                                ),
                                const SizedBox(width: 3),
                                Text(
                                  '마리',
                                  style: _text(
                                    13,
                                    const Color(0xFF6B675E),
                                  ).copyWith(height: 18 / 13),
                                ),
                              ],
                            ),
                            const SizedBox(height: 2),
                            Text(
                              '돌려서 개수를 맞춰요',
                              style: _text(
                                11,
                                const Color(0xFF736E65),
                              ).copyWith(height: 16 / 11),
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

class _ProgressPainter extends CustomPainter {
  const _ProgressPainter(this.count);
  final int count;
  @override
  void paint(Canvas canvas, Size size) {
    if (count == 0) return;
    final rect = Rect.fromCircle(center: const Offset(170, 170), radius: 112);
    final start = 135 * math.pi / 180;
    final sweep = count / 12 * 1.5 * math.pi;
    final shadow = Paint()
      ..color = const Color(0x592F6B57)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 10
      ..strokeCap = StrokeCap.round
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 6);
    canvas.drawArc(rect.shift(const Offset(0, 4)), start, sweep, false, shadow);
    final paint = Paint()
      ..shader = const LinearGradient(
        colors: [Color(0xFF5A9E82), Color(0xFF2F6B57)],
      ).createShader(rect)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 10
      ..strokeCap = StrokeCap.round;
    canvas.drawArc(rect, start, sweep, false, paint);
  }

  @override
  bool shouldRepaint(_ProgressPainter oldDelegate) =>
      oldDelegate.count != count;
}
