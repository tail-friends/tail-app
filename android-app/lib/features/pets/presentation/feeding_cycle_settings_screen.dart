import 'dart:math' as math;
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_svg/flutter_svg.dart';
import '../../../core/design_system/design_system.dart';
import '../../../core/design_system/widgets/app_glass_surface.dart';
import '../../auth/presentation/login_screen.dart';
import '../../profile/presentation/notification_time_sheet.dart';

TextStyle _text(double size, {Color color = const Color(0xFF2B2A26)}) =>
    TextStyle(
      fontFamily: 'Jua',
      fontSize: size,
      height:
          (size == 13
              ? 19
              : size == 11
              ? 14
              : size == 16
              ? 22
              : size + 6) /
          size,
      color: color,
    );

class FeedingCycleSelection {
  const FeedingCycleSelection(this.days, this.time);
  final int days;
  final TimeOfDay time;
}

final _open = Expando<bool>();
Future<FeedingCycleSelection?> showFeedingCycleSettingsSheet(
  BuildContext context, {
  int initialDays = 4,
  TimeOfDay initialTime = const TimeOfDay(hour: 20, minute: 0),
  bool service = false,
}) async {
  if ((!kDebugMode && !service) || !context.mounted) return null;
  assert(initialDays >= 1 && initialDays <= (service ? 60 : 21));
  final navigator = Navigator.of(context);
  if (_open[navigator] == true) return null;
  _open[navigator] = true;
  try {
    return await showModalBottomSheet<FeedingCycleSelection>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: Colors.transparent,
      barrierColor: const Color(0x332F6B57),
      barrierLabel: '급여 주기 설정 취소',
      builder: (_) => FeedingCycleSettingsSheet(
        initialDays: initialDays,
        initialTime: initialTime,
        service: service,
      ),
    );
  } finally {
    _open[navigator] = false;
  }
}

class FeedingCycleSettingsSheet extends StatefulWidget {
  const FeedingCycleSettingsSheet({
    this.initialDays = 4,
    this.initialTime = const TimeOfDay(hour: 20, minute: 0),
    this.service = false,
    super.key,
  });
  final int initialDays;
  final TimeOfDay initialTime;
  final bool service;
  @override
  State<FeedingCycleSettingsSheet> createState() => _SheetState();
}

class _SheetState extends State<FeedingCycleSettingsSheet> {
  late int _days = widget.initialDays;
  late TimeOfDay _time = widget.initialTime;
  late final _controller = FixedExtentScrollController(initialItem: _days - 1);
  bool _finished = false;
  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _finish(bool save) {
    if (_finished) return;
    _finished = true;
    Navigator.pop(context, save ? FeedingCycleSelection(_days, _time) : null);
  }

