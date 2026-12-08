import '../../../core/debug_preview/ui_preview_navigation.dart';
import 'dart:math' as math;
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_svg/flutter_svg.dart';
import '../../../core/design_system/design_system.dart';
import '../../../core/design_system/widgets/app_glass_surface.dart';
import '../../auth/presentation/login_screen.dart';

const sheddingHistoryScreenPreviewNotice =
    '이 화면은 Figma 디자인 미리보기입니다. 평균 주기·예상 날짜·횟수·주기 진행·지난 탈피와 신호 안내는 정적인 시안입니다. 실제 주기·날짜 계산이나 건강 판단·기록 조회·저장을 실행하지 않습니다.';
final _openNavigators = Expando<bool>();
Future<void> showSheddingHistoryScreenPreview(BuildContext context) async {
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
        content: const Text(sheddingHistoryScreenPreviewNotice),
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
      builder: (_) => const SheddingHistoryScreen.preview(),
    );
    await nav.push(route);
    await route.completed;
  } finally {
    _openNavigators[nav] = false;
  }
}

class SheddingHistoryScreen extends StatefulWidget {
  const SheddingHistoryScreen.preview({super.key});
  @override
  State<SheddingHistoryScreen> createState() => _PreviewState();
}

class _PreviewState extends State<SheddingHistoryScreen> {
  final _messenger = GlobalKey<ScaffoldMessengerState>();
  bool _leaving = false;
  static const _metrics = [
    ('평균 주기', '21일'),
    ('다음 예상', '10월 29일'),
    ('올해', '9회'),
  ];
  static const _history = [
    ('10월 8일', '발가락 확인 완료'),
    ('9월 17일', '꼬리 끝 허물 제거'),
    ('8월 26일', ''),
    ('8월 4일', ''),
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
            child: Text('탈피', textAlign: TextAlign.center, style: _text(14)),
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
                  'assets/images/shedding_history_background.png',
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
                                LayoutBuilder(
                                  builder: (context, box) {
                                    final items = [
                                      for (var i = 0; i < 3; i++) _summary(i),
                                    ];
                                    return box.maxWidth < 310 ||
                                            MediaQuery.textScalerOf(
                                                  context,
                                                ).scale(11) >
                                                14
                                        ? Column(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.stretch,
                                            children: [
                                              for (var i = 0; i < 3; i++) ...[
                                                if (i > 0)
                                                  const SizedBox(height: 8),
                                                items[i],
                                              ],
                                            ],
                                          )
                                        : Row(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            children: [
                                              for (var i = 0; i < 3; i++) ...[
                                                if (i > 0)
                                                  const SizedBox(width: 8),
                                                Expanded(child: items[i]),
                                              ],
                                            ],
                                          );
                                  },
                                ),
                                const SizedBox(height: 20),
                                _glass(
                                  Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.stretch,
                                    children: [
                                      Row(
                                        children: [
                                          Expanded(
                                            child: Text(
                                              '이번 주기',
                                              style: _text(
                                                13,
                                                const Color(0xFF6B675E),
                                              ),
                                            ),
                                          ),
                                          Text('12 / 21일', style: _text(13)),
                                        ],
                                      ),
                                      const SizedBox(height: 8),
                                      Semantics(
                                        label:
                                            '디자인 예시 주기21칸 중12칸 강조. 실제 계산 결과가 아닙니다.',
                                        child: Row(
                                          children: [
                                            for (var i = 0; i < 21; i++) ...[
                                              if (i > 0)
                                                const SizedBox(width: 3),
                                              Expanded(
                                                child: SizedBox(
                                                  key: ValueKey('segment_$i'),
                                                  height: 6,
                                                  child: DecoratedBox(
                                                    decoration: BoxDecoration(
                                                      color: i < 12
                                                          ? const Color(
                                                              0xFF2B2A26,
                                                            )
                                                          : const Color(
                                                              0xFFE6E1D6,
                                                            ),
                                                      borderRadius:
                                                          BorderRadius.circular(
                                                            3,
                                                          ),
                                                    ),
                                                  ),
                                                ),
                                              ),
                                            ],
                                          ],
                                        ),
                                      ),
                                      const SizedBox(height: 8),
                                      Text(
                                        '눈이 뿌옇게 변하면 탈피가 가까워진 신호예요',
                                        style: _text(
                                          11,
                                          const Color(0xFF736E65),
                                        ),
                                      ),
                                    ],
                                  ),
                                  padding: const EdgeInsets.all(19),
                                ),
                                const SizedBox(height: 20),
                                Text(
                                  '지난 탈피',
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
                                        i < _history.length;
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
                                            horizontal: 17,
                                            vertical: 12,
                                          ),
                                          child: LayoutBuilder(
                                            builder: (context, box) {
                                              final detail = Column(
                                                crossAxisAlignment:
                                                    CrossAxisAlignment.start,
                                                children: [
                                                  Text(
                                                    _history[i].$1,
                                                    style: _text(13),
                                                  ),
                                                  if (_history[i].$2.isNotEmpty)
                                                    Text(
                                                      _history[i].$2,
                                                      style: _text(
                                                        11,
                                                        const Color(0xFF736E65),
                                                      ),
                                                    ),
                                                ],
                                              );
                                              final badge = DecoratedBox(
                                                decoration: BoxDecoration(
                                                  color: i == 1
                                                      ? const Color(0xFFFBEBD3)
                                                      : const Color(0xFFF3EFE6),
                                                  borderRadius:
                                                      BorderRadius.circular(
                                                        999,
                                                      ),
                                                ),
                                                child: Padding(
                                                  padding:
                                                      const EdgeInsets.symmetric(
                                                        horizontal: 10,
                                                        vertical: 4,
                                                      ),
                                                  child: Text(
                                                    i == 1 ? '부분 탈피' : '완전 탈피',
                                                    style: _text(
                                                      11,
                                                      i == 1
                                                          ? const Color(
                                                              0xFF96570C,
                                                            )
                                                          : const Color(
                                                              0xFF6B675E,
                                                            ),
                                                    ),
                                                  ),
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
                                                        detail,
                                                        const SizedBox(
                                                          height: 8,
                                                        ),
                                                        badge,
                                                      ],
                                                    )
                                                  : Row(
                                                      children: [
                                                        Expanded(child: detail),
                                                        const SizedBox(
                                                          width: 10,
                                                        ),
                                                        badge,
                                                      ],
                                                    );
                                            },
                                          ),
                                        ),
                                      ],
                                    ],
                                  ),
                                  padding: const EdgeInsets.symmetric(
                                    vertical: 1,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(height: 6),
                        AppButton(
                          key: const ValueKey('record'),
                          label: '탈피 기록하기',
                          variant: AppButtonVariant.secondary,
                          textStyle: _text(14),
                          onPressed: () => openUiPreviewOr(
                            context,
                            '04-1',
                            () => _notice('탈피 기록 기능은 아직 연결되지 않았습니다.'),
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

  Widget _summary(int i) => AppGlassSurface(
    key: ValueKey('summary_$i'),
    borderRadius: BorderRadius.circular(12),
    gradient: AppColors.glassSoftGradient,
    padding: const EdgeInsets.symmetric(horizontal: 17, vertical: 15),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          _metrics[i].$1,
          style: _text(11, const Color(0xFF6B675E)).copyWith(height: 1.4),
        ),
        const SizedBox(height: 4),
        Text(
          _metrics[i].$2,
          style: _text(16).copyWith(height: 1.3, letterSpacing: -0.1),
        ),
      ],
    ),
  );
}
