import '../../../core/debug_preview/ui_preview_navigation.dart';
import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../../core/design_system/design_system.dart';
import '../../../core/design_system/widgets/app_glass_surface.dart';
import '../../auth/presentation/login_screen.dart';

const healthVetVisitsPreviewNotice =
    '이 화면은 Figma 디자인 미리보기입니다. 표시된 병원, 진료, 진단, 처방 및 방문 일정은 예시이며 실제 기록 조회·저장·알림은 실행되지 않습니다. 지난 날짜나 투약 일정도 실제 예정 또는 처방이 아닙니다.';
const healthVetVisitsAddNotice = '진료 기록 추가 기능은 아직 연결되지 않았습니다.';
const healthVetVisitsDetailNotice = '디자인 미리보기입니다. 실제 진료 기록 상세 조회는 연결되지 않았습니다.';
final _previewNavigators = Expando<bool>();

Future<void> showHealthVetVisitsPreview(BuildContext context) async {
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
        content: const Text(healthVetVisitsPreviewNotice),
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
      builder: (_) => const HealthVetVisitsScreen.preview(),
    );
    await navigator.push(route);
    await route.completed;
  } finally {
    _previewNavigators[navigator] = false;
  }
}

// Figma display samples only; no hospital records, medication schedules or API IDs.
const _examples = [
  (title: '10월 18일  치토 · 장내 기생충', detail: '구충제 5일분 · 투약 일정 진행 중'),
  (title: '7월 2일  욱이 · 정기 검진', detail: '이상 없음'),
  (title: '4월 11일  레오 · 탈피 부전', detail: '발가락 허물 제거'),
];
const _tabs = ['경고', '사진 체크', '진료', '온습도'];

class HealthVetVisitsScreen extends StatefulWidget {
  const HealthVetVisitsScreen.preview({super.key});
  @override
  State<HealthVetVisitsScreen> createState() => _VisitsState();
}

