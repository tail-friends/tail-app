import '../../../core/debug_preview/ui_preview_navigation.dart';
import 'dart:math' as math;
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_svg/flutter_svg.dart';
import '../../../core/design_system/design_system.dart';
import '../../../core/design_system/widgets/app_glass_surface.dart';
import '../../auth/presentation/login_screen.dart';

const petDetailEmptyScreenPreviewNotice =
    '이 화면은 Figma 디자인 미리보기입니다. 개체 정보와 사육장 테마는 예시이며 실제 개체 데이터나 기록 조회·저장을 실행하지 않습니다. 기록 없음 상태만 표시합니다.';
final _openNavigators = Expando<bool>();
Future<void> showPetDetailEmptyScreenPreview(BuildContext context) async {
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
        content: const Text(petDetailEmptyScreenPreviewNotice),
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
      builder: (_) => const PetDetailEmptyScreen.preview(),
    );
    await nav.push(route);
    await route.completed;
  } finally {
    _openNavigators[nav] = false;
  }
}

class PetDetailEmptyScreen extends StatefulWidget {
  const PetDetailEmptyScreen.preview({super.key})
    : recordForm = null,
      chart = null,
      recent = null,
      backgroundAsset = null,
      subtitle = null,
      photoAsset = null,
      feedAsset = null;

  /// Debug-only static record design; existing empty state remains the default.
  const PetDetailEmptyScreen.recordDesignPreview({
    required this.recordForm,
    required this.chart,
    required this.recent,
    this.backgroundAsset,
    this.subtitle,
    this.photoAsset,
    this.feedAsset,
    super.key,
  });
  final Widget? recordForm;
  final Widget? chart;
  final Widget? recent;
  final String? backgroundAsset;
  final String? subtitle;
  final String? photoAsset;
  final String? feedAsset;
  @override
  State<PetDetailEmptyScreen> createState() => _PreviewState();
}

