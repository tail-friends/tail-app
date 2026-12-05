import 'dart:math' as math;
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_svg/flutter_svg.dart';
import '../../../core/design_system/design_system.dart';
import '../../../core/design_system/widgets/app_glass_surface.dart';
import '../../auth/presentation/login_screen.dart';

const photoThemeScreenPreviewNotice =
    '이 화면은 Figma 디자인 미리보기입니다. 원본 사진과 읽어낸 요소는 정적인 디자인 예시이며 실제 사진을 읽거나 업로드·AI 분석하지 않습니다. 다시 시도와 적용은 안내만 표시하며 실제 사육장을 변경하지 않습니다.';
final _openNavigators = Expando<bool>();
Future<void> showPhotoThemeScreenPreview(BuildContext context) async {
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
        content: const Text(photoThemeScreenPreviewNotice),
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
      builder: (_) => const PhotoThemeScreen.preview(),
    );
    await nav.push(route);
    await route.completed;
  } finally {
    _openNavigators[nav] = false;
  }
}

class PhotoThemeScreen extends StatefulWidget {
  const PhotoThemeScreen.preview({super.key});
  @override
  State<PhotoThemeScreen> createState() => _PreviewState();
}

class _PreviewState extends State<PhotoThemeScreen> {
  final _messenger = GlobalKey<ScaffoldMessengerState>();
  bool _leaving = false;
  static const _rows = [
    ('바닥재', '샌드 매트'),
    ('벽 색', '짙은 회갈색'),
    ('주요 장식', '바위 2 · 은신처 1 · 식물 1'),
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
          margin: const EdgeInsets.fromLTRB(24, 0, 24, 140),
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
            child: Text(
              '내 사육장 사진으로',
              textAlign: TextAlign.center,
              style: _text(14),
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
                Image.asset(
                  'assets/images/photo_theme_background.png',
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
                                SizedBox(
                                  key: const ValueKey('source_photo'),
                                  height: 170,
                                  child: DecoratedBox(
                                    decoration: BoxDecoration(
                                      borderRadius: BorderRadius.circular(22),
                                      gradient: const LinearGradient(
                                        begin: Alignment.topLeft,
                                        end: Alignment.bottomRight,
                                        stops: [0.125, 0.75],
                                        colors: [
                                          Color(0xFF6B675E),
                                          Color(0xFF2F6B57),
                                        ],
                                      ),
                                    ),
                                    child: Align(
                                      alignment: Alignment.topLeft,
                                      child: Padding(
                                        padding: const EdgeInsets.all(12),
                                        child: _glass(
                                          Text(
                                            '원본 사진',
                                            style: _text(13, Colors.white),
                                          ),
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 13,
                                            vertical: 6,
                                          ),
                                          radius: 999,
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                                const SizedBox(height: 18),
                                Text(
                                  '읽어낸 요소',
                                  style: _text(12, const Color(0xFF6B675E)),
                                ),
                                const SizedBox(height: 18),
                                _glass(
                                  Column(
                                    children: [
                                      for (var i = 0; i < 3; i++) ...[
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
                                          child: Row(
                                            children: [
                                              Expanded(
                                                child: Column(
                                                  crossAxisAlignment:
                                                      CrossAxisAlignment.start,
                                                  children: [
                                                    Text(
                                                      _rows[i].$1,
                                                      style: _text(13),
                                                    ),
                                                    const SizedBox(height: 2),
                                                    Text(
                                                      _rows[i].$2,
                                                      style: _text(
                                                        11,
                                                        const Color(0xFF736E65),
                                                      ),
                                                    ),
                                                  ],
                                                ),
                                              ),
                                              if (i < 2)
                                                SvgPicture.asset(
                                                  'assets/images/photo_theme_${i == 0 ? 'floor' : 'wall'}.svg',
                                                  key: ValueKey('swatch_$i'),
                                                  width: 18,
                                                  height: 18,
                                                  excludeFromSemantics: true,
                                                ),
                                            ],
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
                                Text(
                                  '2D 배경 미리보기',
                                  style: _text(11, const Color(0xFF6B675E)),
                                ),
                                const SizedBox(height: 18),
                                AspectRatio(
                                  key: const ValueKey('habitat'),
                                  aspectRatio: 342 / 150,
                                  child: ClipRRect(
                                    borderRadius: BorderRadius.circular(24),
                                    child: ColoredBox(
                                      color: const Color(0xFFE4DDD3),
                                      child: FittedBox(
                                        child: SizedBox(
                                          width: 342,
                                          height: 150,
                                          child: Stack(
                                            children: [
                                              Positioned(
                                                left: 157,
                                                top: 63,
                                                child: SvgPicture.asset(
                                                  'assets/images/photo_theme_photo.svg',
                                                  key: const ValueKey(
                                                    'photo_icon',
                                                  ),
                                                  width: 28,
                                                  height: 24,
                                                  excludeFromSemantics: true,
                                                ),
                                              ),
                                              Positioned(
                                                left: 40,
                                                top: 100,
                                                child: SvgPicture.asset(
                                                  'assets/images/photo_theme_rock.svg',
                                                  key: const ValueKey('rock'),
                                                  width: 70,
                                                  height: 34,
                                                  excludeFromSemantics: true,
                                                ),
                                              ),
                                              Positioned(
                                                left: 210,
                                                top: 104,
                                                child: SvgPicture.asset(
                                                  'assets/images/photo_theme_hide.svg',
                                                  key: const ValueKey('hide'),
                                                  width: 80,
                                                  height: 44,
                                                  excludeFromSemantics: true,
                                                ),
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
                        Row(
                          children: [
                            Expanded(
                              child: AppButton(
                                key: const ValueKey('retry'),
                                label: '다시 시도',
                                variant: AppButtonVariant.ghost,
                                minHeight:
                                    MediaQuery.textScalerOf(context).scale(14) >
                                        18
                                    ? MediaQuery.textScalerOf(
                                                context,
                                              ).scale(20) *
                                              2 +
                                          28
                                    : 48,
                                textStyle: _text(14),
                                onPressed: () =>
                                    _notice('디자인 미리보기에서는 사진 분석을 다시 실행하지 않습니다.'),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: AppButton(
                                key: const ValueKey('apply'),
                                label:
                                    MediaQuery.textScalerOf(context).scale(14) >
                                        18
                                    ? '평소\n사육장으로'
                                    : '평소 사육장으로',
                                backgroundColor: const Color(0xFF2F6B57),
                                minHeight:
                                    MediaQuery.textScalerOf(context).scale(14) >
                                        18
                                    ? MediaQuery.textScalerOf(
                                                context,
                                              ).scale(20) *
                                              2 +
                                          28
                                    : 48,
                                textStyle: _text(14, Colors.white),
                                onPressed: () =>
                                    _notice('테마 적용 기능은 아직 연결되지 않았습니다.'),
                              ),
                            ),
                          ],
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
