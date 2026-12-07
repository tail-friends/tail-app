import '../../../core/debug_preview/ui_preview_navigation.dart';
import 'dart:math' as math;
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_svg/flutter_svg.dart';
import '../../../core/design_system/design_system.dart';
import '../../../core/design_system/widgets/app_glass_surface.dart';
import '../../auth/presentation/login_screen.dart';

const scheduleInventoryScreenPreviewNotice =
    '이 화면은 Figma 디자인 미리보기입니다. 반복 일정·오늘·남은 일수·재고 수량과 부족 상태는 정적 예시입니다. 실제 일정 계산, 재고 조회·차감·저장, 알림 예약을 실행하지 않습니다. 탭은 선택 표시만 바뀌며 추가는 미연결 상태입니다.';
final _openNavigators = Expando<bool>();
Future<void> showScheduleInventoryScreenPreview(BuildContext context) async {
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
        content: const Text(scheduleInventoryScreenPreviewNotice),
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
      builder: (_) => const ScheduleInventoryScreen.preview(),
    );
    await nav.push(route);
    await route.completed;
  } finally {
    _openNavigators[nav] = false;
  }
}

class ScheduleInventoryScreen extends StatefulWidget {
  const ScheduleInventoryScreen.preview({super.key});
  @override
  State<ScheduleInventoryScreen> createState() => _PreviewState();
}

class _PreviewState extends State<ScheduleInventoryScreen> {
  final _messenger = GlobalKey<ScaffoldMessengerState>();
  bool _leaving = false;
  int _selected = 0;
  static const _schedules = [
    ('칼슘 더스팅', '욱이 · 하루 · 매주 월·목', '오늘'),
    ('멀티비타민', '욱이 · 매주 토', 'D-4'),
    ('UVB 램프 교체', '치토 · 180일마다', 'D-42'),
    ('바닥재 전체 교체', '공통 · 30일마다', 'D-9'),
  ];
  static const _inventory = [
    ('귀뚜라미', '기준 수량 30마리 아래예요', '20마리 남음'),
    ('밀웜', '급여 기록 때 자동 차감', '140마리'),
    ('냉동 마우스 (S)', '급여 기록 때 자동 차감', '6마리'),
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
  void _notice(String message) {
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
  Widget _pill(String label, VoidCallback action, {Key? key}) => Semantics(
    button: true,
    label: label,
    onTap: action,
    excludeSemantics: true,
    child: GestureDetector(
      key: key,
      onTap: action,
      behavior: HitTestBehavior.opaque,
      child: SizedBox(
        width: 50 + (MediaQuery.textScalerOf(context).scale(12) - 12) * 2,
        height: math.max(44, MediaQuery.textScalerOf(context).scale(16) + 16),
        child: Align(
          alignment: Alignment.topCenter,
          child: _glass(
            Text(label, style: _text(12, const Color(0xFF6B675E))),
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
            radius: 999,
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
            child: Text(
              '일정 · 재고',
              textAlign: TextAlign.center,
              style: _text(14),
            ),
          ),
        ),
        _pill(
          '추가',
          () => openUiPreviewOr(
            context,
            '14-1',
            () => _notice('일정 추가 기능은 아직 연결되지 않았습니다.'),
          ),
          key: const ValueKey('add'),
        ),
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
                  'assets/images/schedule_inventory_background.png',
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
                                _glass(
                                  Row(
                                    children: [
                                      for (var i = 0; i < 2; i++)
                                        Expanded(child: _tab(i)),
                                    ],
                                  ),
                                  radius: 999,
                                ),
                                const SizedBox(height: 16),
                                _glass(
                                  Column(
                                    children: [
                                      for (
                                        var i = 0;
                                        i < _schedules.length;
                                        i++
                                      ) ...[
                                        if (i > 0)
                                          const Divider(
                                            height: 1,
                                            thickness: 1,
                                            color: Color(0xFFE6E1D6),
                                          ),
                                        _row(
                                          _schedules[i].$1,
                                          _schedules[i].$2,
                                          _schedules[i].$3,
                                          i == 0
                                              ? const Color(0xFF96570C)
                                              : const Color(0xFF336B41),
                                          badge: true,
                                        ),
                                      ],
                                    ],
                                  ),
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 17,
                                    vertical: 3,
                                  ),
                                ),
                                const SizedBox(height: 22),
                                Text(
                                  '먹이 재고',
                                  style: _text(13, const Color(0xFF6B675E)),
                                ),
                                const SizedBox(height: 18),
                                _glass(
                                  Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.stretch,
                                    children: [
                                      for (
                                        var i = 0;
                                        i < _inventory.length;
                                        i++
                                      ) ...[
                                        if (i > 0)
                                          const Divider(
                                            height: 1,
                                            thickness: 1,
                                            color: Color(0xFFE6E1D6),
                                          ),
                                        _row(
                                          _inventory[i].$1,
                                          _inventory[i].$2,
                                          _inventory[i].$3,
                                          i == 0
                                              ? const Color(0xFF96570C)
                                              : const Color(0xFF2B2A26),
                                        ),
                                      ],
                                    ],
                                  ),
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 17,
                                    vertical: 3,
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

  Widget _tab(int i) => Semantics(
    button: true,
    selected: _selected == i,
    label: ['반복 일정', '먹이 재고'][i],
    onTap: () => setState(() => _selected = i),
    excludeSemantics: true,
    child: InkWell(
      key: ValueKey('tab_$i'),
      onTap: () => setState(() => _selected = i),
      borderRadius: BorderRadius.circular(999),
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 44),
        child: Padding(
          padding: const EdgeInsets.all(4),
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: _selected == i ? Colors.white : Colors.transparent,
              borderRadius: BorderRadius.circular(999),
              border: _selected == i
                  ? Border.all(color: const Color(0xE6E6E1D6))
                  : null,
            ),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 9),
              child: Text(
                ['반복 일정', '먹이 재고'][i],
                textAlign: TextAlign.center,
                style: _text(
                  12,
                  _selected == i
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
  Widget _row(
    String title,
    String detail,
    String status,
    Color color, {
    bool badge = false,
  }) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 14),
    child: LayoutBuilder(
      builder: (context, box) {
        final text = Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: _text(13)),
            const SizedBox(height: 2),
            Text(detail, style: _text(11, const Color(0xFF736E65))),
          ],
        );
        final value = badge
            ? DecoratedBox(
                decoration: BoxDecoration(
                  color: status == '오늘'
                      ? const Color(0xFFFBEBD3)
                      : const Color(0xFFE4EEDF),
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 3,
                  ),
                  child: Text(status, style: _text(11, color)),
                ),
              )
            : Text(status, style: _text(status == '20마리 남음' ? 11 : 13, color));
        return MediaQuery.textScalerOf(context).scale(13) > 19
            ? Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [text, const SizedBox(height: 8), value],
              )
            : Row(
                children: [
                  Expanded(child: text),
                  const SizedBox(width: 12),
                  value,
                ],
              );
      },
    ),
  );
}
