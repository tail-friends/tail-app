import 'dart:math' as math;
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_svg/flutter_svg.dart';
import '../../../core/design_system/design_system.dart';
import '../../../core/design_system/widgets/app_glass_surface.dart';
import '../../auth/presentation/login_screen.dart';
import '../../profile/presentation/notification_time_sheet.dart';

const scheduleAddScreenPreviewNotice =
    '이 화면은 Figma 디자인 미리보기입니다. 일정 이름·요일·개체·시간은 예시이며 입력과 선택은 이 화면에만 유지됩니다. 실제 일정 저장·알림 예약·개체 조회·API 요청을 실행하지 않습니다.';
final _openNavigators = Expando<bool>();
Future<void> showScheduleAddScreenPreview(BuildContext context) async {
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
        content: const Text(scheduleAddScreenPreviewNotice),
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
      builder: (_) => const ScheduleAddScreen.preview(),
    );
    await nav.push(route);
    await route.completed;
  } finally {
    _openNavigators[nav] = false;
  }
}

class ScheduleAddScreen extends StatefulWidget {
  const ScheduleAddScreen.preview({super.key});
  @override
  State<ScheduleAddScreen> createState() => _PreviewState();
}

class _PreviewState extends State<ScheduleAddScreen> {
  final _messenger = GlobalKey<ScaffoldMessengerState>();
  bool _leaving = false;

