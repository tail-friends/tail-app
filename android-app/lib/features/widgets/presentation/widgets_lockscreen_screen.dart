import 'dart:math' as math;
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../../core/design_system/design_system.dart';
import '../../../core/design_system/widgets/app_glass_surface.dart';
import '../../auth/presentation/login_screen.dart';

TextStyle _text(
  double size, {
  Color color = const Color(0xFF2B2A26),
  double? height,
}) => TextStyle(
  fontFamily: 'Jua',
  fontSize: size,
  height: height ?? (size == 11 ? 14 : 19) / size,
  color: color,
);

/// An in-app illustration of the Figma widget concept, never an OS widget.
class WidgetsLockscreenScreen extends StatelessWidget {
  const WidgetsLockscreenScreen.preview({super.key});
  @override
  Widget build(BuildContext context) {
    if (!kDebugMode) return const LoginScreen();
    final safeTop = MediaQuery.paddingOf(context).top;
    final top = math.max(0.0, 12 - safeTop);
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: const SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.dark,
      ),
      child: Scaffold(
        backgroundColor: const Color(0xFFFAF7F0),
        body: Stack(
          fit: StackFit.expand,
          children: [
            Image.asset(
              'assets/images/widgets_lockscreen_background.png',
              fit: BoxFit.cover,
              excludeFromSemantics: true,
            ),
            SafeArea(
              child: SingleChildScrollView(
                key: const ValueKey('widget_concept_scroll'),
                padding: EdgeInsets.fromLTRB(24, top, 24, 24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Center(
                      child: Container(
                        key: const ValueKey('widget_concept_island'),
                        padding: const EdgeInsets.fromLTRB(10, 6, 14, 6),
                        decoration: BoxDecoration(
                          color: const Color(0xFF2F6B57),
                          borderRadius: BorderRadius.circular(999),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const SizedBox(width: 12, height: 18),
                            const SizedBox(width: 8),
                            Flexible(
                              child: Text(
                                '욱이 오늘 급여',
                                style: _text(13, color: Colors.white),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    SizedBox(height: math.max(24.0, 80 - safeTop - top - 31)),
                    Text(
                      '10월 20일 화요일',
                      textAlign: TextAlign.center,
                      style: _text(14, height: 20 / 14),
                    ),
                    Text(
                      '9:41',
                      key: const ValueKey('widget_concept_clock'),
                      textAlign: TextAlign.center,
                      style: _text(
                        78,
                        height: 80 / 78,
                      ).copyWith(letterSpacing: -2),
                    ),
                    const SizedBox(height: 30),
                    Center(
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 271),
                        child: AppGlassSurface(
                          key: const ValueKey('lock_widget_concept'),
                          borderRadius: BorderRadius.circular(22),
                          blur: 10,
                          borderColor: Colors.transparent,
                          gradient: const LinearGradient(
                            colors: [Color(0x38FFFFFF), Color(0x38FFFFFF)],
                          ),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 10,
                          ),
                          child: Row(
                            children: [
                              const SizedBox(width: 16.8, height: 25.2),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text('욱이 · 오늘 급여', style: _text(13)),
                                    Text(
                                      '레오 2일 지남 · 하루 D-2',
                                      style: _text(
                                        13,
                                        color: const Color(0xFF6B675E),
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
                    const SizedBox(height: 234),
                    AppGlassSurface(
                      key: const ValueKey('home_widget_concept'),
                      borderRadius: BorderRadius.circular(24),
                      blur: 10,
                      borderColor: Colors.transparent,
                      gradient: const LinearGradient(
                        colors: [Color(0xD9FAF7F0), Color(0xD9FAF7F0)],
                      ),
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Row(
                            children: [
                              const SizedBox(width: 36, height: 54),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text('욱이', style: _text(13)),
                                    const SizedBox(height: 2),
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 8,
                                        vertical: 3,
                                      ),
                                      decoration: BoxDecoration(
                                        color: const Color(0xFFFBEBD3),
                                        borderRadius: BorderRadius.circular(
                                          999,
                                        ),
                                      ),
                                      child: Text(
                                        '오늘 급여',
                                        style: _text(
                                          11,
                                          color: const Color(0xFF96570C),
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 10),
                          AppButton(
                            key: const ValueKey('widget_concept_feed'),
                            label: '급여 완료',
                            backgroundColor: const Color(0xFF2F6B57),
                            minHeight: 44,
                            textStyle: _text(13),
                            onPressed: () => ScaffoldMessenger.of(context)
                              ..hideCurrentSnackBar()
                              ..showSnackBar(
                                const SnackBar(
                                  content: Text(
                                    '디자인 미리보기입니다. 실제 급여 기록이나 시스템 위젯은 변경되지 않았습니다.',
                                  ),
                                ),
                              ),
                          ),
                          const SizedBox(height: 10),
                          Text(
                            '홈 화면 위젯 · 여러 마리면 보일 개체를 골라요',
                            style: _text(11, color: const Color(0xFF736E65)),
                          ),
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
    );
  }
}
