import '../../../core/debug_preview/ui_preview_navigation.dart';
import 'dart:math' as math;
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_svg/flutter_svg.dart';
import '../../../core/design_system/design_system.dart';
import '../../../core/design_system/widgets/app_glass_surface.dart';
import '../../auth/presentation/login_screen.dart';

const breedingRecordScreenPreviewNotice =
    '이 화면은 Figma 디자인 미리보기입니다. 개체·성별·날짜·알 개수·온도·예상 해칭일과 남은 일수는 모두 정적인 예시입니다. 번식 데이터를 조회·저장하거나 해칭일을 계산하지 않으며 실제 아기 개체 등록이나 알림을 실행하지 않습니다.';
final _openNavigators = Expando<bool>();
Future<void> showBreedingRecordScreenPreview(BuildContext context) async {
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
        content: const Text(breedingRecordScreenPreviewNotice),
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
      builder: (_) => const BreedingRecordScreen.preview(),
    );
    await nav.push(route);
    await route.completed;
  } finally {
    _openNavigators[nav] = false;
  }
}

class BreedingRecordScreen extends StatefulWidget {
  const BreedingRecordScreen.preview({super.key});
  @override
  State<BreedingRecordScreen> createState() => _PreviewState();
}

class _PreviewState extends State<BreedingRecordScreen> {
  final _messenger = GlobalKey<ScaffoldMessengerState>();
  bool _leaving = false;
  static const _details = [
    ('메이팅일', '2026.08.10'),
    ('산란일 · 알', '2026.09.04 · 2개'),
    ('인큐베이션 온도', '29.5°C'),
    ('예상 해칭일', '2026.10.30'),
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
            child: Text('번식 기록', textAlign: TextAlign.center, style: _text(14)),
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
                  'assets/images/breeding_record_background.png',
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
                                Row(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    for (var i = 0; i < 2; i++) ...[
                                      if (i > 0) const SizedBox(width: 8),
                                      Expanded(
                                        child: _glass(
                                          Column(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            children: [
                                              Text(
                                                i == 0 ? '암컷' : '수컷',
                                                style: _text(
                                                  11,
                                                  const Color(0xFF736E65),
                                                ),
                                              ),
                                              const SizedBox(height: 2),
                                              Text(
                                                i == 0
                                                    ? '욱이 (내 개체)'
                                                    : '썬 (외부 개체)',
                                                style: _text(13),
                                              ),
                                            ],
                                          ),
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 17,
                                            vertical: 15,
                                          ),
                                          radius: 12,
                                        ),
                                      ),
                                    ],
                                  ],
                                ),
                                const SizedBox(height: 18),
                                _glass(
                                  Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.stretch,
                                    children: [
                                      for (
                                        var i = 0;
                                        i < _details.length;
                                        i++
                                      ) ...[
                                        if (i > 0)
                                          const Divider(
                                            height: 1,
                                            thickness: 1,
                                            color: Color(0xFFE6E1D6),
                                          ),
                                        Padding(
                                          padding: const EdgeInsets.symmetric(
                                            vertical: 14,
                                          ),
                                          child: LayoutBuilder(
                                            builder: (context, box) {
                                              final title = Text(
                                                _details[i].$1,
                                                style: _text(13),
                                              );
                                              final value = Text(
                                                _details[i].$2,
                                                style: _text(
                                                  13,
                                                  const Color(0xFF6B675E),
                                                ),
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
                                                        title,
                                                        const SizedBox(
                                                          height: 8,
                                                        ),
                                                        value,
                                                      ],
                                                    )
                                                  : Row(
                                                      children: [
                                                        Expanded(child: title),
                                                        const SizedBox(
                                                          width: 12,
                                                        ),
                                                        value,
                                                      ],
                                                    );
                                            },
                                          ),
                                        ),
                                      ],
                                    ],
                                  ),
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 17,
                                    vertical: 3,
                                  ),
                                ),
                                const SizedBox(height: 18),
                                _glass(
                                  Wrap(
                                    spacing: 10,
                                    runSpacing: 8,
                                    crossAxisAlignment:
                                        WrapCrossAlignment.center,
                                    children: [
                                      DecoratedBox(
                                        decoration: BoxDecoration(
                                          color: const Color(0xFFE4EEDF),
                                          borderRadius: BorderRadius.circular(
                                            999,
                                          ),
                                        ),
                                        child: Padding(
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 8,
                                            vertical: 3,
                                          ),
                                          child: Text(
                                            '해칭까지 D-10',
                                            style: _text(
                                              11,
                                              const Color(0xFF336B41),
                                            ),
                                          ),
                                        ),
                                      ),
                                      Text(
                                        '해칭하면 새끼를 개체로 바로 등록해요',
                                        style: _text(
                                          11,
                                          const Color(0xFF6B675E),
                                        ),
                                      ),
                                    ],
                                  ),
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 17,
                                    vertical: 15,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(height: 6),
                        AppButton(
                          key: const ValueKey('register_baby'),
                          label: '아기 개체 등록',
                          variant: AppButtonVariant.secondary,
                          textStyle: _text(14),
                          onPressed: () => openUiPreviewOr(
                            context,
                            '03',
                            () => _notice('아기 개체 등록 기능은 아직 연결되지 않았습니다.'),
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
