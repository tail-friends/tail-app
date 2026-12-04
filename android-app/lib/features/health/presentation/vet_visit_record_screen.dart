import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../../core/design_system/design_system.dart';
import '../../../core/design_system/widgets/app_glass_surface.dart';
import '../../auth/presentation/login_screen.dart';

const vetVisitPreviewNotice =
    '이 화면은 Figma 디자인 미리보기입니다. 표시된 병원, 진료, 진단, 처방 및 방문 일정은 예시이며 실제 기록 조회·저장·알림은 실행되지 않습니다. 투약 일정도 디자인 예시이며 실제 복용 지침이 아닙니다.';
const vetVisitSaveNotice = '디자인 미리보기입니다. 실제 진료 기록이나 투약 일정은 저장되지 않습니다.';
final _previewNavigators = Expando<bool>();

Future<void> showVetVisitRecordPreview(BuildContext context) async {
  if (!kDebugMode || !context.mounted) return;
  final navigator = Navigator.of(context);
  if (_previewNavigators[navigator] == true) return;
  _previewNavigators[navigator] = true;
  try {
    final accepted = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('디자인 미리보기'),
        scrollable: true,
        content: const Text(vetVisitPreviewNotice),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('취소'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('미리보기 열기'),
          ),
        ],
      ),
    );
    if (accepted != true || !context.mounted || !navigator.mounted) return;
    final route = MaterialPageRoute<void>(
      builder: (_) => const VetVisitRecordScreen.preview(),
    );
    await navigator.push(route);
    await route.completed;
  } finally {
    _previewNavigators[navigator] = false;
  }
}

// UI fixtures only. These are not medical records, API fields or treatment advice.
const _fields = [
  (id: 'hospital', label: '병원명', value: '해든 특수동물병원'),
  (id: 'visit', label: '방문일', value: '2026.10.18'),
  (id: 'symptoms', label: '증상', value: '체중 감소, 활동량 저하'),
  (id: 'diagnosis', label: '진단', value: '경미한 장내 기생충'),
  (id: 'prescription', label: '처방', value: '구충제 5일분'),
  (id: 'next', label: '다음 방문일', value: '2026.11.01'),
];

class VetVisitRecordScreen extends StatefulWidget {
  const VetVisitRecordScreen.preview({super.key});
  @override
  State<VetVisitRecordScreen> createState() => _RecordState();
}

class _RecordState extends State<VetVisitRecordScreen> {
  static const _green = Color(0xFF2F6B57);
  static const _ink = Color(0xFF2B2A26);
  static const _secondary = Color(0xFF6B675E);
  static const _muted = Color(0xFF736E65);
  final _controllers = [
    for (final field in _fields) TextEditingController(text: field.value),
  ];
  final _fieldKeys = [for (final _ in _fields) GlobalKey()];
  final _messenger = GlobalKey<ScaffoldMessengerState>();
  final _errors = <int, String>{};
  bool _schedule = true;
  bool _leaving = false;

  TextStyle _style(double size, double height, [Color color = _ink]) =>
      AppTypography.bodyRegular.copyWith(
        fontFamily: 'Jua',
        fontSize: size,
        height: height / size,
        color: color,
        letterSpacing: size == 13 ? -0.1 : 0,
      );

  @override
  void dispose() {
    for (final controller in _controllers) {
      controller.dispose();
    }
    super.dispose();
  }

  String? _dateError(String value, {bool required = false}) {
    final text = value.trim();
    if (text.isEmpty) return required ? '방문일을 입력해 주세요.' : null;
    final match = RegExp(r'^(\d{4})\.(\d{2})\.(\d{2})$').firstMatch(text);
    if (match == null) return '날짜를 YYYY.MM.DD 형식으로 입력해 주세요.';
    final year = int.parse(match[1]!);
    final month = int.parse(match[2]!);
    final day = int.parse(match[3]!);
    final date = DateTime(year, month, day);
    if (year < 1 ||
        date.year != year ||
        date.month != month ||
        date.day != day) {
      return '존재하는 날짜를 입력해 주세요.';
    }
    return null;
  }

