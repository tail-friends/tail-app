import '../../../core/debug_preview/ui_preview_navigation.dart';
import 'dart:math' as math;
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_svg/flutter_svg.dart';
import '../../../core/design_system/design_system.dart';
import '../../../core/design_system/widgets/app_glass_surface.dart';
import '../../auth/presentation/login_screen.dart';

TextStyle _text(double size, {Color color = const Color(0xFF2B2A26)}) =>
    TextStyle(
      fontFamily: 'Jua',
      fontSize: size,
      height:
          (size == 19
              ? 26
              : size == 11
              ? 14
              : 16) /
          size,
      color: color,
    );

Widget _periodOption({
  required String label,
  required bool selected,
  required Key optionKey,
  required VoidCallback onPressed,
}) => Semantics(
  selected: selected,
  button: true,
  label: label,
  child: InkWell(
    key: optionKey,
    onTap: onPressed,
    borderRadius: BorderRadius.circular(999),
    child: ConstrainedBox(
      constraints: const BoxConstraints(minWidth: 44, minHeight: 44),
      child: Align(
        widthFactor: 1,
        heightFactor: 1,
        child: Container(
          margin: const EdgeInsets.symmetric(horizontal: 3),
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
          decoration: BoxDecoration(
            color: selected ? Colors.white : Colors.transparent,
            border: Border.all(
              color: selected ? const Color(0xE6E6E1D6) : Colors.transparent,
            ),
            borderRadius: BorderRadius.circular(999),
            boxShadow: selected
                ? const [
                    BoxShadow(
                      color: Color(0x193D2E1F),
                      offset: Offset(0, 2),
                      blurRadius: 8,
                    ),
                  ]
                : null,
          ),
          child: Text(
            label,
            style: _text(12).copyWith(
              color: selected
                  ? const Color(0xFF2B2A26)
                  : const Color(0xFF736E65),
            ),
          ),
        ),
      ),
    ),
  ),
);

