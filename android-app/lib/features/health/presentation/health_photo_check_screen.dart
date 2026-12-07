import '../../../core/debug_preview/ui_preview_navigation.dart';
import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../../core/design_system/design_system.dart';
import '../../../core/design_system/widgets/app_glass_surface.dart';
import '../../auth/presentation/login_screen.dart';

const healthPhotoPreviewNotice =
    '이 화면은 Figma 디자인 미리보기입니다. 날짜·개체·체크 결과는 예시이며 실제 건강 진단이 아닙니다. 카메라·앨범·권한 요청·업로드·AI 분석·기록 조회와 저장은 실행되지 않습니다. 하루 한도 문구도 디자인 예시입니다.';
const healthPhotoCameraNotice = '디자인 미리보기입니다. 실제 카메라 기능은 연결되지 않았습니다.';
const healthPhotoAlbumNotice = '디자인 미리보기입니다. 실제 사진 선택 기능은 연결되지 않았습니다.';
const healthPhotoHistoryNotice = '실제 건강 체크 결과는 아직 연결되지 않았습니다.';
final _previewNavigators = Expando<bool>();

Future<void> showHealthPhotoCheckPreview(BuildContext context) async {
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
        content: const Text(healthPhotoPreviewNotice),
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
      builder: (_) => const HealthPhotoCheckScreen.preview(),
    );
    await navigator.push(route);
    await route.completed;
  } finally {
    _previewNavigators[navigator] = false;
  }
}

// Display fixtures only; these are neither health records nor API response fields.
const _examples = [
  (date: '10월 20일 · 욱이', status: '확인 필요 1', color: Color(0xFFF3E2C2)),
  (date: '9월 28일 · 욱이', status: '모두 양호', color: Color(0xFFE4EEDF)),
  (date: '9월 12일 · 치토', status: '판단 불가 1', color: Color(0xFFE6E1D6)),
];
const _tabs = ['경고', '사진 체크', '진료', '온습도'];

class HealthPhotoCheckScreen extends StatefulWidget {
  const HealthPhotoCheckScreen.preview({super.key});
  @override
  State<HealthPhotoCheckScreen> createState() => _PhotoState();
}