  void _save() {
    FocusScope.of(context).unfocus();
    final visitError = _dateError(_controllers[1].text, required: true);
    final nextError = _dateError(_controllers[5].text);
    setState(() {
      _errors.clear();
      if (visitError != null) _errors[1] = visitError;
      if (nextError != null) _errors[5] = nextError;
    });
    _messenger.currentState?.removeCurrentSnackBar();
    if (_errors.isNotEmpty) {
      final first = _errors.keys.first;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        final target = _fieldKeys[first].currentContext;
        if (target != null) {
          Scrollable.ensureVisible(
            target,
            alignment: 0.3,
            duration: const Duration(milliseconds: 200),
          );
        }
      });
      return;
    }
    _messenger.currentState?.showSnackBar(
      const SnackBar(
        behavior: SnackBarBehavior.floating,
        content: Text(vetVisitSaveNotice),
      ),
    );
  }

  void _back() {
    if (_leaving) return;
    _leaving = true;
    FocusScope.of(context).unfocus();
    _messenger.currentState?.removeCurrentSnackBar();
    final navigator = Navigator.of(context);
    if (navigator.canPop()) {
      navigator.pop();
    } else {
      navigator.pushReplacement<void, void>(
        MaterialPageRoute(builder: (_) => const LoginScreen()),
      );
    }
  }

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
                Positioned(
                  top: 0,
                  left: 0,
                  right: 0,
                  child: Image.asset(
                    'assets/images/character_ai_result_background.png',
                    fit: BoxFit.fitWidth,
                    excludeFromSemantics: true,
                  ),
                ),
                SafeArea(
                  child: Column(
                    children: [
                      Expanded(
                        child: SingleChildScrollView(
                          key: const ValueKey('vet_record_scroll'),
                          padding: EdgeInsets.fromLTRB(
                            24,
                            math.max(4, 58 - MediaQuery.paddingOf(context).top),
                            24,
                            18,
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              _header(),
                              for (var i = 0; i < 5; i++) ...[
                                const SizedBox(height: 18),
                                _field(i),
                              ],
                              const SizedBox(height: 18),
                              _scheduleCard(),
                              const SizedBox(height: 18),
                              _field(5),
                              const SizedBox(height: 18),
                              Text(
                                '다음 방문일 하루 전에 알려드려요',
                                style: _style(11, 14, _muted),
                              ),
                            ],
                          ),
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.fromLTRB(24, 0, 24, 13),
                        child: AppButton(
                          key: const ValueKey('vet_record_save'),
                          label: '저장',
                          onPressed: _save,
                          backgroundColor: _green,
                          foregroundColor: Colors.white,
                          textStyle: _style(
                            14,
                            20,
                          ).copyWith(letterSpacing: -0.2),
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
    );
  }

  Widget _header() => Row(
    key: const ValueKey('vet_record_header'),
    children: [
      Semantics(
        label: '뒤로가기',
        button: true,
        excludeSemantics: true,
        onTap: _back,
        child: GestureDetector(
          key: const ValueKey('vet_record_back'),
          behavior: HitTestBehavior.opaque,
          onTap: _back,
          child: SizedBox.square(
            dimension: 44,
            child: Align(
              alignment: Alignment.centerLeft,
              child: AppGlassSurface(
                borderRadius: BorderRadius.circular(999),
                child: SizedBox.square(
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
              ),
            ),
          ),
        ),
      ),
      Expanded(
        child: Semantics(
          header: true,
          child: Text(
            '진료 기록',
            textAlign: TextAlign.center,
            style: _style(14, 20).copyWith(letterSpacing: -0.2),
          ),
        ),
      ),
      const SizedBox(width: 44, height: 44),
    ],
  );

  Widget _field(int index) => AppTextField(
    key: _fieldKeys[index],
    label: _fields[index].label,
    controller: _controllers[index],
    isRequired: index == 1,
    errorText: _errors[index],
    labelSpacing: 6,
    minHeight: 49,
    labelStyle: index == 1
        ? _style(12, 16, _secondary)
        : _style(11, 14, _secondary),
    requiredStyle: _style(11, 14),
    textStyle: _style(13, 19),
    contentPadding: const EdgeInsets.symmetric(horizontal: 17, vertical: 15),
    keyboardType: index == 1 || index == 5
        ? TextInputType.datetime
        : TextInputType.text,
    textInputAction: index == 5 ? TextInputAction.done : TextInputAction.next,
    semanticHint: index == 1 || index == 5
        ? '디자인 예시 날짜. YYYY.MM.DD 형식'
        : '실제 진료 기록이 아닌 디자인 예시 입력',
    onChanged: (_) {
      if (_errors.containsKey(index)) setState(() => _errors.remove(index));
    },
  );

  Widget _scheduleCard() => AppGlassSurface(
    key: const ValueKey('vet_record_schedule_card'),
    borderRadius: BorderRadius.circular(22),
    gradient: AppColors.glassSoftGradient,
    padding: const EdgeInsets.symmetric(horizontal: 17, vertical: 9.5),
    child: Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('처방으로 투약 일정 만들기', style: _style(13, 19)),
              Text('매일 오후 8시 · 5일', style: _style(11, 14, _muted)),
            ],
          ),
        ),
        const SizedBox(width: 8),
        Semantics(
          label: '예시 투약 일정',
          toggled: _schedule,
          enabled: true,
          onTap: () => setState(() => _schedule = !_schedule),
          excludeSemantics: true,
          child: GestureDetector(
            key: const ValueKey('vet_record_schedule_switch'),
            behavior: HitTestBehavior.opaque,
            onTap: () => setState(() => _schedule = !_schedule),
            child: SizedBox.square(
              dimension: 44,
              child: Center(
                child: Image.asset(
                  _schedule
                      ? 'assets/images/batch_feeding_switch_on.png'
                      : 'assets/images/batch_feeding_switch_off.png',
                  width: 40,
                  height: 24,
                  excludeFromSemantics: true,
                ),
              ),
            ),
          ),
        ),
      ],
    ),
  );
}
