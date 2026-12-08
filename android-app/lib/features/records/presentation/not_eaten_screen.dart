import 'dart:math' as math;
import 'widgets/dial_asset_shadow.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_svg/flutter_svg.dart';
import '../../../core/design_system/design_system.dart';
import '../../../core/design_system/widgets/app_glass_surface.dart';
import '../../auth/presentation/login_screen.dart';

const notEatenScreenPreviewNotice =
    '이 화면은 Figma 디자인 미리보기입니다. 개체·날짜·안 먹음·칼슘 더스팅·수량은 예시이며 실제 기록·급여일·알림·일정은 변경되지 않습니다.';
final _openNavigators = Expando<bool>();
Future<void> showNotEatenScreenPreview(BuildContext context) async {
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
        content: const Text(notEatenScreenPreviewNotice),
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
      builder: (_) => const NotEatenScreen.preview(),
    );
    await nav.push(route);
    await route.completed;
  } finally {
    _openNavigators[nav] = false;
  }
}

class NotEatenScreen extends StatefulWidget {
  const NotEatenScreen.preview({super.key});
  @override
  State<NotEatenScreen> createState() => _PreviewState();
}

class _PreviewState extends State<NotEatenScreen> {
  final _messenger = GlobalKey<ScaffoldMessengerState>();
  bool _leaving = false;
  bool _refused = true, _calcium = true, _saving = false;
  int _count = 0, _foodIndex = 0;
  int get _shown => _refused ? 0 : _count;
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
                  'assets/images/not_eaten_background.png',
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
                                Opacity(
                                  opacity: _refused ? 0.4 : 1,
                                  child: Wrap(
                                    spacing: 8,
                                    runSpacing: 8,
                                    children: [
                                      for (var i = 0; i < 4; i++) _food(i),
                                    ],
                                  ),
                                ),
                                const SizedBox(height: 9),
                                _dial(),
                                const SizedBox(height: 18),
                                _glass(
                                  Column(
                                    children: [
                                      _row(
                                        '안 먹음',
                                        _refused
                                            ? '안 먹음으로 저장하면 개수는 0이 돼요'
                                            : '체크하면 다음 급여일 계산에서 빠져요',
                                        _refused,
                                        () => setState(
                                          () => _refused = !_refused,
                                        ),
                                        'refused',
                                      ),
                                      const Divider(
                                        height: 1,
                                        thickness: 1,
                                        color: Color(0xFFE6E1D6),
                                      ),
                                      _row(
                                        '칼슘 더스팅',
                                        '오늘 일정과 함께 완료',
                                        _calcium,
                                        () => setState(
                                          () => _calcium = !_calcium,
                                        ),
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
          content: const Text('UI 미리보기입니다. 실제 안 먹음이나 급여 기록은 저장되지 않았습니다.'),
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
      'assets/images/not_eaten_$name.svg',
      width: w,
      height: h,
      excludeFromSemantics: true,
    ),
  );
  Widget _food(int i) {
    void pick() => setState(() => _foodIndex = i);
    return Semantics(
      button: true,
      selected: _foodIndex == i,
      label: _foods[i],
      onTap: pick,
      excludeSemantics: true,
      child: GestureDetector(
        key: ValueKey('food_$i'),
        behavior: HitTestBehavior.opaque,
        onTap: pick,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 44, minWidth: 44),
          child: Align(
            alignment: Alignment.topCenter,
            widthFactor: 1,
            heightFactor: 1,
            child: AppGlassSurface(
              borderRadius: BorderRadius.circular(999),
              gradient: _foodIndex == i
                  ? const LinearGradient(
                      colors: [Color(0xFF2F6B57), Color(0xFF2F6B57)],
                    )
                  : AppColors.glassStrongGradient,
              borderColor: _foodIndex == i
                  ? const Color(0xE6E6E1D6)
                  : Colors.white,
              padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 9),
              child: Text(
                _foods[i],
                style: _text(
                  12,
                  _foodIndex == i ? Colors.white : const Color(0xFF6B675E),
                ).copyWith(height: 17 / 12),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _row(
    String title,
    String description,
    bool on,
    VoidCallback change,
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
                description,
                style: _text(
                  11,
                  const Color(0xFF736E65),
                ).copyWith(height: 16 / 11),
              ),
            ],
          ),
        ),
        const SizedBox(width: 12),
        Semantics(
          label: title,
          toggled: on,
          onTap: change,
          excludeSemantics: true,
          child: GestureDetector(
            key: ValueKey(key),
            behavior: HitTestBehavior.opaque,
            onTap: change,
            child: SizedBox.square(
              dimension: 44,
              child: Center(
                child: SizedBox(
                  width: 40,
                  height: 24,
                  child: on
                      ? Stack(
                          clipBehavior: Clip.none,
                          children: [
                            Positioned(
                              left: key == 'refused' ? 0 : -24,
                              top: key == 'refused' ? 0 : -14,
                              child: _asset(
                                key == 'refused'
                                    ? 'imgSwitchOn'
                                    : 'imgSwitchOn1',
                                key == 'refused' ? 40 : 88,
                                key == 'refused' ? 24 : 72,
                              ),
                            ),
                          ],
                        )
                      : DecoratedBox(
                          decoration: BoxDecoration(
                            color: const Color(0xFFE4DDD3),
                            borderRadius: BorderRadius.circular(999),
                          ),
                          child: const Align(
                            alignment: Alignment.centerLeft,
                            child: Padding(
                              padding: EdgeInsets.all(2),
                              child: SizedBox.square(
                                dimension: 20,
                                child: DecoratedBox(
                                  decoration: BoxDecoration(
                                    color: Colors.white,
                                    shape: BoxShape.circle,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                ),
              ),
            ),
          ),
        ),
      ],
    ),
  );
  void _setCount(int count) {
    if (!_refused) setState(() => _count = count.clamp(0, 12));
  }

  void _drag(Offset p, double side) {
    final local = p * (340 / side) - const Offset(170, 170);
    var angle =
        (math.atan2(local.dy, local.dx) * 180 / math.pi - 135 + 360) % 360;
    if (angle > 270) angle = angle > 315 ? 0 : 270;
    _setCount((angle / 22.5).round());
  }

  Widget _dial() => LayoutBuilder(
    builder: (context, c) {
      final side = math.min(340.0, c.maxWidth),
          angle = (135 + _shown * 22.5) * math.pi / 180;
      final knob = Offset(
        170 + 112 * math.cos(angle),
        170 + 112 * math.sin(angle),
      );
      return Center(
        child: Semantics(
          label: '급여 수량 다이얼',
          value: '$_shown 마리',
          enabled: !_refused,
          increasedValue: '${(_count + 1).clamp(0, 12)} 마리',
          decreasedValue: '${(_count - 1).clamp(0, 12)} 마리',
          onIncrease: _refused ? null : () => _setCount(_count + 1),
          onDecrease: _refused ? null : () => _setCount(_count - 1),
          child: GestureDetector(
            key: const ValueKey('dial'),
            behavior: HitTestBehavior.opaque,
            onPanDown: (d) => _drag(d.localPosition, side),
            onPanUpdate: (d) => _drag(d.localPosition, side),
            child: Opacity(
              opacity: _refused ? 0.4 : 1,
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
                          left: 40.15969688873291,
                          top: 220.0098903137207,
                          child: _asset('layer_3456', 8.39026, 4.07027),
                        ),
                        Positioned(
                          left: 99.1996,
                          top: 280.04997732543944,
                          child: _asset('layer_3453', 7.60027, 11.9903),
                        ),
                        Positioned(
                          left: 54.51983754577637,
                          top: 242.61985360107423,
                          child: _asset('layer_3455', 11.4301, 8.48014),
                        ),
                        Positioned(
                          left: 74.91995802764893,
                          top: 266.8202778411865,
                          child: _asset('layer_3454', 6.40001, 6.9),
                        ),
                        Positioned(
                          left: 31.329282085990904,
                          top: 191.42981902313232,
                          child: _asset('layer_3457', 13.4103, 3.68027),
                        ),
                        Positioned(
                          left: 29.630000174045563,
                          top: 163.389980670166,
                          child: _asset('layer_3458', 9.00002, 1.35002),
                        ),
                        Positioned(
                          left: 33.97029044723511,
                          top: 132.96988506774903,
                          child: _asset('layer_3459', 13.1904, 4.7004),
                        ),
                        Positioned(
                          left: 45.32015468406677,
                          top: 104.86000527954101,
                          child: _asset('layer_3460', 8.09021, 4.69021),
                        ),
                        Positioned(
                          left: 61.94959993362427,
                          top: 79.20970002059937,
                          child: _asset('layer_3461', 10.8, 9.31004),
                        ),
                        Positioned(
                          left: 84.26984736099243,
                          top: 58.43025542526245,
                          child: _asset('layer_3462', 5.87005, 7.35005),
                        ),
                        Positioned(
                          left: 110.02995587921143,
                          top: 42.31996877746582,
                          child: _asset('layer_3463', 6.67038, 12.4704),
                        ),
                        Positioned(
                          left: 139.1998529777527,
                          top: 32.820159729003905,
                          child: _asset('layer_3464', 2.73022, 8.81021),
                        ),
                        Positioned(
                          left: 169.2,
                          top: 29.1996,
                          child: _asset('layer_3465', 1.6, 13.6),
                        ),
                        Positioned(
                          left: 198.0698655593872,
                          top: 32.820159729003905,
                          child: _asset('layer_3466', 2.73021, 8.81021),
                        ),
                        Positioned(
                          left: 223.29996135559082,
                          top: 42.31996877746582,
                          child: _asset('layer_3467', 6.67037, 12.4704),
                        ),
                        Positioned(
                          left: 249.8598521118164,
                          top: 58.43025542526245,
                          child: _asset('layer_3468', 5.87005, 7.35005),
                        ),
                        Positioned(
                          left: 267.2496033172607,
                          top: 79.20970002059937,
                          child: _asset('layer_3469', 10.8, 9.31004),
                        ),
                        Positioned(
                          left: 286.59015159606935,
                          top: 104.86000527954101,
                          child: _asset('layer_3470', 8.0902, 4.69021),
                        ),
                        Positioned(
                          left: 292.84030490112303,
                          top: 132.96988506774903,
                          child: _asset('layer_3471', 13.1904, 4.7004),
                        ),
                        Positioned(
                          left: 301.3699951171875,
                          top: 163.389980670166,
                          child: _asset('layer_3472', 9.00002, 1.35002),
                        ),
                        Positioned(
                          left: 295.2592797241211,
                          top: 191.42981902313232,
                          child: _asset('layer_3473', 13.4103, 3.68027),
                        ),
                        Positioned(
                          left: 291.44971028137206,
                          top: 220.0098903137207,
                          child: _asset('layer_3474', 8.39025, 4.07027),
                        ),
                        Positioned(
                          left: 274.0498451965332,
                          top: 242.61985360107423,
                          child: _asset('layer_3475', 11.4301, 8.48014),
                        ),
                        Positioned(
                          left: 258.6799518280029,
                          top: 266.8202778411865,
                          child: _asset('layer_3476', 6.40001, 6.9),
                        ),
                        Positioned(
                          left: 233.1996,
                          top: 280.04997732543944,
                          child: _asset('layer_3477', 7.60027, 11.9903),
                        ),
                        Positioned(
                          left: 51.011159472656246,
                          top: 51.99700335388184,
                          child: _asset('layer_3478', 238, 222.996),
                        ),
                        Positioned(
                          left: 90.11595153808594,
                          top: 248.5018310546875,
                          child: _asset('layer_3479', 32, 32),
                        ),
                        if (_shown > 0)
                          Positioned.fill(
                            child: CustomPaint(painter: _LocalArc(_shown)),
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
                          (86.5, 300.56, '0'),
                          (11.95, 120.59, '3'),
                          (166.5, 2.0, '6'),
                          (321.05, 120.59, '9'),
                          (243.5, 300.56, '12'),
                        ])
                          Positioned(
                            left: v.$1,
                            top: v.$2,
                            child: Text(
                              v.$3,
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
                                    '$_shown',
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
        ),
      );
    },
  );
}

class _LocalArc extends CustomPainter {
  const _LocalArc(this.count);
  final int count;
  @override
  void paint(Canvas c, Size size) {
    c.drawArc(
      Rect.fromCircle(center: const Offset(170, 174), radius: 112),
      135 * math.pi / 180,
      count / 12 * math.pi * 1.5,
      false,
      Paint()
        ..color = const Color(0x592F6B57)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 10
        ..strokeCap = StrokeCap.round
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 6),
    );
    c.drawArc(
      Rect.fromCircle(center: const Offset(170, 170), radius: 112),
      135 * math.pi / 180,
      count / 12 * math.pi * 1.5,
      false,
      Paint()
        ..color = const Color(0xFF2F6B57)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 10
        ..strokeCap = StrokeCap.round,
    );
  }

  @override
  bool shouldRepaint(_LocalArc old) => old.count != count;
}
