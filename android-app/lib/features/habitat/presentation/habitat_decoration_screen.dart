import '../../../core/debug_preview/ui_preview_navigation.dart';
import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../../core/design_system/design_system.dart';
import '../../../core/design_system/widgets/app_glass_surface.dart';
import '../../auth/presentation/login_screen.dart';

const habitatDecorationPreviewNotice =
    '이 화면은 Figma 디자인 미리보기입니다. 포인트, 보유 아이템, 장식 수와 평소 사육장은 예시입니다. 실제 구매·포인트 적립이나 차감·배치·테마 변경·저장은 실행되지 않습니다. 캐릭터 영역은 원본처럼 비워 둡니다.';
const habitatDecorationUnavailableNotice = '사육장 꾸미기 기능은 아직 연결되지 않았습니다.';
final _previewNavigators = Expando<bool>();

Future<void> showHabitatDecorationPreview(BuildContext context) async {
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
        content: const Text(habitatDecorationPreviewNotice),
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
      builder: (_) => const HabitatDecorationScreen.preview(),
    );
    await navigator.push(route);
    await route.completed;
  } finally {
    _previewNavigators[navigator] = false;
  }
}

// These are static Figma display samples, not inventory, prices or reward rules.
const _themes = ['사막 · 평소', '열대우림', '바위 협곡', '달밤', '물가'];
const _categories = ['유목', '식물', '은신처', '배경'];
const _items = [
  (name: '모래 동굴', detail: '보유', asset: 'cave'),
  (name: '코르크 은신처', detail: '300P', asset: 'cork'),
  (name: '돌 은신처', detail: '450P', asset: 'stone'),
  (name: '반쪽 통나무', detail: '2,000P', asset: 'log'),
];

class HabitatDecorationScreen extends StatefulWidget {
  const HabitatDecorationScreen.preview({super.key});
  @override
  State<HabitatDecorationScreen> createState() => _DecorationState();
}

class _DecorationState extends State<HabitatDecorationScreen> {
  static const _ink = Color(0xFF2B2A26);
  static const _secondary = Color(0xFF6B675E);
  static const _muted = Color(0xFF736E65);
  static const _outline = Color(0xE6E6E1D6);
  static const _shadow = [
    BoxShadow(color: Color(0x0F3D2E1F), offset: Offset(0, 1), blurRadius: 2),
    BoxShadow(color: Color(0x1F3D2E1F), offset: Offset(0, 4), blurRadius: 14),
  ];
  final _messenger = GlobalKey<ScaffoldMessengerState>();
  bool _leaving = false;
  int _theme = 0, _category = 2;
  void _selectTheme(int i) {
    if (UiPreviewNavigationScope.maybeOf(context) == null) {
      _unavailable();
      return;
    }
    setState(() => _theme = i);
  }

  void _selectCategory(int i) {
    if (UiPreviewNavigationScope.maybeOf(context) == null) {
      _unavailable();
      return;
    }
    setState(() => _category = i);
  }

  void _selectItem(int i) {
    openUiPreviewOr(context, "12-4", _unavailable);
  }

  TextStyle _style(double size, double height, [Color color = _ink]) =>
      AppTypography.bodyRegular.copyWith(
        fontFamily: 'Jua',
        fontSize: size,
        height: height / size,
        letterSpacing: size == 16 ? -0.3 : (size == 14 ? -0.2 : 0),
        color: color,
      );

  void _unavailable() {
    _messenger.currentState
      ?..removeCurrentSnackBar()
      ..showSnackBar(
        const SnackBar(
          behavior: SnackBarBehavior.floating,
          content: Text(habitatDecorationUnavailableNotice),
        ),
      );
  }

