import '../../../core/debug_preview/ui_preview_navigation.dart';
import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../../core/design_system/design_system.dart';
import '../../../core/design_system/widgets/app_glass_surface.dart';
import '../../auth/presentation/login_screen.dart';

const healthPhotoResultPreviewNotice =
    '이 화면은 Figma 디자인 미리보기입니다. 표시된 개체 정보와 건강 체크 결과는 예시이며 실제 AI 분석이나 진료 기록이 아닙니다. 실제 사진 접근·카메라·기록 조회와 저장도 실행되지 않습니다.';
const healthPhotoResultRetakeNotice = '다시 찍기 기능은 아직 연결되지 않았습니다.';
const healthPhotoResultRecordNotice = '진료 기록 기능은 아직 연결되지 않았습니다.';
final _previewNavigators = Expando<bool>();

Future<void> showHealthPhotoCheckResultPreview(BuildContext context) async {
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
        content: const Text(healthPhotoResultPreviewNotice),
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
      builder: (_) => const HealthPhotoCheckResultScreen.preview(),
    );
    await navigator.push(route);
    await route.completed;
  } finally {
    _previewNavigators[navigator] = false;
  }
}

// Figma display samples only, not medical classifications or server fields.
const _examples = [
  (
    title: '남은 허물',
    detail: '발가락에 허물이 남아 보여요',
    status: '확인 필요',
    background: Color(0xFFFBEBD3),
    foreground: Color(0xFF96570C),
  ),
  (
    title: '눈 상태',
    detail: '또렷하고 감기지 않았어요',
    status: '양호',
    background: Color(0xFFE4EEDF),
    foreground: Color(0xFF336B41),
  ),
  (
    title: '꼬리 두께',
    detail: '이전 사진과 비슷해요',
    status: '양호',
    background: Color(0xFFE4EEDF),
    foreground: Color(0xFF336B41),
  ),
  (
    title: '체형',
    detail: '척추·골반이 드러나지 않아요',
    status: '양호',
    background: Color(0xFFE4EEDF),
    foreground: Color(0xFF336B41),
  ),
  (
    title: '피부',
    detail: '사진이 흐려 판단하기 어려워요',
    status: '판단 불가',
    background: Color(0xFFF3EFE6),
    foreground: Color(0xFF6B675E),
  ),
];

class HealthPhotoCheckResultScreen extends StatefulWidget {
  const HealthPhotoCheckResultScreen.preview({super.key});
  @override
  State<HealthPhotoCheckResultScreen> createState() => _ResultState();
}

class _ResultState extends State<HealthPhotoCheckResultScreen> {
  static const _green = Color(0xFF2F6B57);
  static const _ink = Color(0xFF2B2A26);
  static const _muted = Color(0xFF736E65);
  final _messenger = GlobalKey<ScaffoldMessengerState>();
  bool _leaving = false;

