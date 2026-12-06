import 'dart:math' as math;
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_svg/flutter_svg.dart';
import '../../../core/design_system/design_system.dart';
import '../../../core/design_system/widgets/app_glass_surface.dart';
import '../../auth/presentation/login_screen.dart';

const environmentRecordScreenPreviewNotice =
    '이 화면은 Figma 디자인 미리보기입니다. 개체·날짜·온습도·적정 범위 배지·캐릭터 반응 문구는 정적인 시안 예시입니다. 수치를 편집해도 배지는 계산되지 않습니다. 실제 센서 조회·건강 판단·캐릭터 동작·알림·저장은 실행되지 않습니다.';
final _openNavigators = Expando<bool>();
Future<void> showEnvironmentRecordScreenPreview(BuildContext context) async {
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
        content: const Text(environmentRecordScreenPreviewNotice),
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
      builder: (_) => const EnvironmentRecordScreen.preview(),
    );
    await nav.push(route);
    await route.completed;
  } finally {
    _openNavigators[nav] = false;
  }
}

class EnvironmentRecordScreen extends StatefulWidget {
  const EnvironmentRecordScreen.preview({super.key});
  @override
  State<EnvironmentRecordScreen> createState() => _PreviewState();
}

final _sheetNavigators = Expando<bool>();
Future<void> showEnvironmentRecordScreenSheet(BuildContext context) async {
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

class _PreviewState extends State<EnvironmentRecordScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      if (!mounted || !kDebugMode) return;
      await showEnvironmentRecordScreenSheet(context);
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
            'assets/images/environment_record_background.png',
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
                                'assets/icons/environment_record_photo.svg',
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
  const _Sheet();
  @override
  State<_Sheet> createState() => _SheetState();
}

class _SheetState extends State<_Sheet> {
  bool _showingNotice = false;
  final _values = [
    TextEditingController(text: '31.5'),
    TextEditingController(text: '22.0'),
    TextEditingController(text: '38'),
  ];
  @override
  void dispose() {
    for (final c in _values) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _save() async {
    if (_showingNotice) return;
    _showingNotice = true;
    try {
      await showDialog<void>(
        context: context,
        builder: (c) => AlertDialog(
          scrollable: true,
          content: const Text('UI 미리보기입니다. 실제 기록은 저장되지 않았습니다.'),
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

  Widget _header() => SizedBox(
    height: MediaQuery.textScalerOf(context).scale(11) <= 14 ? 44 : null,
    child: Row(
      children: [
        Expanded(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('환경 기록', style: _style(16)),
              Text(
                '레오파드 게코 적정 범위 기준',
                style: _style(11, const Color(0xFF736E65)),
              ),
            ],
          ),
        ),
        Semantics(
          button: true,
          label: '닫기',
          excludeSemantics: true,
          onTap: () => Navigator.pop(context),
          child: GestureDetector(
            key: const ValueKey('close'),
            behavior: HitTestBehavior.opaque,
            onTap: () => Navigator.pop(context),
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
                ? math.min(384, math.max(0, box.maxHeight - keyboard))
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
                  const SizedBox(height: 16),
                  LayoutBuilder(
                    builder: (context, box) {
                      final cells = [for (var i = 0; i < 3; i++) _reading(i)];
                      return box.maxWidth < 310 ||
                              MediaQuery.textScalerOf(context).scale(11) > 14
                          ? Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                for (var i = 0; i < 3; i++) ...[
                                  if (i > 0) const SizedBox(height: 12),
                                  cells[i],
                                ],
                              ],
                            )
                          : Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                for (var i = 0; i < 3; i++) ...[
                                  if (i > 0) const SizedBox(width: 8),
                                  Expanded(child: cells[i]),
                                ],
                              ],
                            );
                    },
                  ),
                  const SizedBox(height: 20),
                  _glass(
                    Row(
                      children: [
                        const SizedBox(width: 14.4, height: 21.6),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Align(
                            alignment: Alignment.centerLeft,
                            child: ConstrainedBox(
                              constraints: const BoxConstraints(maxWidth: 270),
                              child: Text(
                                '쿨존이 낮아서 캐릭터가 웅크리고 있어요. 적당해지면 바스킹 바위로 올라가요.',
                                style: _style(13, const Color(0xFF6B675E)),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 17,
                      vertical: 15,
                    ),
                    soft: true,
                  ),
                  const SizedBox(height: 20),
                  AppButton(
                    key: const ValueKey('save'),
                    label: '저장',
                    minHeight: 48,
                    backgroundColor: const Color(0xFF2F6B57),
                    textStyle: _style(14, Colors.white),
                    onPressed: _save,
                  ),
                ],
              ),
            ),
          ),
        ),
      );
    },
  );

  Widget _reading(int i) {
    final warning = i == 1;
    final label = ['핫존', '쿨존', '습도'][i];
    final color = warning ? const Color(0xFF96570C) : const Color(0xFF2B2A26);
    final input = LayoutBuilder(
      builder: (context, box) {
        final scaler = MediaQuery.textScalerOf(context);
        final numberStyle = _style(28, color);
        final unitStyle = _style(12, const Color(0xFF736E65));
        final unit = i == 2 ? '%' : '°C';
        final numberSize = TextPainter(
          text: TextSpan(text: _values[i].text, style: numberStyle),
          textDirection: TextDirection.ltr,
          textScaler: scaler,
        )..layout();
        final unitSize = TextPainter(
          text: TextSpan(text: unit, style: unitStyle),
          textDirection: TextDirection.ltr,
          textScaler: scaler,
        )..layout();
        final width = math.min(
          math.max(44.0, numberSize.width),
          math.max(44.0, box.maxWidth - unitSize.width - 2),
        );
        numberSize.dispose();
        unitSize.dispose();
        return Row(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.baseline,
          textBaseline: TextBaseline.alphabetic,
          children: [
            SizedBox(
              width: width,
              child: Semantics(
                label: '디자인 예시 $label 입력',
                child: TextField(
                  key: ValueKey('value_$i'),
                  controller: _values[i],
                  onChanged: (_) => setState(() {}),
                  textAlign: TextAlign.center,
                  style: numberStyle,
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  inputFormatters: [
                    TextInputFormatter.withFunction(
                      (oldValue, newValue) =>
                          RegExp(r'^\d*(\.\d*)?$').hasMatch(newValue.text)
                          ? newValue
                          : oldValue,
                    ),
                  ],
                  decoration: const InputDecoration(
                    isDense: true,
                    border: InputBorder.none,
                    enabledBorder: InputBorder.none,
                    focusedBorder: InputBorder.none,
                    contentPadding: EdgeInsets.symmetric(vertical: 6),
                  ),
                ),
              ),
            ),
            const SizedBox(width: 2),
            Text(unit, style: unitStyle),
          ],
        );
      },
    );
    final panel = warning
        ? DecoratedBox(
            decoration: BoxDecoration(
              color: const Color(0xFFFBEBD3),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 6),
              child: input,
            ),
          )
        : _glass(
            input,
            radius: 12,
            padding: const EdgeInsets.symmetric(vertical: 9),
          );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(label, style: _style(11, const Color(0xFF6B675E))),
        const SizedBox(height: 6),
        panel,
        const SizedBox(height: 6),
        Semantics(
          label: '디자인 시안 고정 배지. 실제 환경 판단이 아닙니다.',
          child: Text(
            warning ? '적정 24–27°C' : '적정 범위 안',
            style: _style(
              11,
              warning ? const Color(0xFF96570C) : const Color(0xFF736E65),
            ),
          ),
        ),
      ],
    );
  }
}
