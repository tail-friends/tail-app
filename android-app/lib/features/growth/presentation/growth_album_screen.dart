import 'dart:math' as math;
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_svg/flutter_svg.dart';
import '../../../core/design_system/design_system.dart';
import '../../../core/design_system/widgets/app_glass_surface.dart';
import '../../auth/presentation/login_screen.dart';

const growthAlbumScreenPreviewNotice =
    '이 화면은 Figma 디자인 미리보기입니다. 사진 자리·날짜·체중·성장 단계는 정적 예시이며 실제 사진이나 체중을 조회하지 않습니다. 단계 선택은 표시 상태만 바꾸고 사진 추가·그래프 연동·파일 저장은 실행하지 않습니다.';
final _openNavigators = Expando<bool>();
Future<void> showGrowthAlbumScreenPreview(BuildContext context) async {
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
        content: const Text(growthAlbumScreenPreviewNotice),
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
      builder: (_) => const GrowthAlbumScreen.preview(),
    );
    await nav.push(route);
    await route.completed;
  } finally {
    _openNavigators[nav] = false;
  }
}

class GrowthAlbumScreen extends StatefulWidget {
  const GrowthAlbumScreen.preview({super.key});
  @override
  State<GrowthAlbumScreen> createState() => _PreviewState();
}

class _PreviewState extends State<GrowthAlbumScreen> {
  final _messenger = GlobalKey<ScaffoldMessengerState>();
  bool _leaving = false;
  static const _phases = ['해칭', '준성체', '성체'];
  int _phase = 2;
  static const _entries = [
    ('2026.10.20', '53.4g', '성체'),
    ('2026.06.02', '46.0g', '준성체'),
    ('2025.01.15', '22.8g', '준성체'),
    ('2024.08.01', '4.1g', '해칭'),
  ];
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
  void _notice(String message) {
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
            alignment: Alignment.topCenter,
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
            child: Text('성장 앨범', textAlign: TextAlign.center, style: _text(14)),
          ),
        ),
        _pill(
          '사진 추가',
          () => _notice('사진 추가 기능은 아직 연결되지 않았습니다.'),
          key: const ValueKey('add_photo'),
        ),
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
                  'assets/images/character_ai_result_background.png',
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
                                Wrap(
                                  spacing: 8,
                                  runSpacing: 8,
                                  children: [
                                    for (var i = 0; i < 3; i++)
                                      _pill(
                                        _phases[i],
                                        () => setState(() => _phase = i),
                                        selected: _phase == i,
                                        key: ValueKey('phase_$i'),
                                      ),
                                  ],
                                ),
                                const SizedBox(height: 6),
                                for (var i = 0; i < 4; i++) ...[
                                  if (i > 0) const SizedBox(height: 18),
                                  _glass(
                                    LayoutBuilder(
                                      builder: (context, box) {
                                        final column =
                                            box.maxWidth < 250 &&
                                            MediaQuery.textScalerOf(
                                                  context,
                                                ).scale(13) >
                                                20;
                                        final thumb = Semantics(
                                          label: '디자인 예시 사진 자리. 캐릭터는 비어 있습니다.',
                                          child: SizedBox(
                                            key: ValueKey('thumb_$i'),
                                            width: 84,
                                            height: 84,
                                            child: DecoratedBox(
                                              decoration: BoxDecoration(
                                                borderRadius:
                                                    BorderRadius.circular(14),
                                                gradient: const LinearGradient(
                                                  begin: Alignment.topLeft,
                                                  end: Alignment.bottomRight,
                                                  stops: [0.25, 0.75],
                                                  colors: [
                                                    Color(0xFFF3E2C2),
                                                    Color(0xFFC2B29E),
                                                  ],
                                                ),
                                              ),
                                            ),
                                          ),
                                        );
                                        final details = Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              _entries[i].$1,
                                              style: _text(13),
                                            ),
                                            const SizedBox(height: 4),
                                            Text(
                                              _entries[i].$2,
                                              style: _text(13),
                                            ),
                                            const SizedBox(height: 4),
                                            DecoratedBox(
                                              decoration: BoxDecoration(
                                                color: const Color(0xFFF3EFE6),
                                                borderRadius:
                                                    BorderRadius.circular(999),
                                              ),
                                              child: Padding(
                                                padding:
                                                    const EdgeInsets.symmetric(
                                                      horizontal: 8,
                                                      vertical: 3,
                                                    ),
                                                child: Text(
                                                  _entries[i].$3,
                                                  style: _text(
                                                    11,
                                                    const Color(0xFF6B675E),
                                                  ),
                                                ),
                                              ),
                                            ),
                                          ],
                                        );
                                        return column
                                            ? Column(
                                                crossAxisAlignment:
                                                    CrossAxisAlignment.start,
                                                children: [
                                                  thumb,
                                                  const SizedBox(height: 14),
                                                  details,
                                                ],
                                              )
                                            : Row(
                                                children: [
                                                  thumb,
                                                  const SizedBox(width: 14),
                                                  Expanded(child: details),
                                                ],
                                              );
                                      },
                                    ),
                                    padding: const EdgeInsets.all(15),
                                  ),
                                ],
                                const SizedBox(height: 18),
                                Text(
                                  '체중 그래프의 점을 누르면 그 무렵 사진이 떠요',
                                  style: _text(11, const Color(0xFF736E65)),
                                ),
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
}