class _PhotoState extends State<HealthPhotoCheckScreen> {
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
                    'assets/images/batch_cleaning_background.png',
                    fit: BoxFit.fitWidth,
                    excludeFromSemantics: true,
                  ),
                ),
                SafeArea(
                  child: SingleChildScrollView(
                    key: const ValueKey('photo_scroll'),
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
                        _upload(),
                        const SizedBox(height: 18),
                        Text(
                          '지난 체크',
                          style: _style(12, 17, const Color(0xFF6B675E)),
                        ),
                        const SizedBox(height: 18),
                        AppGlassSurface(
                          key: const ValueKey('photo_history'),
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
                                _historyRow(i),
                              ],
                            ],
                          ),
                        ),
                        const SizedBox(height: 18),
                        Text(
                          'AI 분석은 캐릭터 생성과 같은 하루 한도를 써요',
                          style: _style(11, 16, _muted),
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
    key: const ValueKey('photo_header'),
    children: [
      Semantics(
        label: '뒤로가기',
        button: true,
        excludeSemantics: true,
        onTap: _back,
        child: GestureDetector(
          key: const ValueKey('photo_back'),
          behavior: HitTestBehavior.opaque,
          onTap: _back,
          child: SizedBox.square(
            dimension: 44,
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
      const SizedBox(width: 44, height: 44),
    ],
  );

  Widget _tabBar() => AppGlassSurface(
    key: const ValueKey('photo_tabs'),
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
                key: ValueKey('photo_tab_$i'),
                label: _tabs[i],
                button: true,
                selected: i == 1,
                excludeSemantics: true,
                onTap: () {
                  if (i != 1) {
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
                    if (i != 1) {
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
                          vertical: i == 1 ? 9 : 10,
                        ),
                        decoration: i == 1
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
                          style: _style(12, 17, i == 1 ? Colors.white : _muted),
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

  Widget _upload() => AppGlassSurface(
    key: const ValueKey('photo_upload'),
    borderRadius: BorderRadius.circular(22),
    gradient: AppColors.glassSoftGradient,
    padding: const EdgeInsets.fromLTRB(23, 23, 23, 18.5),
    boxShadow: const [
      BoxShadow(
        color: Color(0x143D3329),
        offset: Offset(0, 12),
        blurRadius: 32,
      ),
    ],
    child: Column(
      children: [
        Container(
          key: const ValueKey('photo_camera_icon'),
          width: 52,
          height: 52,
          alignment: Alignment.center,
          decoration: const BoxDecoration(
            color: _green,
            shape: BoxShape.circle,
            boxShadow: [
              BoxShadow(
                color: Color(0x3314120F),
                offset: Offset(0, 10),
                blurRadius: 24,
              ),
            ],
          ),
          child: SvgPicture.asset(
            'assets/icons/health_photo_camera.svg',
            width: 16,
            height: 16,
            excludeFromSemantics: true,
          ),
        ),
        const SizedBox(height: 12),
        Text(
          '사진 한 장으로 건강 체크',
          textAlign: TextAlign.center,
          style: _style(14, 20),
        ),
        const SizedBox(height: 12),
        Text(
          '남은 허물 · 눈 · 꼬리 두께 · 체형 · 피부를 살펴봐요',
          textAlign: TextAlign.center,
          style: _style(11, 16, _muted),
        ),
        const SizedBox(height: 7.5),
        IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(
                child: _photoButton(
                  '카메라',
                  healthPhotoCameraNotice,
                  primary: true,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(child: _photoButton('앨범', healthPhotoAlbumNotice)),
            ],
          ),
        ),
      ],
    ),
  );

  Widget _photoButton(String label, String notice, {bool primary = false}) {
    final text = Padding(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
      child: Text(
        label,
        textAlign: TextAlign.center,
        style: _style(12, 17, primary ? Colors.white : const Color(0xFF6B675E)),
      ),
    );
    return Semantics(
      label: label,
      button: true,
      excludeSemantics: true,
      onTap: () => _notice(notice),
      child: GestureDetector(
        key: ValueKey('photo_button_$label'),
        behavior: HitTestBehavior.opaque,
        onTap: () => _notice(notice),
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 44),
          child: Center(
            child: SizedBox(
              width: double.infinity,
              child: primary
                  ? DecoratedBox(
                      decoration: BoxDecoration(
                        color: _green,
                        borderRadius: BorderRadius.circular(999),
                        border: Border.all(color: const Color(0xE6E6E1D6)),
                        boxShadow: const [
                          BoxShadow(
                            color: Color(0x1A3D2E1F),
                            offset: Offset(0, 2),
                            blurRadius: 8,
                          ),
                        ],
                      ),
                      child: text,
                    )
                  : AppGlassSurface(
                      borderRadius: BorderRadius.circular(999),
                      child: text,
                    ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _historyRow(int index) {
    final example = _examples[index];
    final status = DecoratedBox(
      key: ValueKey('photo_status_$index'),
      decoration: BoxDecoration(
        color: example.color,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
        child: Text(
          example.status,
          style: _style(11, 16, index == 2 ? const Color(0xFF555149) : _green),
        ),
      ),
    );
    return Semantics(
      label: '디자인 예시: ${example.date}, 5개 항목, ${example.status}',
      button: true,
      excludeSemantics: true,
      onTap: () => openUiPreviewOr(
        context,
        index == 0 ? '11-1' : '',
        () => _notice(healthPhotoHistoryNotice),
      ),
      child: GestureDetector(
        key: ValueKey('photo_history_$index'),
        behavior: HitTestBehavior.opaque,
        onTap: () => openUiPreviewOr(
          context,
          index == 0 ? '11-1' : '',
          () => _notice(healthPhotoHistoryNotice),
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 14),
          child: LayoutBuilder(
            builder: (context, constraints) {
              final info = Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(example.date, style: _style(13, 18)),
                  const SizedBox(height: 3),
                  Text('5개 항목', style: _style(11, 16, _muted)),
                ],
              );
              if (MediaQuery.textScalerOf(context).scale(12) > 16 ||
                  constraints.maxWidth < 260) {
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    info,
                    const SizedBox(height: 8),
                    Align(alignment: Alignment.centerRight, child: status),
                  ],
                );
              }
              return Row(
                children: [
                  Expanded(child: info),
                  const SizedBox(width: 12),
                  status,
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}