class _VisitsState extends State<HealthVetVisitsScreen> {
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
                    'assets/images/health_vet_visits_background.png',
                    fit: BoxFit.fitWidth,
                    excludeFromSemantics: true,
                  ),
                ),
                SafeArea(
                  child: SingleChildScrollView(
                    key: const ValueKey('vet_list_scroll'),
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
                        _tabBar(),
                        const SizedBox(height: 18),
                        Semantics(
                          label:
                              '디자인 예시 일정: 11월 1일 일요일, 해든 특수동물병원, 치토. 실제 예약이나 알림이 아닙니다.',
                          excludeSemantics: true,
                          child: AppGlassSurface(
                            key: const ValueKey('vet_list_next'),
                            borderRadius: BorderRadius.circular(22),
                            gradient: AppColors.glassSoftGradient,
                            padding: const EdgeInsets.all(19),
                            boxShadow: const [
                              BoxShadow(
                                color: Color(0x143D3329),
                                offset: Offset(0, 12),
                                blurRadius: 32,
                              ),
                            ],
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text('다음 방문', style: _style(11, 16, _muted)),
                                const SizedBox(height: 6),
                                Text(
                                  '11월 1일 (일) · 해든 특수동물병원',
                                  style: _style(14, 20),
                                ),
                                const SizedBox(height: 6),
                                Text(
                                  '치토 · 하루 전에 알려드려요',
                                  style: _style(
                                    11,
                                    16,
                                    const Color(0xFF6B675E),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(height: 18),
                        AppGlassSurface(
                          key: const ValueKey('vet_list_visits'),
                          borderRadius: BorderRadius.circular(22),
                          gradient: AppColors.glassSoftGradient,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 17,
                            vertical: 5,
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
                                _visitRow(i),
                              ],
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
    key: const ValueKey('vet_list_header'),
    children: [
      Semantics(
        label: '뒤로가기',
        button: true,
        excludeSemantics: true,
        onTap: _back,
        child: GestureDetector(
          key: const ValueKey('vet_list_back'),
          behavior: HitTestBehavior.opaque,
          onTap: _back,
          child: SizedBox(
            width: 50,
            height: 44,
            child: Align(
              alignment: Alignment.centerLeft,
              child: AppGlassSurface(
                borderRadius: BorderRadius.circular(18),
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
            '건강 관리',
            textAlign: TextAlign.center,
            style: _style(14, 20),
          ),
        ),
      ),
      Semantics(
        label: '추가',
        button: true,
        excludeSemantics: true,
        onTap: () => openUiPreviewOr(
          context,
          '11-2',
          () => _notice(healthVetVisitsAddNotice),
        ),
        child: GestureDetector(
          key: const ValueKey('vet_list_add'),
          behavior: HitTestBehavior.opaque,
          onTap: () => openUiPreviewOr(
            context,
            '11-2',
            () => _notice(healthVetVisitsAddNotice),
          ),
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 44),
            child: Center(
              child: AppGlassSurface(
                borderRadius: BorderRadius.circular(999),
                child: SizedBox(
                  width: 50,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 9),
                    child: Text(
                      '추가',
                      textAlign: TextAlign.center,
                      style: _style(12, 17, const Color(0xFF6B675E)),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    ],
  );

  Widget _tabBar() => AppGlassSurface(
    key: const ValueKey('vet_list_tabs'),
    borderRadius: BorderRadius.circular(999),
    gradient: AppColors.glassSoftGradient,
    padding: const EdgeInsets.symmetric(horizontal: 4),
    child: IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (var i = 0; i < _tabs.length; i++)
            Expanded(
              child: Semantics(
                key: ValueKey('vet_list_tab_$i'),
                label: _tabs[i],
                button: true,
                selected: i == 2,
                excludeSemantics: true,
                onTap: () {
                  if (i != 2) {
                    openUiPreviewOr(
                      context,
                      const ['11', '11-0', '11-3', '11-4'][i],
                      () => _notice('다른 탭은 아직 연결되지 않았습니다.'),
                    );
                  }
                },
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: () {
                    if (i != 2) {
                      openUiPreviewOr(
                        context,
                        const ['11', '11-0', '11-3', '11-4'][i],
                        () => _notice('다른 탭은 아직 연결되지 않았습니다.'),
                      );
                    }
                  },
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(minHeight: 45),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 4),
                      child: Container(
                        alignment: Alignment.center,
                        padding: EdgeInsets.symmetric(
                          vertical: i == 2 ? 9 : 10,
                        ),
                        decoration: i == 2
                            ? BoxDecoration(
                                color: _green,
                                border: Border.all(
                                  color: const Color(0xE6E6E1D6),
                                ),
                                borderRadius: BorderRadius.circular(999),
                                boxShadow: const [
                                  BoxShadow(
                                    color: Color(0x1A3D2E1F),
                                    offset: Offset(0, 2),
                                    blurRadius: 8,
                                  ),
                                ],
                              )
                            : null,
                        child: Text(
                          _tabs[i],
                          textAlign: TextAlign.center,
                          style: _style(12, 17, i == 2 ? Colors.white : _muted),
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
  );

  Widget _visitRow(int index) {
    final example = _examples[index];
    return Semantics(
      label: '디자인 예시: ${example.title}, ${example.detail}',
      button: true,
      excludeSemantics: true,
      onTap: () => _notice(healthVetVisitsDetailNotice),
      child: GestureDetector(
        key: ValueKey('vet_list_row_$index'),
        behavior: HitTestBehavior.opaque,
        onTap: () => _notice(healthVetVisitsDetailNotice),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 14),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(example.title, style: _style(13, 18)),
                    const SizedBox(height: 3),
                    Text(example.detail, style: _style(11, 16, _muted)),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              SvgPicture.asset(
                'assets/icons/health_vet_visits_chevron.svg',
                width: 14,
                height: 14,
                excludeFromSemantics: true,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