class CareWeeklyScreen extends StatelessWidget {
  const CareWeeklyScreen.preview({super.key});
  void _notice(BuildContext c) => ScaffoldMessenger.of(c)
    ..hideCurrentSnackBar()
    ..showSnackBar(
      const SnackBar(
        content: Text('별도 디자인 미리보기 기능입니다. 실제 기록이나 예측은 변경되지 않았습니다.'),
      ),
    );
  Widget _glass(
    Widget child, {
    double radius = 22,
    EdgeInsets padding = EdgeInsets.zero,
  }) => AppGlassSurface(
    borderRadius: BorderRadius.circular(radius),
    gradient: AppColors.glassSoftGradient,
    padding: padding,
    child: child,
  );
  Widget _grid(BuildContext context) {
    final factor = math.max(
      1.0,
      MediaQuery.textScalerOf(context).scale(12) / 12,
    );
    final cellWidth = 36 * factor,
        labelWidth = 48 * factor,
        dayHeight = 36 * factor,
        rowHeight = 30 * factor;
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      key: const ValueKey('care_week_grid_scroll'),
      child: SizedBox(
        width: labelWidth + cellWidth * 7,
        child: Stack(
          children: [
            Positioned(
              left: labelWidth + 6 * cellWidth + 1,
              top: 0,
              bottom: 0,
              width: cellWidth - 2,
              child: _glass(const SizedBox(), radius: 14),
            ),
            Column(
              children: [
                Row(
                  children: [
                    SizedBox(width: labelWidth),
                    for (var i = 0; i < 7; i++)
                      SizedBox(
                        width: cellWidth,
                        height: dayHeight,
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              ['수', '목', '금', '토', '일', '월', '화'][i],
                              style: _text(10),
                            ),
                            Text('${14 + i}', style: _text(12)),
                          ],
                        ),
                      ),
                  ],
                ),
                for (var row = 0; row < 3; row++) ...[
                  const SizedBox(height: 2),
                  Row(
                    children: [
                      SizedBox(
                        width: labelWidth,
                        child: Text(
                          ['급여', '체중', '탈피'][row],
                          style: _text(11, color: const Color(0xFF736E65)),
                        ),
                      ),
                      for (var day = 0; day < 7; day++)
                        Semantics(
                          label:
                              '10월 ${14 + day}일 ${['급여', '체중', '탈피'][row]}, ${row == 0 && [0, 2, 6].contains(day) || row == 1 && [1, 6].contains(day) ? '기록 있음' : '기록 없음'}, 디자인 예시',
                          child: SizedBox(
                            width: cellWidth,
                            height: rowHeight,
                            child: Center(
                              child: SvgPicture.asset(
                                'assets/images/care_weekly_${row == 0 && [0, 2, 6].contains(day) || row == 1 && [1, 6].contains(day) ? 'filled' : 'empty'}.svg',
                                width: 36,
                                height: 30,
                                excludeFromSemantics: true,
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                ],
              ],
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (!kDebugMode) return const LoginScreen();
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
              'assets/images/weight_trend_background.png',
              fit: BoxFit.cover,
              excludeFromSemantics: true,
            ),
            SafeArea(
              minimum: const EdgeInsets.fromLTRB(24, 0, 24, 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Expanded(
                    child: SingleChildScrollView(
                      key: const ValueKey('care_week_scroll'),
                      padding: EdgeInsets.only(
                        top: math.max(
                          4,
                          62 - MediaQuery.paddingOf(context).top,
                        ),
                        bottom: 24,
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Row(
                            children: [
                              Stack(
                                children: [
                                  Positioned.fill(
                                    top: 4,
                                    bottom: 4,
                                    child: AppGlassSurface(
                                      borderRadius: BorderRadius.circular(999),
                                      gradient: AppColors.glassSoftGradient,
                                      child: const SizedBox(),
                                    ),
                                  ),
                                  Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      _periodOption(
                                        label: '오늘',
                                        selected: false,
                                        optionKey: const ValueKey(
                                          'weekly_period_오늘',
                                        ),
                                        onPressed: () => openUiPreviewOr(
                                          context,
                                          '07',
                                          () => _notice(context),
                                        ),
                                      ),
                                      _periodOption(
                                        label: '주간',
                                        selected: true,
                                        optionKey: const ValueKey(
                                          'weekly_period_주간',
                                        ),
                                        onPressed: () {},
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                              const Spacer(),
                              IconButton(
                                tooltip: '케어 캘린더',
                                padding: EdgeInsets.zero,
                                constraints: const BoxConstraints(
                                  minWidth: 44,
                                  minHeight: 44,
                                ),
                                onPressed: () => openUiPreviewOr(
                                  context,
                                  '07-2',
                                  () => _notice(context),
                                ),
                                icon: _glass(
                                  SizedBox.square(
                                    dimension: 36,
                                    child: Center(
                                      child: SvgPicture.asset(
                                        'assets/images/care_fed_imgIconCalendar.svg',
                                        width: 16,
                                        height: 16,
                                      ),
                                    ),
                                  ),
                                  radius: 999,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 12),
                          Text(
                            '이번 주 욱이는\n잘 지냈어요',
                            style: _text(19).copyWith(letterSpacing: -.4),
                          ),
                          const SizedBox(height: 20),
                          Text(
                            '10월 14일 – 10월 20일',
                            style: _text(11, color: const Color(0xFF736E65)),
                          ),
                          const SizedBox(height: 20),
                          _glass(
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                _grid(context),
                                const SizedBox(height: 10),
                                Wrap(
                                  alignment: WrapAlignment.spaceBetween,
                                  spacing: 12,
                                  runSpacing: 4,
                                  children: [
                                    Text('기록한 날 4일 / 7일', style: _text(11)),
                                    Text('탈피 예정 · 10월 29일', style: _text(11)),
                                  ],
                                ),
                              ],
                            ),
                            padding: const EdgeInsets.all(18),
                          ),
                          const SizedBox(height: 20),
                          LayoutBuilder(
                            builder: (c, b) {
                              final cards = [
                                for (final item in [
                                  ('급여', '3', '회'),
                                  ('체중', '+1.4', 'g'),
                                  ('탈피', '0', '회'),
                                ])
                                  _glass(
                                    Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(item.$1, style: _text(11)),
                                        const SizedBox(height: 6),
                                        Text.rich(
                                          TextSpan(
                                            children: [
                                              TextSpan(
                                                text: item.$2,
                                                style: _text(16),
                                              ),
                                              TextSpan(
                                                text: ' ${item.$3}',
                                                style: _text(11),
                                              ),
                                            ],
                                          ),
                                        ),
                                      ],
                                    ),
                                    padding: const EdgeInsets.all(16),
                                    radius: 12,
                                  ),
                              ];
                              return MediaQuery.textScalerOf(c).scale(13) > 18
                                  ? Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.stretch,
                                      children: [
                                        for (final card in cards)
                                          Padding(
                                            padding: const EdgeInsets.only(
                                              bottom: 8,
                                            ),
                                            child: card,
                                          ),
                                      ],
                                    )
                                  : Row(
                                      children: [
                                        for (
                                          var i = 0;
                                          i < cards.length;
                                          i++
                                        ) ...[
                                          if (i > 0) const SizedBox(width: 8),
                                          Expanded(child: cards[i]),
                                        ],
                                      ],
                                    );
                            },
                          ),
                          const SizedBox(height: 20),
                          Container(
                            padding: const EdgeInsets.all(14),
                            decoration: BoxDecoration(
                              color: const Color(0xFF2F6B57),
                              borderRadius: BorderRadius.circular(22),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  '다음 주쯤 탈피가 예상돼요',
                                  style: _text(13, color: Colors.white),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  '습식 은신처를 준비하고 습도를 60%로 맞춰 주세요',
                                  style: _text(11, color: Colors.white),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  AppBottomNavigation(
                    currentTab: AppTab.records,
                    onTabSelected: (tab) {
                      if (tab != AppTab.records) _notice(context);
                    },
                    labelStyle: _text(10),
                    labelMaxLines: 2,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
