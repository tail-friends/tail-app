import 'dart:math' as math;
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_svg/flutter_svg.dart';
import '../../../core/design_system/design_system.dart';
import '../../../core/design_system/widgets/app_glass_surface.dart';
import '../../auth/presentation/login_screen.dart';
import 'animal_cooling_controller.dart';

const coolingModeScreenPreviewNotice =
    '이 화면은 Figma 디자인 미리보기입니다. 날짜와 휴면 상태는 예시이고 스위치·달력은 로컬 UI만 변경합니다. 실제 동물의 휴면 유도 지침이 아니며 급여 알림·거식 경고·돌봄 상태·캐릭터·저장은 변경되지 않습니다.';
final _openNavigators = Expando<bool>();
Future<void> showCoolingModeScreenPreview(BuildContext context) async {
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
        content: const Text(coolingModeScreenPreviewNotice),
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
      builder: (_) => const CoolingModeScreen.preview(),
    );
    await nav.push(route);
    await route.completed;
  } finally {
    _openNavigators[nav] = false;
  }
}

class CoolingModeScreen extends StatefulWidget {
  const CoolingModeScreen.preview({super.key});
  @override
  State<CoolingModeScreen> createState() => _PreviewState();
}

final _sheetNavigators = Expando<bool>();
Future<bool?> showAnimalCoolingSheet(
  BuildContext context,
  AnimalCoolingController controller,
) async {
  final nav = Navigator.of(context);
  if (_sheetNavigators[nav] == true) return null;
  _sheetNavigators[nav] = true;
  final route = ModalBottomSheetRoute<bool>(
    builder: (_) => ListenableBuilder(
      listenable: controller,
      builder: (context, _) {
        if (controller.phase == AnimalCoolingPhase.signedOut ||
            !controller.repository.canChangeCooling) {
          return const Material(
            child: SafeArea(
              child: Padding(
                padding: EdgeInsets.all(24),
                child: Text('쿨링 설정은 로그인 연결 후 사용할 수 있습니다.'),
              ),
            ),
          );
        }
        return PopScope(
          canPop: !controller.busy,
          child: _Sheet(controller: controller),
        );
      },
    ),
    isScrollControlled: true,
    useSafeArea: true,
    enableDrag: false,
    backgroundColor: Colors.transparent,
    modalBarrierColor: const Color(0x332F6B57),
  );
  void changed() {
    if (controller.phase == AnimalCoolingPhase.saved && route.isCurrent) {
      nav.pop(true);
    }
  }

  controller.addListener(changed);
  try {
    final result = await nav.push(route);
    await route.completed;
    return result;
  } finally {
    controller.removeListener(changed);
    _sheetNavigators[nav] = false;
  }
}

Future<void> showCoolingModeScreenSheet(BuildContext context) async {
  if (!kDebugMode || !context.mounted) return;
  final nav = Navigator.of(context);
  if (_sheetNavigators[nav] == true) return;
  _sheetNavigators[nav] = true;
  try {
    final route = ModalBottomSheetRoute<void>(
      builder: (_) => const _Sheet(),
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: Colors.transparent,
      modalBarrierColor: const Color(0x332F6B57),
    );
    await nav.push(route);
    await route.completed;
  } finally {
    _sheetNavigators[nav] = false;
  }
}

class _PreviewState extends State<CoolingModeScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      if (!mounted || !kDebugMode) return;
      await showCoolingModeScreenSheet(context);
      if (!mounted) return;
      final nav = Navigator.of(context);
      if (nav.canPop()) {
        nav.pop();
      } else {
        nav.pushReplacement<void, void>(
          MaterialPageRoute(builder: (_) => const LoginScreen()),
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) =>
      !kDebugMode ? const LoginScreen() : const _Backdrop();
}

TextStyle _style(double size, [Color color = const Color(0xFF2B2A26)]) =>
    AppTypography.bodyRegular.copyWith(
      fontFamily: 'Jua',
      fontSize: size,
      height:
          (size == 11
              ? 14
              : size == 12
              ? 16
              : size == 13
              ? 19
              : size == 16
              ? 22
              : size == 24
              ? 32
              : size == 28
              ? 32
              : size + 4) /
          size,
      color: color,
      letterSpacing: size == 24
          ? -0.6
          : size == 28
          ? -1
          : 0,
    );
Widget _glass(
  Widget child, {
  double radius = 22,
  EdgeInsetsGeometry? padding,
  bool soft = false,
}) => AppGlassSurface(
  borderRadius: BorderRadius.circular(radius),
  gradient: soft ? AppColors.glassSoftGradient : AppColors.glassStrongGradient,
  padding: padding,
  child: child,
);