  TextStyle _style(double size, double height, [Color color = _ink]) =>
      AppTypography.bodyRegular.copyWith(
        fontFamily: 'Jua',
        fontSize: size,
        height: height / size,
        color: color,
        letterSpacing: size == 13 || size == 20 ? -0.1 : 0,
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
                    'assets/images/health_photo_result_background.png',
                    fit: BoxFit.fitWidth,
                    excludeFromSemantics: true,
                  ),
                ),
                SafeArea(
                  child: SingleChildScrollView(
                    key: const ValueKey('result_scroll'),
                    padding: EdgeInsets.fromLTRB(
                      24,
                      math.max(4, 58 - MediaQuery.paddingOf(context).top),
                      24,
                      24,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        _header(),
                        const SizedBox(height: 18),
                        _identity(),
                        const SizedBox(height: 18),
                        AppGlassSurface(
                          key: const ValueKey('result_items'),
                          borderRadius: BorderRadius.circular(22),
                          gradient: AppColors.glassSoftGradient,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 17,
                            vertical: 3,
                          ),
                          boxShadow: const [
                            BoxShadow(
                              color: Color(0x143D3329),
                              offset: Offset(0, 12),
                              blurRadius: 32,
                            ),
                          ],
                          child: Column(
                            children: [
                              for (var i = 0; i < _examples.length; i++) ...[
                                if (i != 0)
                                  const Divider(
                                    height: 1,
                                    thickness: 1,
                                    color: Color(0xFFE6E1D6),
                                  ),
                                _resultRow(i),
                              ],
                            ],
                          ),
                        ),
                        const SizedBox(height: 18),
                        DecoratedBox(
                          key: const ValueKey('result_disclaimer'),
                          decoration: BoxDecoration(
                            color: const Color(0xFFF3EFE6),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 14,
                              vertical: 12,
                            ),
                            child: Text(
                              '이 결과는 참고용이에요. 이상이 의심되면 특수동물 병원에 문의하세요.',
                              style: _style(13, 19, const Color(0xFF6B675E)),
                            ),
                          ),
                        ),
                        const SizedBox(height: 18),
                        IntrinsicHeight(
                          child: Row(
                            key: const ValueKey('result_actions'),
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              Expanded(child: _retake()),
                              const SizedBox(width: 8),
                              Expanded(
                                child: AppButton(
                                  key: const ValueKey('result_record'),
                                  label:
                                      MediaQuery.textScalerOf(
                                            context,
                                          ).scale(14) >
                                          14
                                      ? '진료 기록\n남기기'
                                      : '진료 기록 남기기',
                                  onPressed: () => openUiPreviewOr(
                                    context,
                                    '11-2',
                                    () =>
                                        _notice(healthPhotoResultRecordNotice),
                                  ),
                                  backgroundColor: _green,
                                  foregroundColor: Colors.white,
                                  minHeight: 48,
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
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _header() => Row(
    key: const ValueKey('result_header'),
    children: [
      Semantics(
        label: '뒤로가기',
        button: true,
        excludeSemantics: true,
        onTap: _back,
        child: GestureDetector(
          key: const ValueKey('result_back'),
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
            '사진 건강 체크',
            textAlign: TextAlign.center,
            style: _style(14, 20).copyWith(letterSpacing: -0.2),
          ),
        ),
      ),
      const SizedBox(width: 44, height: 44),
    ],
  );

  Widget _identity() => Semantics(
    label: '디자인 예시: 욱이, 10월 20일 사진, 5개 항목 중 확인 필요 1개',
    excludeSemantics: true,
    child: Row(
      key: const ValueKey('result_identity'),
      children: [
        Container(
          key: const ValueKey('result_avatar'),
          width: 72,
          height: 72,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: _green,
            borderRadius: BorderRadius.circular(14),
          ),
          child: Text('욱', style: _style(20, 25, Colors.white)),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('욱이 · 10월 20일 사진', style: _style(13, 19)),
              const SizedBox(height: 2),
              Text(
                '5개 항목 중 확인 필요 1개',
                style: _style(11, 14, const Color(0xFF6B675E)),
              ),
            ],
          ),
        ),
      ],
    ),
  );

  Widget _resultRow(int index) {
    final example = _examples[index];
    final badge = DecoratedBox(
      key: ValueKey('result_status_$index'),
      decoration: BoxDecoration(
        color: example.background,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
        child: Text(example.status, style: _style(11, 14, example.foreground)),
      ),
    );
    return Semantics(
      label: '디자인 예시: ${example.title}, ${example.detail}, ${example.status}',
      excludeSemantics: true,
      child: Padding(
        key: ValueKey('result_row_$index'),
        padding: const EdgeInsets.symmetric(vertical: 14),
        child: LayoutBuilder(
          builder: (context, constraints) {
            final info = Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(example.title, style: _style(13, 19)),
                const SizedBox(height: 2),
                Text(example.detail, style: _style(11, 14, _muted)),
              ],
            );
            if (MediaQuery.textScalerOf(context).scale(12) > 16 ||
                constraints.maxWidth < 260) {
              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  info,
                  const SizedBox(height: 8),
                  Align(alignment: Alignment.centerRight, child: badge),
                ],
              );
            }
            return Row(
              children: [
                Expanded(child: info),
                const SizedBox(width: 12),
                badge,
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _retake() => Semantics(
    label: '다시 찍기',
    button: true,
    excludeSemantics: true,
    onTap: () => _notice(healthPhotoResultRetakeNotice),
    child: GestureDetector(
      key: const ValueKey('result_retake'),
      behavior: HitTestBehavior.opaque,
      onTap: () => _notice(healthPhotoResultRetakeNotice),
      child: AppGlassSurface(
        borderRadius: BorderRadius.circular(999),
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xB3FFFFFF), Color(0x59FFFFFF)],
        ),
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 48),
          child: Center(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8),
              child: Text(
                '다시 찍기',
                textAlign: TextAlign.center,
                style: _style(14, 20).copyWith(letterSpacing: -0.2),
              ),
            ),
          ),
        ),
      ),
    ),
  );
}