class _PreviewState extends State<PetDetailEmptyScreen> {
  final _messenger = GlobalKey<ScaffoldMessengerState>();
  bool _leaving = false;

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
  Widget _pill(
    String label,
    VoidCallback action, {
    bool selected = false,
    Key? key,
  }) => Semantics(
    button: true,
    selected: selected,
    label: label,
    onTap: action,
    excludeSemantics: true,
    child: Material(
      color: Colors.transparent,
      child: InkWell(
        key: key,
        onTap: action,
        borderRadius: BorderRadius.circular(999),
        child: ConstrainedBox(
          constraints: const BoxConstraints(minWidth: 44, minHeight: 44),
          child: Align(
            alignment: Alignment.center,
            widthFactor: 1,
            heightFactor: 1,
            child: AppGlassSurface(
              borderRadius: BorderRadius.circular(999),
              gradient: selected
                  ? const LinearGradient(colors: [Colors.white, Colors.white])
                  : AppColors.glassStrongGradient,
              borderColor: selected ? const Color(0xE6E6E1D6) : Colors.white,
              boxShadow: selected
                  ? const [
                      BoxShadow(
                        color: Color(0x193D2E1F),
                        offset: Offset(0, 2),
                        blurRadius: 8,
                      ),
                    ]
                  : const [],
              padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 8),
              child: Text(
                label,
                style: _text(
                  12,
                  selected ? const Color(0xFF2B2A26) : const Color(0xFF6B675E),
                ),
              ),
            ),
          ),
        ),
      ),
    ),
  );
  Widget _header() => Row(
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
                  child: Center(child: _icon('back', 16)),
                ),
                radius: 999,
              ),
            ),
          ),
        ),
      ),
      const Spacer(),
      _pill(
        '수정',
        () => openUiPreviewOr(context, '05-1', () => _notice()),
        key: const ValueKey('edit'),
      ),
    ],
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
            body: SafeArea(
              child: SingleChildScrollView(
                key: const ValueKey('content_scroll'),
                child: Stack(
                  children: [
                    Positioned.fill(
                      child: Image.asset(
                        widget.backgroundAsset ??
                            (widget.recordForm == null
                                ? 'assets/images/pet_detail_empty_background.png'
                                : 'assets/images/pet_detail_refusal_background.png'),
                        fit: BoxFit.cover,
                        alignment: Alignment.topCenter,
                        excludeFromSemantics: true,
                      ),
                    ),
                    SafeArea(
                      top: false,
                      bottom: false,
                      child: Padding(
                        padding: EdgeInsets.fromLTRB(
                          24,
                          math.max(0, 54 - MediaQuery.paddingOf(context).top),
                          24,
                          31,
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            _hero(),
                            const SizedBox(height: 20),
                            Text(
                              '욱이',
                              style: _text(
                                24,
                              ).copyWith(height: 32 / 24, letterSpacing: -0.6),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              widget.subtitle ??
                                  (widget.recordForm == null
                                      ? '레오파드 게코 · 탠저린 · 수컷 · 생후 1년 7개월'
                                      : '레오파드 게코 · 탠저린 · 수컷 · 생후 2년 3개월'),
                              style: _text(11, const Color(0xFF6B675E)),
                            ),
                            const SizedBox(height: 20),
                            _glass(
                              LayoutBuilder(
                                builder: (context, box) {
                                  final items = [
                                    for (final label in [
                                      '다음 급여',
                                      '마지막 탈피',
                                      '체중',
                                    ])
                                      Padding(
                                        padding: const EdgeInsets.all(14),
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              label,
                                              style: _text(
                                                11,
                                                const Color(0xFF6B675E),
                                              ).copyWith(height: 1.4),
                                            ),
                                            const SizedBox(height: 4),
                                            Text(
                                              widget.recordForm == null
                                                  ? '기록 없음'
                                                  : {
                                                      '다음 급여': '오늘',
                                                      '마지막 탈피': '12일 전',
                                                      '체중': '53.4g',
                                                    }[label]!,
                                              style: _text(
                                                16,
                                              ).copyWith(height: 1.3),
                                            ),
                                            if (widget.recordForm != null) ...[
                                              const SizedBox(height: 4),
                                              Text(
                                                {
                                                  '다음 급여': '4일 주기',
                                                  '마지막 탈피': '평균 21일',
                                                  '체중': '+1.4g',
                                                }[label]!,
                                                style: _text(
                                                  11,
                                                  const Color(0xFF6B675E),
                                                ),
                                              ),
                                            ],
                                          ],
                                        ),
                                      ),
                                  ];
                                  return box.maxWidth < 285 ||
                                          MediaQuery.textScalerOf(
                                                context,
                                              ).scale(11) >
                                              14
                                      ? Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.stretch,
                                          children: items,
                                        )
                                      : Row(
                                          children: [
                                            for (final item in items)
                                              Expanded(child: item),
                                          ],
                                        );
                                },
                              ),
                              padding: const EdgeInsets.all(7),
                            ),
                            const SizedBox(height: 20),
                            _glass(
                              LayoutBuilder(
                                builder: (context, box) {
                                  final children = [
                                    for (var i = 0; i < 5; i++) _record(i),
                                  ];
                                  return MediaQuery.textScalerOf(
                                            context,
                                          ).scale(12) >
                                          18
                                      ? Wrap(
                                          spacing: 4,
                                          runSpacing: 4,
                                          children: [
                                            for (final child in children)
                                              SizedBox(
                                                width: (box.maxWidth - 8) / 3,
                                                child: child,
                                              ),
                                          ],
                                        )
                                      : Row(
                                          children: [
                                            for (final child in children)
                                              Expanded(child: child),
                                          ],
                                        );
                                },
                              ),
                              padding: const EdgeInsets.all(7),
                            ),
                            const SizedBox(height: 20),
                            if (widget.recordForm != null) ...[
                              widget.recordForm!,
                              const SizedBox(height: 20),
                            ],
                            if (widget.chart != null)
                              widget.chart!
                            else
                              _glass(
                                Column(
                                  crossAxisAlignment:
                                      CrossAxisAlignment.stretch,
                                  children: [
                                    Text('체중 변화', style: _text(13)),
                                    const SizedBox(height: 10),
                                    Padding(
                                      padding: const EdgeInsets.symmetric(
                                        vertical: 26,
                                      ),
                                      child: Text(
                                        '체중을 두 번 이상 기록하면 그래프가 그려져요',
                                        textAlign: TextAlign.center,
                                        style: _text(
                                          11,
                                          const Color(0xFF6B675E),
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                                padding: const EdgeInsets.all(19),
                              ),
                            const SizedBox(height: 20),
                            ConstrainedBox(
                              constraints: const BoxConstraints(minHeight: 44),
                              child: Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Expanded(
                                    child: Padding(
                                      padding: const EdgeInsets.only(top: 4),
                                      child: Text('최근 기록', style: _text(13)),
                                    ),
                                  ),
                                  Semantics(
                                    button: true,
                                    label: '전체 보기',
                                    onTap: () => openUiPreviewOr(
                                      context,
                                      '08',
                                      () => _notice(),
                                    ),
                                    excludeSemantics: true,
                                    child: GestureDetector(
                                      key: const ValueKey('all'),
                                      behavior: HitTestBehavior.opaque,
                                      onTap: () => openUiPreviewOr(
                                        context,
                                        '08',
                                        () => _notice(),
                                      ),
                                      child: ConstrainedBox(
                                        constraints: const BoxConstraints(
                                          minWidth: 44,
                                          minHeight: 44,
                                        ),
                                        child: Padding(
                                          padding: const EdgeInsets.only(
                                            top: 4,
                                          ),
                                          child: Text(
                                            '전체 보기',
                                            style: _text(
                                              14,
                                              const Color(0xFF6B675E),
                                            ),
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            if (widget.recent != null)
                              widget.recent!
                            else
                              _glass(
                                Padding(
                                  padding: const EdgeInsets.symmetric(
                                    vertical: 24,
                                  ),
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.stretch,
                                    children: [
                                      Text(
                                        '아직 기록이 없어요',
                                        textAlign: TextAlign.center,
                                        style: _text(16),
                                      ),
                                      const SizedBox(height: 4),
                                      Text(
                                        '위 버튼으로 첫 기록을 남겨 보세요',
                                        textAlign: TextAlign.center,
                                        style: _text(
                                          11,
                                          const Color(0xFF6B675E),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                padding: const EdgeInsets.fromLTRB(
                                  17,
                                  5,
                                  11,
                                  5,
                                ),
                              ),
                            const SizedBox(height: 20),
                            Padding(
                              padding: const EdgeInsets.only(top: 4),
                              child: Text('관리', style: _text(13)),
                            ),
                            const SizedBox(height: 20),
                            _glass(
                              Column(
                                children: [
                                  for (var i = 0; i < 4; i++) ...[
                                    if (i > 0)
                                      const Divider(
                                        height: 1,
                                        thickness: 1,
                                        color: Color(0xFFE6E1D6),
                                      ),
                                    _manage(i),
                                  ],
                                ],
                              ),
                              padding: const EdgeInsets.symmetric(
                                horizontal: 19,
                                vertical: 5,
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
        ),
      ),
    );
  }

  static const _records = [
    ('급여', 'feed'),
    ('탈피', 'shed'),
    ('체중', 'weight'),
    ('청소', 'drop'),
    ('환경', 'thermo_small'),
  ];
  static const _management = [
    ('성장 앨범', 'camera'),
    ('합사 보기', 'home'),
    ('번식 기록', 'egg'),
    ('쿨링(휴면) 모드', 'thermo'),
  ];
  static const _assets = {
    'thermo': 'assets/icons/pet_detail_empty_thermo.svg',
    'egg': 'assets/icons/notification_egg.svg',
    'home': 'assets/icons/profile_settings_home.svg',
    'camera': 'assets/icons/photo_add_camera.svg',
    'back': 'assets/icons/terms_chevron_left.svg',
    'photo': 'assets/icons/pet_detail_empty_photo.svg',
    'feed': 'assets/icons/pet_detail_empty_feed.svg',
    'shed': 'assets/icons/pet_detail_empty_shed.svg',
    'weight': 'assets/icons/pet_detail_empty_weight.svg',
    'drop': 'assets/icons/pet_detail_empty_drop.svg',
    'thermo_small': 'assets/icons/pet_detail_empty_thermo_small.svg',
    'chevron': 'assets/icons/home_metric_chevron_right.svg',
  };
  Widget _icon(String name, double size) => SvgPicture.asset(
    name == 'feed' && widget.feedAsset != null
        ? widget.feedAsset!
        : _assets[name]!,
    width: size,
    height: size,
    excludeFromSemantics: true,
  );
  Widget _record(int i) => Semantics(
    button: true,
    label:
        '${_records[i].$1} 기록${UiPreviewNavigationScope.maybeOf(context) == null ? ', 미연결' : ', 입력 미리보기 열기'}',
    onTap: () => openUiPreviewOr(
      context,
      const ['05-a', '04-1', '04-2', '05-e', '05-f'][i],
      () => _notice(),
    ),
    excludeSemantics: true,
    child: Material(
      color: Colors.transparent,
      child: InkWell(
        key: ValueKey('record_$i'),
        onTap: () => openUiPreviewOr(
          context,
          const ['05-a', '04-1', '04-2', '05-e', '05-f'][i],
          () => _notice(),
        ),
        borderRadius: BorderRadius.circular(12),
        child: ConstrainedBox(
          constraints: const BoxConstraints(minWidth: 44, minHeight: 44),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 9),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                _icon(_records[i].$2, 14),
                const SizedBox(height: 5),
                Text(_records[i].$1, style: _text(12)),
              ],
            ),
          ),
        ),
      ),
    ),
  );
  Widget _manage(int i) => Semantics(
    button: true,
    label:
        '${_management[i].$1}${UiPreviewNavigationScope.maybeOf(context) == null ? ', 준비 중' : ', 디자인 미리보기 열기'}',
    onTap: () => openUiPreviewOr(
      context,
      const ['13', '12-3', '16', '05-g'][i],
      () => _notice(),
    ),
    excludeSemantics: true,
    child: Material(
      color: Colors.transparent,
      child: InkWell(
        key: ValueKey('manage_$i'),
        onTap: () => openUiPreviewOr(
          context,
          const ['13', '12-3', '16', '05-g'][i],
          () => _notice(),
        ),
        borderRadius: BorderRadius.circular(12),
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 44),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            child: Row(
              children: [
                _icon(_management[i].$2, 18),
                const SizedBox(width: 10),
                Expanded(
                  child: LayoutBuilder(
                    builder: (context, box) {
                      final badge = DecoratedBox(
                        decoration: BoxDecoration(
                          color: const Color(0xFFF3EFE6),
                          borderRadius: BorderRadius.circular(999),
                        ),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 7,
                            vertical: 2,
                          ),
                          child: Text(
                            '준비 중',
                            style: _text(10, const Color(0xFF6B675E)),
                          ),
                        ),
                      );
                      return MediaQuery.textScalerOf(context).scale(13) > 17 ||
                              box.maxWidth < 170
                          ? Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(_management[i].$1, style: _text(13)),
                                const SizedBox(height: 4),
                                badge,
                              ],
                            )
                          : Row(
                              children: [
                                Expanded(
                                  child: Text(
                                    _management[i].$1,
                                    style: _text(13),
                                  ),
                                ),
                                const SizedBox(width: 4),
                                badge,
                              ],
                            );
                    },
                  ),
                ),
                const SizedBox(width: 8),
                _icon('chevron', 14),
              ],
            ),
          ),
        ),
      ),
    ),
  );
  Widget _hero() => SizedBox(
    key: const ValueKey('hero'),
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
              widget.photoAsset ?? _assets['photo']!,
              width: 28,
              height: 24,
              excludeFromSemantics: true,
            ),
          ),
          Positioned(left: 12, right: 12, top: 8, child: _header()),
          if (widget.recordForm != null)
            Positioned(
              right: 24,
              top: 73,
              child: _glass(
                Text('오늘 밥 먹는 날!', style: _text(12)),
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 6,
                ),
                radius: 999,
              ),
            ),
          Positioned(
            left: 12,
            bottom: 6,
            child: Opacity(
              opacity: 0.45,
              child: _pill(
                '사막 · 평소',
                () => openUiPreviewOr(context, '09-2', () => _notice()),
              ),
            ),
          ),
        ],
      ),
    ),
  );
}