class _Backdrop extends StatelessWidget {
  const _Backdrop();
  @override
  Widget build(BuildContext context) => AnnotatedRegion<SystemUiOverlayStyle>(
    value: const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.dark,
      systemNavigationBarColor: Colors.transparent,
      systemNavigationBarIconBrightness: Brightness.dark,
    ),
    child: Scaffold(
      backgroundColor: const Color(0xFFFAF7F0),
      body: Stack(
        fit: StackFit.expand,
        children: [
          Image.asset(
            'assets/images/cooling_mode_background.png',
            fit: BoxFit.cover,
            excludeFromSemantics: true,
          ),
          SafeArea(
            child: SingleChildScrollView(
              child: Padding(
                padding: EdgeInsets.fromLTRB(
                  24,
                  math.max(0, 54 - MediaQuery.paddingOf(context).top),
                  24,
                  24,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    SizedBox(
                      height: 230,
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          color: const Color(0xFFE4DDD3),
                          borderRadius: BorderRadius.circular(24),
                        ),
                        child: Stack(
                          children: [
                            Center(
                              child: SvgPicture.asset(
                                'assets/icons/cooling_mode_photo.svg',
                                width: 28,
                                height: 24,
                                excludeFromSemantics: true,
                              ),
                            ),
                            Positioned(
                              left: 12,
                              top: 12,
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
                            Positioned(
                              right: 12,
                              top: 12,
                              child: _glass(
                                Text('수정', style: _style(12)),
                                radius: 999,
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 14,
                                  vertical: 8,
                                ),
                              ),
                            ),
                            Positioned(
                              left: 176,
                              top: 74,
                              child: _glass(
                                Text('오늘 밥 먹는 날!', style: _style(12)),
                                radius: 999,
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 12,
                                  vertical: 7,
                                ),
                              ),
                            ),
                            Positioned(
                              left: 12,
                              bottom: 12,
                              child: _glass(
                                Text('사막 · 평소', style: _style(12)),
                                radius: 999,
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 14,
                                  vertical: 8,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 20),
                    Text('욱이', style: _style(24)),
                    const SizedBox(height: 2),
                    Text(
                      '레오파드 게코 · 탠저린 · 수컷 · 생후 2년 3개월',
                      style: _style(11, const Color(0xFF6B675E)),
                    ),
                    const SizedBox(height: 20),
                    _glass(
                      Row(
                        children: [
                          for (final entry in [
                            ('다음 급여', '오늘', '4일 주기'),
                            ('마지막 탈피', '12일 전', '평균 21일'),
                            ('체중', '53.4g', '+1.4g'),
                          ])
                            Expanded(
                              child: Padding(
                                padding: const EdgeInsets.all(12),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(entry.$1, style: _style(11)),
                                    const SizedBox(height: 4),
                                    Text(
                                      entry.$2,
                                      style: _style(
                                        16,
                                        entry.$1 == '다음 급여'
                                            ? const Color(0xFF96570C)
                                            : const Color(0xFF2B2A26),
                                      ),
                                    ),
                                    const SizedBox(height: 4),
                                    Text(entry.$3, style: _style(11)),
                                  ],
                                ),
                              ),
                            ),
                        ],
                      ),
                      soft: true,
                      padding: const EdgeInsets.all(7),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    ),
  );
}

class _Sheet extends StatefulWidget {
  const _Sheet({this.controller});
  final AnimalCoolingController? controller;
  @override
  State<_Sheet> createState() => _SheetState();
}

class _SheetState extends State<_Sheet> {
  bool _showingNotice = false;
  DateTime _start = DateTime(2026, 11, 15), _end = DateTime(2027, 2, 20);
  bool _enabled = true, _picking = false;
  bool get _service => widget.controller != null;
  bool get _canEdit => widget.controller?.canEdit ?? true;
  bool get _selectedEnabled => widget.controller?.enabled ?? _enabled;
  void _close() {
    if (widget.controller?.busy != true) Navigator.pop(context);
  }

  DateTime? _selectedDate(bool start) {
    if (!_service) return start ? _start : _end;
    final value = start
        ? widget.controller!.startDate
        : widget.controller!.endDate;
    return value == null ? null : DateTime.parse(value);
  }

  Future<void> _save() async {
    if (_service) {
      await widget.controller!.save();
      return;
    }
    if (_showingNotice) return;
    _showingNotice = true;
    try {
      await showDialog<void>(
        context: context,
        builder: (c) => AlertDialog(
          scrollable: true,
          content: const Text(
            '쿨링 기능은 아직 연결되지 않았습니다. 실제 돌봄 설정이나 알림은 변경되지 않았습니다.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(c),
              child: const Text('확인'),
            ),
          ],
        ),
      );
    } finally {
      _showingNotice = false;
    }
  }

  Widget _header() => ConstrainedBox(
    constraints: const BoxConstraints(minHeight: 44),
    child: Row(
      children: [
        Expanded(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('쿨링(휴면) 모드', style: _style(16)),
              Text(
                '기간 동안 급여 알림과 거식 경고를 멈춰요',
                style: _style(11, const Color(0xFF736E65)),
              ),
            ],
          ),
        ),
        Semantics(
          label: _service ? '쿨링 기간 설정' : '쿨링 모드 디자인 예시',
          child: Switch(
            key: const ValueKey('mode'),
            value: _selectedEnabled,
            activeThumbColor: Colors.white,
            activeTrackColor: const Color(0xFF2F6B57),
            onChanged: !_canEdit
                ? null
                : (v) => _service
                      ? widget.controller!.setEnabled(v)
                      : setState(() => _enabled = v),
          ),
        ),
        Semantics(
          button: true,
          label: '닫기',
          excludeSemantics: true,
          onTap: _close,
          child: GestureDetector(
            key: const ValueKey('close'),
            behavior: HitTestBehavior.opaque,
            onTap: _close,
            child: SizedBox.square(
              dimension: 44,
              child: Center(
                child: _glass(
                  SizedBox.square(
                    dimension: 36,
                    child: Center(
                      child: SvgPicture.asset(
                        'assets/icons/notification_time_close.svg',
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
      ],
    ),
  );
  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) {
      final keyboard = MediaQuery.viewInsetsOf(context).bottom;
      return Padding(
        padding: EdgeInsets.only(bottom: keyboard),
        child: ConstrainedBox(
          constraints: BoxConstraints(
            minHeight:
                MediaQuery.textScalerOf(context).scale(11) <= 14 &&
                    keyboard == 0
                ? math.min(385, math.max(0, box.maxHeight - keyboard))
                : 0,
            maxHeight: math.max(0, box.maxHeight - keyboard),
          ),
          child: Material(
            color: Colors.white,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(32)),
            clipBehavior: Clip.antiAlias,
            child: SingleChildScrollView(
              key: const ValueKey('content_scroll'),
              padding: EdgeInsets.fromLTRB(
                25,
                11,
                25,
                math.max(35, MediaQuery.viewPaddingOf(context).bottom + 1),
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
                  const SizedBox(height: 16),
                  _header(),
                  if (_service) ...[
                    const SizedBox(height: 12),
                    Text(
                      '${widget.controller!.detail.name} · 기간을 설정해 주세요',
                      style: _style(12),
                    ),
                    if (widget.controller!.busy)
                      const LinearProgressIndicator(),
                    if (widget.controller!.phase ==
                        AnimalCoolingPhase.uncertain) ...[
                      Text(
                        '반영 여부를 확인하지 못했습니다. 자동으로 다시 저장하지 않습니다.',
                        key: const ValueKey('cooling_uncertain'),
                        style: _style(12),
                      ),
                      TextButton(
                        key: const ValueKey('cooling_recheck'),
                        onPressed: widget.controller!.recheck,
                        child: const Text('서버 설정 다시 확인'),
                      ),
                    ],
                    if (widget.controller!.phase ==
                        AnimalCoolingPhase.reviewed) ...[
                      Text(
                        '조회된 기간: ${widget.controller!.detail.cooling?.startDate ?? '꺼짐'} – ${widget.controller!.detail.cooling?.endDate ?? '종료일 미지정'}',
                        style: _style(12),
                      ),
                      TextButton(
                        key: const ValueKey('cooling_accept'),
                        onPressed: widget.controller!.acceptChecked,
                        child: const Text('조회한 설정 확인 후 다시 선택'),
                      ),
                    ],
                    if (widget.controller!.phase ==
                            AnimalCoolingPhase.forbidden ||
                        widget.controller!.phase ==
                            AnimalCoolingPhase.notFound ||
                        widget.controller!.phase == AnimalCoolingPhase.invalid)
                      Text('개체 접근 권한과 선택한 기간을 확인해 주세요.', style: _style(12)),
                  ],
                  const SizedBox(height: 16),
                  LayoutBuilder(
                    builder: (context, box) {
                      final fields = [_date(true), _date(false)];
                      return box.maxWidth < 310 ||
                              MediaQuery.textScalerOf(context).scale(11) > 14
                          ? Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                fields[0],
                                const SizedBox(height: 12),
                                fields[1],
                              ],
                            )
                          : Row(
                              children: [
                                Expanded(child: fields[0]),
                                const SizedBox(width: 8),
                                Expanded(child: fields[1]),
                              ],
                            );
                    },
                  ),
                  const SizedBox(height: 20),
                  if (_service)
                    TextButton(
                      key: const ValueKey('cooling_no_end'),
                      onPressed: _canEdit && _selectedEnabled
                          ? () => widget.controller!.setDate(
                              start: false,
                              value: null,
                            )
                          : null,
                      child: const Text('종료일 미지정'),
                    ),
                  _glass(
                    Row(
                      children: [
                        const SizedBox(width: 16.8, height: 25.2),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              DecoratedBox(
                                decoration: BoxDecoration(
                                  color: const Color(0xFFF3EFE6),
                                  borderRadius: BorderRadius.circular(999),
                                ),
                                child: Padding(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 8,
                                    vertical: 3,
                                  ),
                                  child: Text(
                                    _service
                                        ? '기간 설정 · 실제 돌봄 상태는 서버 조회 기준'
                                        : _enabled
                                        ? '휴면 중 · Zzz'
                                        : '일반 상태 · 예시',
                                    style: _style(11, const Color(0xFF6B675E)),
                                  ),
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                '캐릭터는 은신처에서 잠들고, 종료일에 깨어나요',
                                style: _style(11, const Color(0xFF6B675E)),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    soft: true,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 17,
                      vertical: 15,
                    ),
                  ),
                  const SizedBox(height: 20),
                  Text(
                    '중간에 끄면 바로 일반 상태로 돌아가요',
                    style: _style(11, const Color(0xFF736E65)),
                  ),
                  const SizedBox(height: 20),
                  AppButton(
                    key: const ValueKey('save'),
                    label: _service ? '쿨링 설정 저장' : '쿨링 시작',
                    minHeight: 48,
                    textStyle: _style(14, Colors.white),
                    backgroundColor: const Color(0xFF2F6B57),
                    onPressed: _service && !widget.controller!.canSave
                        ? null
                        : _save,
                  ),
                ],
              ),
            ),
          ),
        ),
      );
    },
  );

  Future<void> _pick(bool start) async {
    if (_picking || !_canEdit || (_service && !_selectedEnabled)) return;
    _picking = true;
    try {
      final date = await showDatePicker(
        context: context,
        initialDate: _selectedDate(start) ?? DateTime.now(),
        firstDate: DateTime(1900),
        lastDate: DateTime(2100, 12, 31),
      );
      if (date != null && mounted) {
        if (_service) {
          widget.controller!.setDate(
            start: start,
            value:
                '${date.year.toString().padLeft(4, '0')}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}',
          );
          return;
        }
        setState(() {
          if (start) {
            _start = date;
          } else {
            _end = date;
          }
        });
      }
    } finally {
      _picking = false;
    }
  }

  Widget _date(bool start) {
    final date = _selectedDate(start);
    final label = start ? '시작일' : '종료일';
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(label, style: _style(11, const Color(0xFF6B675E))),
        const SizedBox(height: 6),
        Semantics(
          button: true,
          label:
              '$label ${date == null ? '미지정' : '${date.month}월 ${date.day}일'}${_service ? '' : ', 디자인 예시'}',
          excludeSemantics: true,
          onTap: () => _pick(start),
          child: InkWell(
            key: ValueKey(start ? 'start' : 'end'),
            onTap: () => _pick(start),
            borderRadius: BorderRadius.circular(12),
            child: _glass(
              Row(
                children: [
                  Expanded(
                    child: Text(
                      date == null ? '날짜 선택' : '${date.month}월 ${date.day}일',
                      style: _style(13),
                    ),
                  ),
                  const SizedBox(width: 8),
                  SvgPicture.asset(
                    'assets/icons/cooling_mode_calendar.svg',
                    width: 14,
                    height: 14,
                    excludeFromSemantics: true,
                  ),
                ],
              ),
              radius: 12,
              padding: const EdgeInsets.symmetric(horizontal: 17, vertical: 15),
            ),
          ),
        ),
      ],
    );
  }
}