  void _back() {
    if (_leaving) return;
    _leaving = true;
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
                // Exact hash match to the isolated Figma bg 408:2386 render.
                Image.asset(
                  'assets/images/health_photo_result_background.png',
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
                            key: const ValueKey('decor_scroll'),
                            padding: const EdgeInsets.only(bottom: 6),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                _habitat(),
                                const SizedBox(height: 18),
                                _themeChips(),
                                const SizedBox(height: 6),
                                _categoryTabs(),
                                const SizedBox(height: 16),
                                _catalogue(),
                                const SizedBox(height: 18),
                                Text(
                                  '포인트가 모자라면 구매할 수 없어요 · 같은 날 같은 기록은 1번만 적립',
                                  key: const ValueKey('decor_reward_example'),
                                  style: _style(11, 14, _muted),
                                ),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(height: 6),
                        AppButton(
                          key: const ValueKey('decor_apply'),
                          label: '평소 사육장으로 정하기',
                          onPressed: _unavailable,
                          backgroundColor: const Color(0xFF2F6B57),
                          textStyle: _style(14, 20, Colors.white),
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

  Widget _header() => ConstrainedBox(
    key: const ValueKey('decor_header'),
    constraints: const BoxConstraints(minHeight: 44),
    child: Row(
      children: [
        Semantics(
          button: true,
          label: '뒤로가기',
          excludeSemantics: true,
          onTap: _back,
          child: Material(
            color: Colors.transparent,
            child: InkWell(
              key: const ValueKey('decor_back'),
              onTap: _back,
              borderRadius: BorderRadius.circular(999),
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
        ),
        Expanded(
          child: Semantics(
            header: true,
            child: Text(
              '사육장 꾸미기',
              textAlign: TextAlign.center,
              style: _style(14, 20),
            ),
          ),
        ),
        const SizedBox(width: 44),
      ],
    ),
  );

  Widget _asset(String name, double width, double height, {String? slot}) =>
      SvgPicture.asset(
        'assets/images/habitat_decoration_$name.svg',
        key: ValueKey('decor_asset_${slot ?? name}'),
        width: width,
        height: height,
        excludeFromSemantics: true,
      );

  Widget _habitat() => Semantics(
    container: true,
    explicitChildNodes: true,
    label: 'Figma 예시 사육장. 캐릭터 영역은 비어 있습니다.',
    child: AspectRatio(
      key: const ValueKey('decor_habitat'),
      aspectRatio: 342 / 230,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: const Color(0xFFE4DDD3),
          borderRadius: BorderRadius.circular(24),
          border: Border.all(color: const Color(0xE6FFFFFF)),
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(24),
          child: Stack(
            children: [
              Positioned.fill(
                child: FittedBox(
                  child: SizedBox(
                    width: 342,
                    height: 230,
                    child: Stack(
                      children: [
                        Positioned(
                          left: 157,
                          top: 103,
                          child: _asset('photo', 28, 24),
                        ),
                        Positioned(
                          left: 230,
                          top: 168,
                          child: _asset('rock', 70, 34),
                        ),
                        Positioned(
                          left: 34,
                          top: 140,
                          child: _asset('plant', 40, 60),
                        ),
                        Positioned(
                          left: 120,
                          top: 176,
                          child: DecoratedBox(
                            decoration: BoxDecoration(
                              border: Border.all(color: _outline),
                              boxShadow: const [
                                BoxShadow(
                                  color: Color(0x0F3D2E1F),
                                  offset: Offset(0, 1),
                                  blurRadius: 1,
                                ),
                                BoxShadow(
                                  color: Color(0x1A3D2E1F),
                                  offset: Offset(0, 2),
                                  blurRadius: 4,
                                ),
                              ],
                            ),
                            child: _asset('cave', 80, 44, slot: 'placed_cave'),
                          ),
                        ),
                        Positioned(
                          left: 115,
                          top: 170,
                          child: CustomPaint(
                            key: const ValueKey('decor_selection'),
                            size: const Size(90, 54),
                            painter: _SelectionBorder(),
                          ),
                        ),
                        const Positioned(
                          left: 172,
                          top: 89,
                          child: SizedBox(
                            key: ValueKey('decor_empty_character'),
                            width: 58.177,
                            height: 64.765,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              Positioned(
                left: 14,
                right: 10,
                top: 14,
                child: Wrap(
                  alignment: WrapAlignment.spaceBetween,
                  spacing: 8,
                  runSpacing: 4,
                  children: [
                    _badge('1,240P', 13, 19),
                    _badge('장식 3/20', 11, 14),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    ),
  );

  Widget _badge(String text, double size, double lineHeight) => AppGlassSurface(
    borderRadius: BorderRadius.circular(999),
    padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 6),
    child: Text(text, style: _style(size, lineHeight)),
  );

  Widget _themeChips() {
    final factor = MediaQuery.textScalerOf(context).scale(12) / 12;
    const widths = [77.0, 69.0, 73.0, 50.0, 50.0];
    final visualHeight = 16 * factor + 16;
    return SizedBox(
      height: math.max(44, visualHeight),
      child: SingleChildScrollView(
        key: const ValueKey('decor_themes'),
        scrollDirection: Axis.horizontal,
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            for (var i = 0; i < _themes.length; i++) ...[
              if (i > 0) const SizedBox(width: 8),
              Semantics(
                button: true,
                selected: i == _theme,
                label: '${_themes[i]}, 디자인 예시',
                excludeSemantics: true,
                onTap: () => _selectTheme(i),
                child: Material(
                  color: Colors.transparent,
                  child: InkWell(
                    key: ValueKey('decor_theme_$i'),
                    onTap: () => _selectTheme(i),
                    borderRadius: BorderRadius.circular(999),
                    child: SizedBox(
                      width:
                          widths[i] +
                          (factor - 1) * (widths[i] - (i == _theme ? 26 : 30)),
                      height: math.max(44, visualHeight),
                      child: Align(
                        alignment: Alignment.topCenter,
                        child: AppGlassSurface(
                          borderRadius: BorderRadius.circular(999),
                          gradient: i == _theme
                              ? const LinearGradient(
                                  colors: [Colors.white, Colors.white],
                                )
                              : AppColors.glassStrongGradient,
                          borderColor: i == _theme ? _outline : Colors.white,
                          boxShadow: i == _theme ? _shadow : const [],
                          child: SizedBox(
                            height: visualHeight,
                            child: Center(
                              child: Text(
                                _themes[i],
                                style: _style(
                                  12,
                                  16,
                                  i == _theme ? _ink : _secondary,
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
          ],
        ),
      ),
    );
  }

  Widget _categoryTabs() => AppGlassSurface(
    key: const ValueKey('decor_categories'),
    borderRadius: BorderRadius.circular(999),
    gradient: AppColors.glassSoftGradient,
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (var i = 0; i < _categories.length; i++)
          Expanded(
            child: Semantics(
              button: true,
              selected: i == _category,
              label: '${_categories[i]}, 디자인 예시',
              excludeSemantics: true,
              onTap: () => _selectCategory(i),
              child: Material(
                color: Colors.transparent,
                child: InkWell(
                  key: ValueKey('decor_category_$i'),
                  onTap: () => _selectCategory(i),
                  borderRadius: BorderRadius.circular(999),
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(minHeight: 44),
                    child: Padding(
                      padding: const EdgeInsets.all(4),
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          color: i == _category
                              ? Colors.white
                              : Colors.transparent,
                          borderRadius: BorderRadius.circular(999),
                          border: i == _category
                              ? Border.all(color: _outline)
                              : null,
                          boxShadow: i == _category ? _shadow : const [],
                        ),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 2,
                            vertical: 9,
                          ),
                          child: Text(
                            _categories[i],
                            textAlign: TextAlign.center,
                            style: _style(
                              12,
                              16,
                              i == _category ? _ink : _muted,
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
  );

  Widget _catalogue() => _category != 2
      ? Padding(
          padding: const EdgeInsets.all(20),
          child: Text('이 카테고리의 아이템 미리보기는 준비 중입니다.', style: _style(12, 17)),
        )
      : Column(
          key: const ValueKey('decor_items'),
          children: [
            for (var row = 0; row < 2; row++) ...[
              if (row > 0) const SizedBox(height: 8),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  for (var col = 0; col < 2; col++) ...[
                    if (col > 0) const SizedBox(width: 8),
                    Expanded(child: _item(row * 2 + col)),
                  ],
                ],
              ),
            ],
          ],
        );

  Widget _item(int i) {
    final item = _items[i];
    return Semantics(
      button: true,
      selected: i == 0,
      label: '${item.name}, ${item.detail}, 디자인 예시, 구매 미연결',
      excludeSemantics: true,
      onTap: () => _selectItem(i),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          key: ValueKey('decor_item_$i'),
          onTap: () => _selectItem(i),
          borderRadius: BorderRadius.circular(22),
          child: Opacity(
            opacity: i == 3 ? 0.55 : 1,
            child: AppGlassSurface(
              borderRadius: BorderRadius.circular(22),
              gradient: i == 0
                  ? const LinearGradient(colors: [Colors.white, Colors.white])
                  : AppColors.glassSoftGradient,
              borderColor: i == 0 ? _outline : Colors.white,
              boxShadow: i == 0 ? _shadow : const [],
              padding: EdgeInsets.symmetric(
                horizontal: 6,
                vertical: i == 0 ? 11 : 13,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  _asset(item.asset, 80, 44),
                  const SizedBox(height: 6),
                  Text(
                    item.name,
                    textAlign: TextAlign.center,
                    style: _style(16, 22),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    item.detail,
                    textAlign: TextAlign.center,
                    style: _style(11, 14, i == 3 ? _muted : _secondary),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// The selection outline is a layout decoration; illustrations remain original SVGs.
class _SelectionBorder extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final path = Path()
      ..addRRect(
        RRect.fromRectAndRadius(Offset.zero & size, const Radius.circular(10)),
      );
    final paint = Paint()
      ..color = const Color(0xFF2B2A26)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1;
    for (final metric in path.computeMetrics()) {
      for (double start = 0; start < metric.length; start += 6) {
        canvas.drawPath(
          metric.extractPath(start, math.min(start + 3, metric.length)),
          paint,
        );
      }
    }
  }

  @override
  bool shouldRepaint(_SelectionBorder oldDelegate) => false;
}
