import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../../core/design_system/design_system.dart';
import '../../../core/design_system/widgets/app_glass_surface.dart';
import '../../auth/presentation/login_screen.dart';
import '../../pets/domain/animal_detail.dart';
import '../../pets/presentation/animal_home_controller.dart';
import '../../../core/network/app_api_scope.dart';
import '../../habitat/presentation/enclosure_list_screen.dart';

const terrariumThemePreviewNotice =
    '이 화면은 Figma 디자인 미리보기입니다. 사용 중인 테마는 예시이며 실제 사육장 설정이나 사진은 변경되지 않습니다.';
final _previewInProgress = Expando<bool>();

Future<void> showTerrariumThemePreview(BuildContext context) async {
  if (!kDebugMode || !context.mounted) return;
  final navigator = Navigator.of(context);
  if (_previewInProgress[navigator] == true) return;
  _previewInProgress[navigator] = true;
  try {
    final accepted = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('디자인 미리보기'),
        scrollable: true,
        content: const Text(terrariumThemePreviewNotice),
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
    await navigator.push<void>(
      MaterialPageRoute(builder: (_) => const TerrariumThemeScreen.preview()),
    );
  } finally {
    _previewInProgress[navigator] = false;
  }
}

/// A static design catalogue. "사용 중" is a Figma example, not user data.
class TerrariumThemeScreen extends StatefulWidget {
  const TerrariumThemeScreen.preview({super.key}) : controller = null;
  const TerrariumThemeScreen.service({required this.controller, super.key});
  final AnimalHomeController? controller;
  @override
  State<TerrariumThemeScreen> createState() => _TerrariumThemeScreenState();
}

class _TerrariumThemeScreenState extends State<TerrariumThemeScreen> {
  static const _names = ['사막', '열대우림', '바위 협곡', '물가', '달밤', '내 사육장 사진으로'];
  static const _ink = Color(0xFF2B2A26);
  static const _secondary = Color(0xFF6B675E);
  static const _tertiary = Color(0xFF736E65);
  final _messenger = GlobalKey<ScaffoldMessengerState>();
  bool _pickingPhoto = false;
  bool get _service => widget.controller != null;
  static const _homes = [
    AnimalHome.desert,
    AnimalHome.forest,
    AnimalHome.rock,
    AnimalHome.pond,
    AnimalHome.night,
  ];

  void _unavailable() {
    _messenger.currentState
      ?..removeCurrentSnackBar()
      ..showSnackBar(const SnackBar(content: Text('테마 변경 기능은 아직 연결되지 않았습니다.')));
  }

