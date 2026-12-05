import 'dart:math' as math;
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_svg/flutter_svg.dart';
import '../../../core/design_system/design_system.dart';
import '../../../core/design_system/widgets/app_glass_surface.dart';
import '../../auth/presentation/login_screen.dart';

const petPlayScreenPreviewNotice =
    '이 화면은 Figma 디자인 미리보기입니다. 먹이와 세 마리 상태는 예시이며 실제 캐릭터 섭식이나 급여 기록이 아닙니다. 터치는 가상 먹이 위치만 바꾸며 게임·AI·포인트·실제 기록 저장을 실행하지 않습니다.';
final _openNavigators = Expando<bool>();
Future<void> showPetPlayScreenPreview(BuildContext context) async {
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
        content: const Text(petPlayScreenPreviewNotice),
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
      builder: (_) => const PetPlayScreen.preview(),
    );
    await nav.push(route);
    await route.completed;
  } finally {
    _openNavigators[nav] = false;
  }
}

class PetPlayScreen extends StatefulWidget {
  const PetPlayScreen.preview({super.key});
  @override
  State<PetPlayScreen> createState() => _PreviewState();
}

class _PreviewState extends State<PetPlayScreen> {
  final _messenger = GlobalKey<ScaffoldMessengerState>();
  bool _leaving = false;
  Offset? _lastTap;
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
            alignment: Alignment.center,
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
                  13,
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
                alignment: Alignment.topLeft,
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
          child: Center(
            child: _glass(
              Text(
                '바닥을 누르면 먹이가 떨어져요',
                style: _text(11, const Color(0xFF6B675E)),
              ),
              padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 8),
              radius: 999,
            ),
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
                const ColoredBox(color: Color(0xFFE4DDD3)),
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
                                LayoutBuilder(
                                  builder: (context, box) => Semantics(
                                    label: '가상 먹이 위치 미리보기. 실제 급여가 아닙니다.',
                                    button: true,
                                    onTap: () => setState(
                                      () => _lastTap = const Offset(120, 440),
                                    ),
                                    child: GestureDetector(
                                      key: const ValueKey('stage'),
                                      behavior: HitTestBehavior.opaque,
                                      onTapDown: (details) => setState(
                                        () => _lastTap = Offset(
                                          details.localPosition.dx.clamp(
                                            0,
                                            box.maxWidth - 16,
                                          ),
                                          details.localPosition.dy.clamp(
                                            0,
                                            590,
                                          ),
                                        ),
                                      ),
                                      child: SizedBox(
                                        height: 600,
                                        child: Stack(
                                          children: [
                                            Positioned(
                                              left: box.maxWidth / 2 - 14,
                                              top: 290,
                                              child: _asset('photo', 28, 24),
                                            ),
                                            Positioned(
                                              left: 238 / 342 * box.maxWidth,
                                              top: 272,
                                              child: _asset('heart', 22, 20),
                                            ),
                                            Positioned(
                                              left: 176 / 342 * box.maxWidth,
                                              top: 260,
                                              child: _glass(
                                                Text('군먹!', style: _text(12)),
                                                padding:
                                                    const EdgeInsets.symmetric(
                                                      horizontal: 13,
                                                      vertical: 7,
                                                    ),
                                                radius: 999,
                                              ),
                                            ),
                                            for (var i = 0; i < 3; i++)
                                              Positioned(
                                                left:
                                                    [96.0, 226.0, 66.0][i] /
                                                    342 *
                                                    box.maxWidth,
                                                top: [440.0, 490.0, 530.0][i],
                                                child: _asset(
                                                  'cricket',
                                                  16,
                                                  10,
                                                  slot: 'cricket_$i',
                                                ),
                                              ),
                                            Positioned(
                                              left: 204 / 342 * box.maxWidth,
                                              top: 468,
                                              child: _asset('tap', 44, 44),
                                            ),
                                            if (_lastTap != null)
                                              Positioned(
                                                left: _lastTap!.dx,
                                                top: _lastTap!.dy,
                                                child: _asset(
                                                  'cricket',
                                                  16,
                                                  10,
                                                  slot: 'virtual_food',
                                                ),
                                              ),
                                          ],
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                                const SizedBox(height: 18),
                                Center(
                                  child: DecoratedBox(
                                    decoration: BoxDecoration(
                                      color: const Color(0xFF2F6B57),
                                      borderRadius: BorderRadius.circular(999),
                                    ),
                                    child: Padding(
                                      padding: const EdgeInsets.fromLTRB(
                                        18,
                                        3,
                                        8,
                                        3,
                                      ),
                                      child: Wrap(
                                        alignment: WrapAlignment.center,
                                        crossAxisAlignment:
                                            WrapCrossAlignment.center,
                                        spacing: 10,
                                        runSpacing: 8,
                                        children: [
                                          Text(
                                            '3마리 먹었어요',
                                            style: _text(14, Colors.white),
                                          ),
                                          _pill(
                                            '급여 기록하기',
                                            () => _notice(
                                              '화면 속 급여는 실제 기록에 저장되지 않았습니다.',
                                            ),
                                            selected: true,
                                            key: const ValueKey('record'),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                ),
                                const SizedBox(height: 20),
                                Text(
                                  '화면 속 급여는 실제 기록에 자동 저장되지 않아요',
                                  textAlign: TextAlign.center,
                                  style: _text(11, const Color(0xFF6B675E)),
                                ),
                              ],
                            ),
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

  Widget _asset(String name, double w, double h, {String? slot}) =>
      SvgPicture.asset(
        'assets/images/pet_play_$name.svg',
        key: ValueKey(slot ?? name),
        width: w,
        height: h,
        excludeFromSemantics: true,
      );
}