  final _name = TextEditingController(text: '칼슘 더스팅');
  int _repeat = 1;
  final _days = <int>{0, 3};
  final _pets = <int>{0, 1};
  TimeOfDay _time = const TimeOfDay(hour: 20, minute: 0);
  DateTime? _end;
  bool _pickerOpen = false;
  static const _weekdays = ['월', '화', '수', '목', '금', '토', '일'];
  static const _names = ['욱이', '하루', '레오', '치토'];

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
            child: Text(
              '반복 일정 추가',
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
                  'assets/images/batch_cleaning_background.png',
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
                                AppTextField(
                                  key: const ValueKey('name'),
                                  label: '일정 이름',
                                  controller: _name,
                                  minHeight: 48,
                                  labelStyle: _text(
                                    12,
                                    const Color(0xFF6B675E),
                                  ).copyWith(height: 17 / 12),
                                  textStyle: _text(
                                    13,
                                  ).copyWith(height: 18 / 13),
                                  contentPadding: const EdgeInsets.symmetric(
                                    horizontal: 17,
                                    vertical: 14,
                                  ),
                                ),
                                const SizedBox(height: 18),
                                Text(
                                  '반복',
                                  style: _text(
                                    12,
                                    const Color(0xFF6B675E),
                                  ).copyWith(height: 17 / 12),
                                ),
                                const SizedBox(height: 8),
                                _glass(
                                  Row(
                                    children: [
                                      for (var i = 0; i < 2; i++)
                                        Expanded(child: _repeatTab(i)),
                                    ],
                                  ),
                                  radius: 999,
                                ),
                                const SizedBox(height: 8),
                                Wrap(
                                  spacing: 5,
                                  runSpacing: 6,
                                  children: [
                                    for (var i = 0; i < 7; i++)
                                      _choice(
                                        _weekdays[i],
                                        _days.contains(i),
                                        () => setState(() {
                                          if (_repeat == 1) {
                                            if (!_days.remove(i)) {
                                              _days.add(i);
                                            }
                                          } else {
                                            _notice(
                                              '요일 선택은 요일 지정 모드에서 미리 볼 수 있습니다.',
                                            );
                                          }
                                        }),
                                        ValueKey('day_$i'),
                                        compact: true,
                                      ),
                                  ],
                                ),
                                const SizedBox(height: 14),
                                Text(
                                  '대상 개체',
                                  style: _text(
                                    12,
                                    const Color(0xFF6B675E),
                                  ).copyWith(height: 17 / 12),
                                ),
                                const SizedBox(height: 8),
                                Wrap(
                                  spacing: 8,
                                  runSpacing: 8,
                                  children: [
                                    for (var i = 0; i < 4; i++)
                                      _choice(
                                        _names[i],
                                        _pets.contains(i),
                                        () => setState(() {
                                          if (!_pets.remove(i)) {
                                            _pets.add(i);
                                          }
                                        }),
                                        ValueKey('pet_$i'),
                                      ),
                                  ],
                                ),
                                Text(
                                  '고르지 않으면 모든 개체 공통 일정이 돼요',
                                  style: _text(
                                    11,
                                    const Color(0xFF736E65),
                                  ).copyWith(height: 16 / 11),
                                ),
                                const SizedBox(height: 18),
                                _glass(
                                  Column(
                                    children: [
                                      _option(
                                        '알림 시간',
                                        _timeLabel,
                                        _pickTime,
                                        const ValueKey('time'),
                                      ),
                                      const Divider(
                                        height: 1,
                                        thickness: 1,
                                        color: Color(0xFFE6E1D6),
                                      ),
                                      _option(
                                        '종료일',
                                        _end == null
                                            ? '없음'
                                            : '${_end!.year}.${_end!.month.toString().padLeft(2, '0')}.${_end!.day.toString().padLeft(2, '0')}',
                                        _pickEnd,
                                        const ValueKey('end'),
                                        detail: '지나면 자동으로 끝나요',
                                      ),
                                    ],
                                  ),
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 17,
                                    vertical: 5,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(height: 6),
                        AppButton(
                          key: const ValueKey('save'),
                          label: '저장',
                          onPressed: () {
                            FocusScope.of(context).unfocus();
                            _notice('UI 미리보기입니다. 실제 일정은 저장되지 않았습니다.');
                          },
                          backgroundColor: const Color(0xFF2F6B57),
                          textStyle: _text(14, Colors.white),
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

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  String get _timeLabel =>
      '${_time.hour >= 12 ? '오후' : '오전'} ${(_time.hour + 11) % 12 + 1}:${_time.minute.toString().padLeft(2, '0')}';
  Future<void> _pickTime() async {
    if (_pickerOpen) return;
    _pickerOpen = true;
    FocusScope.of(context).unfocus();
    try {
      final value = await showNotificationTimePreviewSheet(
        context,
        initialTime: _time,
      );
      if (value != null && mounted) {
        setState(() => _time = value);
      }
    } finally {
      _pickerOpen = false;
    }
  }

  Future<void> _pickEnd() async {
    if (_pickerOpen) return;
    _pickerOpen = true;
    FocusScope.of(context).unfocus();
    try {
      final value = await showDatePicker(
        context: context,
        initialDate: _end ?? DateTime(2026, 10, 20),
        firstDate: DateTime(1900),
        lastDate: DateTime(2100, 12, 31),
        helpText: '종료일 미리보기',
        cancelText: '취소',
        confirmText: '선택',
      );
      if (value != null && mounted) {
        setState(() => _end = value);
      }
    } finally {
      _pickerOpen = false;
    }
  }

  Widget _repeatTab(int i) => Semantics(
    button: true,
    selected: _repeat == i,
    label: ['n일마다', '요일 지정'][i],
    onTap: () => setState(() => _repeat = i),
    excludeSemantics: true,
    child: InkWell(
      key: ValueKey('repeat_$i'),
      onTap: () => setState(() => _repeat = i),
      borderRadius: BorderRadius.circular(999),
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 45),
        child: Padding(
          padding: const EdgeInsets.all(4),
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: _repeat == i
                  ? const Color(0xFF2F6B57)
                  : Colors.transparent,
              borderRadius: BorderRadius.circular(999),
            ),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 9),
              child: Text(
                ['n일마다', '요일 지정'][i],
                textAlign: TextAlign.center,
                style: _text(
                  12,
                  _repeat == i ? Colors.white : const Color(0xFF736E65),
                ).copyWith(height: 17 / 12),
              ),
            ),
          ),
        ),
      ),
    ),
  );
  Widget _choice(
    String label,
    bool selected,
    VoidCallback action,
    Key key, {
    bool compact = false,
  }) {
    final visual = AppGlassSurface(
      borderRadius: BorderRadius.circular(999),
      gradient: selected
          ? const LinearGradient(colors: [Color(0xFF2F6B57), Color(0xFF2F6B57)])
          : AppColors.glassStrongGradient,
      padding: compact
          ? EdgeInsets.zero
          : const EdgeInsets.symmetric(horizontal: 15, vertical: 9),
      child: compact
          ? SizedBox.square(
              dimension: 40,
              child: Center(
                child: Text(
                  label,
                  style: _text(
                    12,
                    selected ? Colors.white : const Color(0xFF736E65),
                  ).copyWith(height: 17 / 12),
                ),
              ),
            )
          : Text(
              label,
              style: _text(
                12,
                selected ? Colors.white : const Color(0xFF6B675E),
              ).copyWith(height: 17 / 12),
            ),
    );
    return Semantics(
      button: true,
      selected: selected,
      label: label,
      onTap: action,
      excludeSemantics: true,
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
            child: visual,
          ),
        ),
      ),
    );
  }

  Widget _option(
    String title,
    String value,
    VoidCallback action,
    Key key, {
    String? detail,
  }) => Semantics(
    button: true,
    label: '$title $value',
    onTap: action,
    excludeSemantics: true,
    child: InkWell(
      key: key,
      onTap: action,
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 48),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 14),
          child: LayoutBuilder(
            builder: (context, box) {
              final label = Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: _text(13).copyWith(height: 18 / 13)),
                  if (detail != null) ...[
                    const SizedBox(height: 3),
                    Text(
                      detail,
                      style: _text(
                        11,
                        const Color(0xFF736E65),
                      ).copyWith(height: 16 / 11),
                    ),
                  ],
                ],
              );
              final text = Text(
                value,
                style: _text(
                  13,
                  const Color(0xFF6B675E),
                ).copyWith(height: 18 / 13),
              );
              return MediaQuery.textScalerOf(context).scale(13) > 19
                  ? Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [label, const SizedBox(height: 8), text],
                    )
                  : Row(
                      children: [
                        Expanded(child: label),
                        const SizedBox(width: 12),
                        text,
                      ],
                    );
            },
          ),
        ),
      ),
    ),
  );
}