  String get _timeLabel =>
      '${_time.hour >= 12 ? '오후' : '오전'} ${(_time.hour + 11) % 12 + 1}:${_time.minute.toString().padLeft(2, '0')}';
  @override
  Widget build(BuildContext context) {
    final extent = math.max(
      39.0,
      MediaQuery.textScalerOf(context).scale(19) + 12,
    );
    return AppGlassSurface(
      key: const ValueKey('feeding_cycle_sheet'),
      borderRadius: const BorderRadius.vertical(top: Radius.circular(32)),
      gradient: const LinearGradient(colors: [Colors.white, Colors.white]),
      blur: 12,
      child: SingleChildScrollView(
        padding: EdgeInsets.fromLTRB(
          25,
          11,
          25,
          math.max(34, MediaQuery.viewPaddingOf(context).bottom),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Center(
              child: Container(
                width: 32,
                height: 4,
                decoration: BoxDecoration(
                  color: const Color(0xFFE6E1D6),
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            const SizedBox(height: 20),
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('급여 주기', style: _text(16)),
                      Text(
                        widget.service
                            ? '선택 후 정보 수정 화면에서 저장해 주세요'
                            : '주기에 맞춰 급여 알림을 보내드려요',
                        style: _text(11, color: const Color(0xFF736E65)),
                      ),
                    ],
                  ),
                ),
                Semantics(
                  label: '급여 주기 닫기',
                  button: true,
                  child: InkWell(
                    key: const ValueKey('feeding_cycle_close'),
                    onTap: () => _finish(false),
                    borderRadius: BorderRadius.circular(999),
                    child: SizedBox.square(
                      dimension: 44,
                      child: Center(
                        child: AppGlassSurface(
                          borderRadius: BorderRadius.circular(999),
                          child: SizedBox.square(
                            dimension: 36,
                            child: Center(
                              child: SvgPicture.asset(
                                'assets/icons/notification_time_close.svg',
                                width: 16,
                                height: 16,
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
            const SizedBox(height: 20),
            Center(
              child: SizedBox(
                width: 180,
                height: extent * 7 + 2,
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    AppGlassSurface(
                      borderRadius: BorderRadius.circular(999),
                      gradient: const LinearGradient(
                        colors: [Colors.white, Colors.white],
                      ),
                      borderColor: const Color(0xFFE6E1D6),
                      boxShadow: const [
                        BoxShadow(
                          color: Color(0x193D2E1F),
                          blurRadius: 8,
                          offset: Offset(0, 2),
                        ),
                      ],
                      child: SizedBox(width: 180, height: extent + 2),
                    ),
                    ListWheelScrollView.useDelegate(
                      key: const ValueKey('feeding_cycle_wheel'),
                      controller: _controller,
                      itemExtent: extent,
                      diameterRatio: 100,
                      perspective: 0.001,
                      physics: const FixedExtentScrollPhysics(),
                      onSelectedItemChanged: (i) =>
                          setState(() => _days = i + 1),
                      childDelegate: ListWheelChildBuilderDelegate(
                        childCount: widget.service ? 60 : 21,
                        builder: (c, i) {
                          final delta = (i + 1 - _days).abs();
                          return Semantics(
                            selected: i + 1 == _days,
                            label: '${i + 1}일마다',
                            child: Opacity(
                              opacity: delta == 0
                                  ? 1.0
                                  : delta == 1
                                  ? 0.6
                                  : delta == 2
                                  ? 0.35
                                  : 0.2,
                              child: Center(
                                child: Text('${i + 1}일마다', style: _text(13)),
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 20),
            if (!widget.service)
              AppGlassSurface(
                borderRadius: BorderRadius.circular(22),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    InkWell(
                      key: const ValueKey('feeding_cycle_time'),
                      onTap: () async {
                        final value = await showNotificationTimePreviewSheet(
                          context,
                          initialTime: _time,
                        );
                        if (mounted && value != null) {
                          setState(() => _time = value);
                        }
                      },
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 14,
                        ),
                        child: Row(
                          children: [
                            Expanded(
                              child: Text(
                                '알림 시간',
                                style: _text(
                                  13,
                                  color: const Color(0xFF6B675E),
                                ),
                              ),
                            ),
                            Text(_timeLabel, style: _text(13)),
                            const SizedBox(width: 4),
                            SvgPicture.asset(
                              'assets/icons/home_metric_chevron_right.svg',
                              width: 14,
                              height: 14,
                            ),
                          ],
                        ),
                      ),
                    ),
                    const Divider(height: 1, color: Color(0xFFE6E1D6)),
                    Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 14,
                      ),
                      child: Wrap(
                        alignment: WrapAlignment.spaceBetween,
                        spacing: 20,
                        runSpacing: 4,
                        children: [
                          Text(
                            '다음 급여',
                            style: _text(13, color: const Color(0xFF6B675E)),
                          ),
                          Text('10월 24일 (토)', style: _text(13)),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            const SizedBox(height: 20),
            AppButton(
              key: const ValueKey('feeding_cycle_save'),
              label: widget.service ? '정보 수정에 반영' : '저장',
              minHeight: 48,
              backgroundColor: const Color(0xFF2F6B57),
              textStyle: _text(14),
              onPressed: () => _finish(true),
            ),
          ],
        ),
      ),
    );
  }
}

/// Static Figma background and a local modal selection; never schedules alerts.
class FeedingCycleSettingsScreen extends StatefulWidget {
  const FeedingCycleSettingsScreen.preview({super.key});
  @override
  State<FeedingCycleSettingsScreen> createState() => _ScreenState();
}

class _ScreenState extends State<FeedingCycleSettingsScreen> {
  int _days = 4;
  TimeOfDay _time = const TimeOfDay(hour: 20, minute: 0);
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && kDebugMode) _openSheet();
    });
  }

  Future<void> _openSheet() async {
    final value = await showFeedingCycleSettingsSheet(
      context,
      initialDays: _days,
      initialTime: _time,
    );
    if (!mounted || value == null) return;
    setState(() {
      _days = value.days;
      _time = value.time;
    });
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        const SnackBar(content: Text('UI 미리보기입니다. 실제 급여 주기나 알림은 저장되지 않았습니다.')),
      );
  }

  void _notice() => ScaffoldMessenger.of(
    context,
  ).showSnackBar(const SnackBar(content: Text('아직 연결되지 않은 미리보기 기능입니다.')));
  Widget _glass(
    Widget child, {
    EdgeInsets padding = EdgeInsets.zero,
    double radius = 22,
  }) => AppGlassSurface(
    borderRadius: BorderRadius.circular(radius),
    gradient: AppColors.glassSoftGradient,
    padding: padding,
    child: child,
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
          children: [
            Positioned(
              top: 0,
              left: 0,
              right: 0,
              height: 844,
              child: Image.asset(
                'assets/images/feeding_cycle_background.png',
                fit: BoxFit.fill,
                excludeFromSemantics: true,
              ),
            ),
            SafeArea(
              child: SingleChildScrollView(
                padding: EdgeInsets.fromLTRB(
                  24,
                  math.max(4, 58 - MediaQuery.paddingOf(context).top),
                  24,
                  24,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        IconButton(
                          tooltip: '뒤로가기',
                          onPressed: () => Navigator.maybePop(context),
                          padding: EdgeInsets.zero,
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
                        ),
                        TextButton(
                          onPressed: _notice,
                          child: _glass(
                            Text('편집', style: _text(13)),
                            padding: const EdgeInsets.symmetric(
                              horizontal: 14,
                              vertical: 8,
                            ),
                            radius: 999,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 18),
                    _glass(const SizedBox(height: 248), radius: 24),
                    const SizedBox(height: 24),
                    Text('욱이', style: _text(24)),
                    Text('레오파드 게코 · 수컷 · 함께한 지 1년 1개월', style: _text(11)),
                    const SizedBox(height: 18),
                    Row(
                      children: [
                        for (final item in [
                          ('해칭', '2024.07'),
                          ('급여 주기', '$_days일'),
                          ('사육장', '45×45'),
                        ])
                          Expanded(
                            child: Padding(
                              padding: const EdgeInsets.only(right: 4),
                              child: InkWell(
                                onTap: item.$1 == '급여 주기'
                                    ? _openSheet
                                    : _notice,
                                child: _glass(
                                  Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(item.$1, style: _text(11)),
                                      Text(item.$2, style: _text(13)),
                                    ],
                                  ),
                                  padding: const EdgeInsets.all(14),
                                  radius: 12,
                                ),
                              ),
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: 18),
                    _glass(
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Wrap(
                            alignment: WrapAlignment.spaceBetween,
                            crossAxisAlignment: WrapCrossAlignment.center,
                            children: [
                              Text('체중\n52 g', style: _text(13)),
                              Wrap(
                                children: [
                                  for (final range in ['1M', '6M', '1Y'])
                                    TextButton(
                                      onPressed: _notice,
                                      child: Text(range, style: _text(11)),
                                    ),
                                ],
                              ),
                            ],
                          ),
                          SizedBox(
                            height: 84,
                            child: LayoutBuilder(
                              builder: (c, b) => Stack(
                                children: [
                                  Positioned(
                                    left: 0,
                                    right: 0,
                                    top: 19.5,
                                    height: 53,
                                    child: SvgPicture.asset(
                                      'assets/images/feeding_cycle_graph_0.svg',
                                      fit: BoxFit.fill,
                                    ),
                                  ),
                                  Positioned(
                                    left: b.maxWidth * .0129,
                                    right: b.maxWidth * .0129,
                                    top: 12,
                                    height: 68,
                                    child: SvgPicture.asset(
                                      'assets/images/feeding_cycle_graph_1.svg',
                                      fit: BoxFit.fill,
                                    ),
                                  ),
                                  Positioned(
                                    left: b.maxWidth * .0105,
                                    right: b.maxWidth * .0105,
                                    top: 11.25,
                                    height: 57.5,
                                    child: SvgPicture.asset(
                                      'assets/images/feeding_cycle_graph_2.svg',
                                      fit: BoxFit.fill,
                                    ),
                                  ),
                                  Positioned(
                                    right: 0,
                                    top: 7.8,
                                    width: 8.4,
                                    height: 8.4,
                                    child: SvgPicture.asset(
                                      'assets/images/feeding_cycle_graph_3.svg',
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              for (final m in [
                                '5월',
                                '6월',
                                '7월',
                                '8월',
                                '9월',
                                '10월',
                              ])
                                Expanded(
                                  child: Text(
                                    m,
                                    style: _text(11),
                                    textAlign: TextAlign.center,
                                  ),
                                ),
                            ],
                          ),
                        ],
                      ),
                      padding: const EdgeInsets.all(18),
                    ),
                    const SizedBox(height: 24),
                    Text('최근 기록', style: _text(14)),
                    const SizedBox(height: 18),
                    _glass(
                      Column(
                        children: [
                          AppRecordRow(
                            title: '급여',
                            meta: '귀뚜라미 5마리',
                            trailing: '10.17',
                            icon: SvgPicture.asset(
                              'assets/icons/record_feed.svg',
                              width: 16,
                              height: 16,
                            ),
                          ),
                          AppRecordRow(
                            title: '체중',
                            meta: '52 g',
                            trailing: '10.15',
                            icon: SvgPicture.asset(
                              'assets/icons/record_weight.svg',
                              width: 16,
                              height: 16,
                            ),
                          ),
                          AppRecordRow(
                            title: '탈피',
                            meta: '완전 탈피',
                            trailing: '10.08',
                            icon: SvgPicture.asset(
                              'assets/icons/pet_detail_empty_shed.svg',
                              width: 16,
                              height: 16,
                            ),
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