  void _back() {
    if (widget.controller?.busy == true) {
      _notice('요청 결과를 확인 중입니다. 잠시 기다려 주세요.');
      return;
    }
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

  void _notice(String message) => _messenger.currentState
    ?..removeCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(message)));

  Widget _servicePanel() {
    final c = widget.controller!;
    final message = switch (c.phase) {
      AnimalHomePhase.saving => '평소 사육장을 변경하는 중입니다.',
      AnimalHomePhase.invalid => '선택 값을 확인해 주세요. 기존 설정은 유지됩니다.',
      AnimalHomePhase.forbidden => '사육장을 변경할 권한이 없습니다.',
      AnimalHomePhase.notFound => '개체 또는 사육장이 없거나 접근할 수 없습니다.',
      AnimalHomePhase.uncertain => '반영 여부를 확인하지 못했습니다. 자동으로 다시 저장하지 않습니다.',
      AnimalHomePhase.checking => '서버 설정을 다시 확인하는 중입니다.',
      AnimalHomePhase.reviewed => '조회된 설정을 확인한 뒤 다시 선택할 수 있습니다.',
      AnimalHomePhase.unobservable =>
        '캐릭터 정보가 없어 현재 사육장을 조회할 수 없습니다. 서버 계약 확인이 필요합니다.',
      _ => '',
    };
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          '${c.detail.name} · 확인된 사육장: ${c.current?.label ?? '확인할 수 없음'}',
          key: const ValueKey('home_current'),
        ),
        if (message.isNotEmpty)
          Text(message, key: const ValueKey('home_status')),
        if (c.busy) const LinearProgressIndicator(),
        if (c.canRecheck)
          TextButton(
            key: const ValueKey('home_recheck'),
            onPressed: c.recheck,
            child: const Text('서버 설정 다시 확인'),
          ),
        if (c.phase == AnimalHomePhase.reviewed) ...[
          Text(
            '재조회한 설정: ${c.checked?.label ?? '미지정'}',
            key: const ValueKey('home_checked'),
          ),
          TextButton(
            key: const ValueKey('home_accept_checked'),
            onPressed: c.acceptChecked,
            child: const Text('조회한 설정을 확인하고 다시 선택'),
          ),
        ],
        const SizedBox(height: 16),
      ],
    );
  }

  VoidCallback? _action(int index) {
    final c = widget.controller;
    if (c == null) return _unavailable;
    if (!c.canEdit) return null;
    if (index == 5) {
      return _pickingPhoto ? null : _pickPhoto;
    }
    return () => c.choose(_homes[index]);
  }

  Future<void> _pickPhoto() async {
    final c = widget.controller;
    final catalog = AppApiScope.enclosuresOf(context);
    if (_pickingPhoto || c == null || !c.canEdit) return;
    if (catalog == null) {
      _notice('사육장 목록 의존성이 연결되지 않았습니다.');
      return;
    }
    final session = c.list.sessionIdentity;
    setState(() => _pickingPhoto = true);
    try {
      final value = await pickPhotoEnclosure(context);
      if (!mounted || !identical(session, c.list.sessionIdentity)) return;
      if (value != null) c.chooseEnclosure(value, catalog);
    } finally {
      if (mounted) setState(() => _pickingPhoto = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (!kDebugMode && !_service) return const LoginScreen();
    if (widget.controller?.phase == AnimalHomePhase.signedOut ||
        (_service && !widget.controller!.repository.canChangeHome)) {
      return Scaffold(
        body: SafeArea(
          child: Column(
            children: [
              TextButton(onPressed: _back, child: const Text('뒤로가기')),
              const Text('사육장 변경은 로그인 연결 후 사용할 수 있습니다.'),
            ],
          ),
        ),
      );
    }
    return PopScope(
      canPop: Navigator.of(context).canPop() && widget.controller?.busy != true,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _back();
      },
      child: AnnotatedRegion<SystemUiOverlayStyle>(
        value: const SystemUiOverlayStyle(
          statusBarColor: Colors.transparent,
          statusBarIconBrightness: Brightness.dark,
          statusBarBrightness: Brightness.light,
          systemNavigationBarColor: Colors.transparent,
          systemNavigationBarIconBrightness: Brightness.dark,
        ),
        child: ScaffoldMessenger(
          key: _messenger,
          child: Scaffold(
            key: const ValueKey('terrarium_theme_screen'),
            backgroundColor: const Color(0xFFFAF7F0),
            body: Stack(
              fit: StackFit.expand,
              children: [
                // Figma SVG bg 408:2346 has filters; the PNG matches this local asset.
                Image.asset(
                  'assets/images/account_withdrawal_background.png',
                  key: const ValueKey('terrarium_theme_background'),
                  fit: BoxFit.cover,
                  excludeFromSemantics: true,
                ),
                SafeArea(
                  child: Padding(
                    padding: EdgeInsets.fromLTRB(
                      24,
                      math.max(4, 58 - MediaQuery.paddingOf(context).top),
                      24,
                      0,
                    ),
                    child: Column(
                      children: [
                        ConstrainedBox(
                          key: const ValueKey('terrarium_theme_header'),
                          constraints: const BoxConstraints(minHeight: 44),
                          child: Row(
                            children: [
                              Semantics(
                                button: true,
                                label: '뒤로가기',
                                child: Material(
                                  color: Colors.transparent,
                                  child: InkWell(
                                    key: const ValueKey('terrarium_theme_back'),
                                    onTap: _back,
                                    borderRadius: BorderRadius.circular(999),
                                    child: SizedBox.square(
                                      dimension: 44,
                                      child: Align(
                                        alignment: Alignment.centerLeft,
                                        child: AppGlassSurface(
                                          borderRadius: BorderRadius.circular(
                                            999,
                                          ),
                                          child: SizedBox.square(
                                            dimension: 36,
                                            child: Center(
                                              child: SizedBox.square(
                                                dimension: 16,
                                                child: SvgPicture.asset(
                                                  'assets/icons/terms_chevron_left.svg',
                                                  excludeFromSemantics: true,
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
                              Expanded(
                                child: Semantics(
                                  header: true,
                                  child: Text(
                                    '사육장 테마',
                                    textAlign: TextAlign.center,
                                    style: AppTypography.titleMedium.copyWith(
                                      fontFamily: 'Jua',
                                      color: _ink,
                                    ),
                                  ),
                                ),
                              ),
                              const SizedBox(width: 44),
                            ],
                          ),
                        ),
                        const SizedBox(height: 20),
                        Expanded(
                          child: SingleChildScrollView(
                            key: const ValueKey('terrarium_theme_scroll'),
                            padding: const EdgeInsets.only(bottom: 24),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                Text(
                                  '개체 상세 맨 위 사육장 배경이 바뀌어요',
                                  style: AppTypography.captionRegular.copyWith(
                                    fontFamily: 'Jua',
                                    color: _tertiary,
                                  ),
                                ),
                                const SizedBox(height: 20),
                                if (_service) _servicePanel(),
                                LayoutBuilder(
                                  builder: (context, constraints) => Column(
                                    key: const ValueKey('terrarium_theme_grid'),
                                    crossAxisAlignment:
                                        CrossAxisAlignment.stretch,
                                    children: [
                                      for (var row = 0; row < 3; row++) ...[
                                        if (row > 0) const SizedBox(height: 10),
                                        Row(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            // Figma flex shares content widths, before padding/border.
                                            SizedBox(
                                              width: row == 0
                                                  ? (constraints.maxWidth -
                                                                10 -
                                                                48) /
                                                            2 +
                                                        22
                                                  : (constraints.maxWidth -
                                                            10) /
                                                        2,
                                              child: _card(row * 2),
                                            ),
                                            const SizedBox(width: 10),
                                            Expanded(child: _card(row * 2 + 1)),
                                          ],
                                        ),
                                      ],
                                    ],
                                  ),
                                ),
                                if (_service) ...[
                                  const SizedBox(height: 20),
                                  AppButton(
                                    key: const ValueKey('home_save'),
                                    label: '저장',
                                    backgroundColor: const Color(0xFF2F6B57),
                                    onPressed: widget.controller!.canSave
                                        ? widget.controller!.save
                                        : null,
                                  ),
                                ],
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

  Widget _card(int index) {
    final c = widget.controller;
    final selected = c == null
        ? index == 0
        : index < 5
        ? c.selected?.home == _homes[index]
        : c.selected?.enclosureId != null;
    final dimmed = c == null ? index == 1 || index == 5 : false;
    final status = c != null
        ? index == 5
              ? (c.selected?.enclosureId != null
                    ? '선택'
                    : c.current?.enclosureId != null
                    ? '사용 중'
                    : '선택하기')
              : c.current?.home == _homes[index]
              ? '사용 중'
              : selected
              ? '선택'
              : '선택하기'
        : selected
        ? '사용 중'
        : index == 5
        ? '확장'
        : '미리보기';
    final surface = AppGlassSurface(
      key: ValueKey('terrarium_theme_surface_$index'),
      borderRadius: BorderRadius.circular(22),
      gradient: selected
          ? const LinearGradient(colors: [Colors.white, Colors.white])
          : AppColors.glassSoftGradient,
      borderColor: selected ? const Color(0xE6E6E1D6) : Colors.white,
      padding: EdgeInsets.all(selected ? 11 : 13),
      boxShadow: selected
          ? const [
              BoxShadow(
                color: Color(0x0F3D2E1F),
                offset: Offset(0, 1),
                blurRadius: 2,
              ),
              BoxShadow(
                color: Color(0x1F3D2E1F),
                offset: Offset(0, 4),
                blurRadius: 14,
              ),
            ]
          : const [],
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: CustomPaint(
              foregroundPainter: index == 5 ? const _DashedOutline() : null,
              child: ColoredBox(
                key: ValueKey('terrarium_theme_placeholder_$index'),
                color: const Color(0xFFE4DDD3),
                child: SizedBox(
                  height: 96,
                  child: Stack(
                    children: [
                      Center(
                        child: SvgPicture.asset(
                          'assets/icons/terrarium_theme_placeholder.svg',
                          key: ValueKey('terrarium_theme_icon_$index'),
                          excludeFromSemantics: true,
                        ),
                      ),
                      if (selected)
                        const Positioned(
                          left: 55,
                          top: 21,
                          child: SizedBox(
                            key: ValueKey('terrarium_theme_character_slot'),
                            width: 36,
                            height: 54,
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: 8),
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            spacing: 4,
            runSpacing: 4,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Text(
                _names[index],
                style: AppTypography.bodyRegular.copyWith(
                  fontFamily: 'Jua',
                  color: selected ? _ink : _secondary,
                ),
              ),
              Text(
                status,
                style:
                    (selected
                            ? AppTypography.bodyRegular
                            : AppTypography.captionRegular)
                        .copyWith(
                          fontFamily: 'Jua',
                          color: selected ? _ink : _tertiary,
                        ),
              ),
            ],
          ),
        ],
      ),
    );
    return Semantics(
      key: ValueKey('terrarium_theme_card_$index'),
      button: true,
      enabled: _action(index) != null,
      selected: selected,
      label:
          '${_names[index]}, $status${selected && !_service ? ', 디자인 예시' : ''}',
      onTap: _action(index),
      excludeSemantics: true,
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(22),
        child: InkWell(
          key: ValueKey('terrarium_theme_tap_$index'),
          onTap: _action(index),
          excludeFromSemantics: true,
          borderRadius: BorderRadius.circular(22),
          child: Opacity(
            key: ValueKey('terrarium_theme_opacity_$index'),
            opacity: dimmed ? .45 : 1,
            child: surface,
          ),
        ),
      ),
    );
  }
}

/// The photo extension's CSS dashed border, not a replacement for its SVG icon.
class _DashedOutline extends CustomPainter {
  const _DashedOutline();
  @override
  void paint(Canvas canvas, Size size) {
    final path = Path()
      ..addRRect(
        RRect.fromRectAndRadius(
          (Offset.zero & size).deflate(.5),
          const Radius.circular(11.5),
        ),
      );
    final paint = Paint()
      ..color = const Color(0xFFD3CCBE)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1;
    for (final metric in path.computeMetrics()) {
      for (double offset = 0; offset < metric.length; offset += 6) {
        canvas.drawPath(
          metric.extractPath(offset, math.min(offset + 3, metric.length)),
          paint,
        );
      }
    }
  }

  @override
  bool shouldRepaint(covariant _DashedOutline oldDelegate) => false;
}
