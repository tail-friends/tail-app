import 'dart:math' as math;
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_svg/flutter_svg.dart';
import '../../../core/design_system/design_system.dart';
import '../../../core/design_system/widgets/app_glass_surface.dart';
import '../../auth/presentation/login_screen.dart';

const cohabitationScreenPreviewNotice =
    '이 화면은 Figma 디자인 미리보기입니다. 이름과 선택 상태는 예시이며 실제 동물 합사를 권장하지 않습니다. 개체 조회·변경·저장 없이 화면에서만 최대 네 친구를 선택합니다.';
final _openNavigators = Expando<bool>();
Future<void> showCohabitationScreenPreview(BuildContext context) async {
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
        content: const Text(cohabitationScreenPreviewNotice),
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
      builder: (_) => const CohabitationScreen.preview(),
    );
    await nav.push(route);
    await route.completed;
  } finally {
    _openNavigators[nav] = false;
  }
}

class CohabitationScreen extends StatefulWidget {
  const CohabitationScreen.preview({super.key});
  @override
  State<CohabitationScreen> createState() => _PreviewState();
}

class _PreviewState extends State<CohabitationScreen> {
  final _messenger = GlobalKey<ScaffoldMessengerState>();
  bool _leaving = false;
  static const _names = ['욱이', '레오', '하루', '치토'];
  final _selected = <int>{0, 1, 2};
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
            child: Text('합사 보기', textAlign: TextAlign.center, style: _text(14)),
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
                  'assets/images/home_first_visit_background.png',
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
                                Semantics(
                                  label: '예시 사육장. 캐릭터 이미지는 원본처럼 비어 있습니다.',
                                  child: AspectRatio(
                                    key: const ValueKey('habitat'),
                                    aspectRatio: 342 / 300,
                                    child: DecoratedBox(
                                      decoration: BoxDecoration(
                                        color: const Color(0xFFE4DDD3),
                                        borderRadius: BorderRadius.circular(24),
                                        border: Border.all(
                                          color: const Color(0xE6FFFFFF),
                                        ),
                                      ),
                                      child: Center(
                                        child: SvgPicture.asset(
                                          'assets/images/cohabitation_photo.svg',
                                          key: const ValueKey('photo'),
                                          width: 28,
                                          height: 24,
                                          excludeFromSemantics: true,
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                                const SizedBox(height: 18),
                                Wrap(
                                  spacing: 8,
                                  runSpacing: 8,
                                  children: [
                                    for (var i = 0; i < _names.length; i++)
                                      _pill(
                                        _names[i],
                                        () => setState(() {
                                          if (!_selected.remove(i)) {
                                            _selected.add(i);
                                          }
                                        }),
                                        selected: _selected.contains(i),
                                        key: ValueKey('pet_$i'),
                                      ),
                                  ],
                                ),
                                const SizedBox(height: 6),
                                Text(
                                  '최대 4마리까지 함께 볼 수 있어요',
                                  style: _text(11, const Color(0xFF736E65)),
                                ),
                                const SizedBox(height: 18),
                                _glass(
                                  Text(
                                    '실제 합사를 권하는 것은 아니에요 · 화면에서만 함께 보여요',
                                    style: _text(11, const Color(0xFF96570C)),
                                  ),
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 15,
                                    vertical: 13,
                                  ),
                                  gradient: const LinearGradient(
                                    begin: Alignment.topLeft,
                                    end: Alignment.bottomRight,
                                    colors: [
                                      Color(0xE0FFFFFF),
                                      Color(0xBFF3E2C2),
                                    ],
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
              ],
            ),
          ),
        ),
      ),
    );
  }
}
