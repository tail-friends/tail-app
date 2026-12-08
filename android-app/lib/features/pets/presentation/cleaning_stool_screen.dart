import 'dart:math' as math;
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_svg/flutter_svg.dart';
import '../../../core/design_system/design_system.dart';
import '../../../core/design_system/widgets/app_glass_surface.dart';
import '../../auth/presentation/login_screen.dart';

const cleaningStoolScreenPreviewNotice =
    '이 화면은 Figma 디자인 미리보기입니다. 개체·날짜·기록·배변 경고 문구는 시안 예시이며 실제 개체 조회·기록 저장·건강 판단·경고 생성·알림은 실행되지 않습니다.';
final _openNavigators = Expando<bool>();
Future<void> showCleaningStoolScreenPreview(BuildContext context) async {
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
        content: const Text(cleaningStoolScreenPreviewNotice),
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
      builder: (_) => const CleaningStoolScreen.preview(),
    );
    await nav.push(route);
    await route.completed;
  } finally {
    _openNavigators[nav] = false;
  }
}

class CleaningStoolScreen extends StatefulWidget {
  const CleaningStoolScreen.preview({super.key});
  @override
  State<CleaningStoolScreen> createState() => _PreviewState();
}

final _sheetNavigators = Expando<bool>();
Future<void> showCleaningStoolScreenSheet(BuildContext context) async {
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

class _PreviewState extends State<CleaningStoolScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      if (!mounted || !kDebugMode) return;
      await showCleaningStoolScreenSheet(context);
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
            'assets/images/cleaning_stool_background.png',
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
                                'assets/icons/cleaning_stool_photo.svg',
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
  int _scope = 0, _stool = 0;
  final _memo = TextEditingController(text: '은신처 이끼 교체');
  @override
  void dispose() {
    _memo.dispose();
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
              Text('청소 · 배변', style: _style(16)),
              Text('욱이 · 10월 20일', style: _style(11, const Color(0xFF736E65))),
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
                ? math.min(478, math.max(0, box.maxHeight - keyboard))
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
                  Text('청소 범위', style: _style(11, const Color(0xFF6B675E))),
                  const SizedBox(height: 8),
                  _segments(
                    'scope',
                    const ['부분 · 배설물 치우기', '전체 · 바닥재 교체'],
                    _scope,
                    (v) => setState(() => _scope = v),
                  ),
                  const SizedBox(height: 18),
                  Text('배변 상태', style: _style(11, const Color(0xFF6B675E))),
                  const SizedBox(height: 8),
                  _segments(
                    'stool',
                    const ['정상', '묽음', '없음'],
                    _stool,
                    (v) => setState(() => _stool = v),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    '묽은 변이 2번 연속이면 건강 경고를 띄워요',
                    style: _style(11, const Color(0xFF736E65)),
                  ),
                  const SizedBox(height: 18),
                  AppTextField(
                    key: const ValueKey('memo'),
                    label: '메모',
                    controller: _memo,
                    maxLength: 200,
                    showCounter: true,
                    minHeight: 49,
                    labelSpacing: 6,
                    textStyle: _style(13),
                    labelStyle: _style(11, const Color(0xFF6B675E)),
                    counterStyle: _style(13, const Color(0xFF736E65)),
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 17,
                      vertical: 15,
                    ),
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

  Widget _segments(
    String id,
    List<String> options,
    int selected,
    ValueChanged<int> change,
  ) => _glass(
    IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (var i = 0; i < options.length; i++)
            Expanded(
              child: Semantics(
                button: true,
                selected: selected == i,
                label: options[i],
                excludeSemantics: true,
                onTap: () => change(i),
                child: InkWell(
                  key: ValueKey('${id}_$i'),
                  onTap: () => change(i),
                  borderRadius: BorderRadius.circular(999),
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(
                      minHeight: 44,
                      minWidth: 44,
                    ),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 4),
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          color: selected == i
                              ? Colors.white
                              : Colors.transparent,
                          borderRadius: BorderRadius.circular(999),
                          border: selected == i
                              ? Border.all(color: const Color(0xE6E6E1D6))
                              : null,
                          boxShadow: selected == i
                              ? const [
                                  BoxShadow(
                                    color: Color(0x193D2E1F),
                                    offset: Offset(0, 2),
                                    blurRadius: 8,
                                  ),
                                ]
                              : [],
                        ),
                        child: Center(
                          child: Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 6,
                              vertical: 8,
                            ),
                            child: Text(
                              options[i],
                              textAlign: TextAlign.center,
                              style: _style(
                                12,
                                selected == i
                                    ? const Color(0xFF2B2A26)
                                    : const Color(0xFF736E65),
                              ),
                            ),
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
    ),
    radius: 999,
    soft: true,
    padding: const EdgeInsets.symmetric(horizontal: 4),
  );
}
