import '../../../core/debug_preview/ui_preview_navigation.dart';
import 'dart:math' as math;
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_svg/flutter_svg.dart';
import '../../../core/design_system/design_system.dart';
import '../../../core/design_system/widgets/app_glass_surface.dart';
import '../../auth/presentation/login_screen.dart';

TextStyle _text(double size) => TextStyle(
  fontFamily: 'Jua',
  fontSize: size,
  height: (size == 11 ? 14 : 19) / size,
  color: const Color(0xFF2B2A26),
);

class CareCalendarScreen extends StatefulWidget {
  const CareCalendarScreen.preview({super.key});
  @override
  State<CareCalendarScreen> createState() => _PreviewState();
}

class _PreviewState extends State<CareCalendarScreen> {
  int _day = 20;
  static const _marks = {
    3: 0,
    6: 1,
    8: 2,
    10: 0,
    13: 3,
    14: 0,
    17: 0,
    20: 1,
    22: 4,
  };
  DateTime _month = DateTime(2026, 10);
  bool get _exampleMonth => _month.year == 2026 && _month.month == 10;
  int get _days => DateTime(_month.year, _month.month + 1, 0).day;
  int get _offset => _month.weekday % 7;
  void _changeMonth(int delta) {
    if (UiPreviewNavigationScope.maybeOf(context) == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('다른 달 조회는 아직 연결되지 않았습니다. 예시 2026년 10월만 표시합니다.'),
        ),
      );
      return;
    }
    setState(() {
      _month = DateTime(_month.year, _month.month + delta);
      _day = 1;
    });
  }

  Widget _glass(
    Widget child, {
    double radius = 24,
    EdgeInsets padding = EdgeInsets.zero,
  }) => AppGlassSurface(
    borderRadius: BorderRadius.circular(radius),
    gradient: AppColors.glassSoftGradient,
    padding: padding,
    child: child,
  );
  Widget _calendar() => _glass(
    LayoutBuilder(
      builder: (c, b) {
        final scale = MediaQuery.textScalerOf(c);
        final width = math.max(
          b.maxWidth,
          7.0 * math.max(44.0, scale.scale(26) + 12),
        );
        final cell = width / 7;
        final height = math.max(44.0, scale.scale(19) + 14);
        return SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          key: const ValueKey('care_calendar_grid_scroll'),
          child: SizedBox(
            width: width,
            child: Column(
              children: [
                Row(
                  children: [
                    for (final day in ['일', '월', '화', '수', '목', '금', '토'])
                      SizedBox(
                        width: cell,
                        child: Padding(
                          padding: const EdgeInsets.only(bottom: 6),
                          child: Text(
                            day,
                            style: _text(11),
                            textAlign: TextAlign.center,
                          ),
                        ),
                      ),
                  ],
                ),
                for (var week = 0; week < ((_offset + _days + 6) ~/ 7); week++)
                  Padding(
                    padding: const EdgeInsets.only(top: 4),
                    child: Row(
                      children: [
                        for (var col = 0; col < 7; col++)
                          Builder(
                            builder: (inner) {
                              final day = week * 7 + col - _offset + 1;
                              if (day < 1 || day > _days) {
                                return SizedBox(width: cell, height: height);
                              }
                              return SizedBox(
                                width: cell,
                                height: height,
                                child: Semantics(
                                  selected: day == _day,
                                  button: true,
                                  label:
                                      '${_month.year}년 ${_month.month}월 $day일 선택',
                                  child: InkWell(
                                    key: ValueKey('calendar_day_$day'),
                                    onTap: () => setState(() => _day = day),
                                    borderRadius: BorderRadius.circular(12),
                                    child: Container(
                                      margin: const EdgeInsets.symmetric(
                                        horizontal: 2,
                                      ),
                                      decoration: BoxDecoration(
                                        color: day == _day
                                            ? Colors.white
                                            : null,
                                        borderRadius: BorderRadius.circular(12),
                                        boxShadow: day == _day
                                            ? const [
                                                BoxShadow(
                                                  color: Color(0x1A3D2E1F),
                                                  blurRadius: 8,
                                                  offset: Offset(0, 2),
                                                ),
                                              ]
                                            : null,
                                      ),
                                      child: Column(
                                        mainAxisAlignment:
                                            MainAxisAlignment.center,
                                        children: [
                                          Text(
                                            '$day',
                                            style: _text(day > 20 ? 11 : 13),
                                          ),
                                          const SizedBox(height: 3),
                                          SizedBox(
                                            width: 20,
                                            height: 4,
                                            child:
                                                _exampleMonth &&
                                                    _marks.containsKey(day)
                                                ? SvgPicture.asset(
                                                    'assets/images/care_calendar_mark_${_marks[day]}.svg',
                                                    excludeFromSemantics: true,
                                                  )
                                                : null,
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                ),
                              );
                            },
                          ),
                      ],
                    ),
                  ),
              ],
            ),
          ),
        );
      },
    ),
    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 16),
  );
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
              child: SingleChildScrollView(
                key: const ValueKey('care_calendar_scroll'),
                padding: EdgeInsets.fromLTRB(
                  24,
                  math.max(4, 58 - MediaQuery.paddingOf(context).top),
                  24,
                  24,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    LayoutBuilder(
                      builder: (c, b) {
                        final month = Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            IconButton(
                              tooltip: '이전 달',
                              onPressed: () => _changeMonth(-1),
                              icon: SvgPicture.asset(
                                'assets/icons/terms_chevron_left.svg',
                                width: 14,
                                height: 14,
                              ),
                            ),
                            Flexible(
                              child: Text(
                                '${_month.year}년 ${_month.month}월',
                                style: _text(13),
                                textAlign: TextAlign.center,
                              ),
                            ),
                            IconButton(
                              tooltip: '다음 달',
                              onPressed: () => _changeMonth(1),
                              icon: SvgPicture.asset(
                                'assets/icons/home_metric_chevron_right.svg',
                                width: 14,
                                height: 14,
                              ),
                            ),
                          ],
                        );
                        final back = IconButton(
                          key: const ValueKey('calendar_back'),
                          tooltip: '뒤로가기',
                          onPressed: () => Navigator.maybePop(context),
                          icon: _glass(
                            SizedBox.square(
                              dimension: 36,
                              child: Center(
                                child: SvgPicture.asset(
                                  'assets/icons/terms_chevron_left.svg',
                                  width: 16,
                                  height: 16,
                                ),
                              ),
                            ),
                            radius: 999,
                          ),
                        );
                        final today = TextButton(
                          key: const ValueKey('calendar_today'),
                          onPressed: () => setState(() {
                            _month = DateTime(2026, 10);
                            _day = 20;
                          }),
                          child: _glass(
                            Text('오늘', style: _text(12)),
                            radius: 999,
                            padding: const EdgeInsets.symmetric(
                              horizontal: 14,
                              vertical: 7,
                            ),
                          ),
                        );
                        return b.maxWidth < 330 ||
                                MediaQuery.textScalerOf(c).scale(13) > 18
                            ? Column(
                                children: [
                                  Row(children: [back, const Spacer(), today]),
                                  Center(child: month),
                                ],
                              )
                            : Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [back, month, today],
                              );
                      },
                    ),
                    const SizedBox(height: 18),
                    _calendar(),
                    const SizedBox(height: 18),
                    Wrap(
                      spacing: 12,
                      runSpacing: 8,
                      children: [
                        for (var i = 0; i < 4; i++)
                          Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              SvgPicture.asset(
                                'assets/images/care_calendar_mark_${i + 5}.svg',
                                width: 6,
                                height: 6,
                                excludeFromSemantics: true,
                              ),
                              const SizedBox(width: 5),
                              Text(
                                ['급여', '체중', '탈피', '예정'][i],
                                style: _text(11),
                              ),
                            ],
                          ),
                      ],
                    ),
                    const SizedBox(height: 18),
                    Text(
                      _exampleMonth && _day == 20
                          ? '10월 20일 화요일'
                          : '${_month.month}월 $_day일 · 디자인 예시',
                      key: const ValueKey('calendar_selected_day'),
                      style: _text(12),
                    ),
                    const SizedBox(height: 18),
                    if (_exampleMonth && _day == 20)
                      _glass(
                        Column(
                          children: [
                            AppRecordRow(
                              title: '체중',
                              meta: '53.4g · +1.4g',
                              trailing: '09:12',
                              icon: SvgPicture.asset(
                                'assets/icons/record_weight.svg',
                                width: 16,
                                height: 16,
                              ),
                              titleStyle: _text(13),
                              metaStyle: _text(11),
                              trailingStyle: _text(12),
                            ),
                            const Divider(height: 1, color: Color(0xFFE6E1D6)),
                            AppRecordRow(
                              title: '급여',
                              meta: '귀뚜라미 5마리 · 칼슘',
                              trailing: '09:05',
                              icon: SvgPicture.asset(
                                'assets/icons/record_feed.svg',
                                width: 16,
                                height: 16,
                              ),
                              titleStyle: _text(13),
                              metaStyle: _text(11),
                              trailingStyle: _text(12),
                            ),
                          ],
                        ),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 4,
                        ),
                      )
                    else
                      _glass(
                        Padding(
                          padding: const EdgeInsets.all(20),
                          child: Text(
                            '선택한 날짜의 상세 기록은 디자인 예시가 제공되지 않았습니다.',
                            style: _text(13),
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
    );
  }
}
