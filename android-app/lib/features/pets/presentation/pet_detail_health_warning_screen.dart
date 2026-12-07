import '../../../core/debug_preview/ui_preview_navigation.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import '../../../core/design_system/design_system.dart';
import '../../../core/design_system/widgets/app_glass_surface.dart';
import '../../auth/presentation/login_screen.dart';
import 'pet_detail_main_screen.dart';

TextStyle _text(double size, {Color color = const Color(0xFF2B2A26)}) =>
    TextStyle(
      fontFamily: 'Jua',
      fontSize: size,
      height:
          (size == 11
              ? 14
              : size == 16
              ? 21
              : 19) /
          size,
      color: color,
    );

/// Static Figma 05-d example; never evaluates an animal's health.
class PetDetailHealthWarningScreen extends StatelessWidget {
  const PetDetailHealthWarningScreen.preview({super.key});
  void _notice(BuildContext c, String message) => ScaffoldMessenger.of(c)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(message)));
  Widget _pill(BuildContext c, String label, String message) => TextButton(
    key: ValueKey('health_warning_$label'),
    onPressed: () => openUiPreviewOr(
      c,
      const {'진료 기록': '11-2', '사육 가이드': '15'}[label] ?? '',
      () => _notice(c, message),
    ),
    style: TextButton.styleFrom(
      padding: EdgeInsets.zero,
      minimumSize: const Size(44, 44),
    ),
    child: AppGlassSurface(
      borderRadius: BorderRadius.circular(999),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
      child: Text(label, style: _text(12, color: const Color(0xFF6B675E))),
    ),
  );
  Widget _warning(BuildContext c) => Semantics(
    container: true,
    child: AppGlassSurface(
      key: const ValueKey('health_warning_card'),
      borderRadius: BorderRadius.circular(22),
      gradient: const LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [Color(0xE0FFFFFF), Color(0xBFF3E2C2)],
      ),
      padding: const EdgeInsets.all(14),
      boxShadow: const [
        BoxShadow(
          color: Color(0x0F3D2E1F),
          offset: Offset(0, 8),
          blurRadius: 24,
        ),
      ],
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '거식 경고 · 3번 연속 안 먹었어요',
                      style: _text(13, color: const Color(0xFFB23B30)),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '10/12 · 10/16 · 10/20 안 먹음 기록',
                      style: _text(11, color: const Color(0xFF6B675E)),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              _pill(c, '확인', '디자인 미리보기입니다. 실제 건강 경고 상태는 변경되지 않았습니다.'),
            ],
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 4,
            children: [
              _pill(
                c,
                '진료 기록',
                '진료 기록 연결은 아직 준비 중입니다. 실제 건강 정보는 조회하거나 저장하지 않습니다.',
              ),
              _pill(
                c,
                '사육 가이드',
                '사육 가이드 연결은 아직 준비 중입니다. 이 경고는 진단이 아닌 Figma 예시입니다.',
              ),
            ],
          ),
        ],
      ),
    ),
  );
  Widget _summary(BuildContext c) => AppGlassSurface(
    borderRadius: BorderRadius.circular(22),
    gradient: AppColors.glassSoftGradient,
    padding: const EdgeInsets.all(6),
    child: LayoutBuilder(
      builder: (c, b) {
        final items = [
          for (final item in [
            ('다음 급여', '8일 지남', '안 먹음 제외 · 10/8'),
            ('마지막 탈피', '12일 전', '평균 21일'),
            ('체중', '52.1g', '−0.4g'),
          ])
            Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    item.$1,
                    style: _text(11, color: const Color(0xFF6B675E)),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    item.$2,
                    style: _text(
                      16,
                      color: item.$1 == '다음 급여'
                          ? const Color(0xFFB23B30)
                          : const Color(0xFF2B2A26),
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    item.$3,
                    style: _text(11, color: const Color(0xFF6B675E)),
                  ),
                ],
              ),
            ),
        ];
        return b.maxWidth < 280 || MediaQuery.textScalerOf(c).scale(13) > 18
            ? Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: items,
              )
            : Row(children: [for (final item in items) Expanded(child: item)]);
      },
    ),
  );
  Widget _recent(BuildContext c) => AppGlassSurface(
    key: const ValueKey('health_warning_recent'),
    borderRadius: BorderRadius.circular(22),
    gradient: AppColors.glassSoftGradient,
    padding: const EdgeInsets.fromLTRB(16, 4, 10, 4),
    child: Column(
      children: [
        for (final item in [
          ('급여', '안 먹음', '10.20', 'pet_detail_health_warning_feed'),
          ('체중', '52.1g · −0.4g', '10.20', 'record_weight'),
          ('급여', '안 먹음', '10.16', 'pet_detail_health_warning_feed'),
        ]) ...[
          if (item.$1 == '체중' || item.$3 == '10.16')
            const Divider(height: 1, color: Color(0xFFE6E1D6)),
          Row(
            children: [
              Expanded(
                child: AppRecordRow(
                  title: item.$1,
                  meta: item.$2,
                  trailing: item.$3,
                  icon: SvgPicture.asset(
                    'assets/icons/${item.$4}.svg',
                    width: 16,
                    height: 16,
                  ),
                  titleStyle: _text(13),
                  metaStyle: _text(11),
                  trailingStyle: _text(12, color: const Color(0xFF736E65)),
                ),
              ),
              IconButton(
                tooltip: '${item.$3} ${item.$1} 기록 삭제 미리보기',
                onPressed: () => _notice(c, '기록 삭제 기능은 아직 연결되지 않았습니다.'),
                icon: SvgPicture.asset(
                  'assets/icons/pet_detail_main_remove.svg',
                  width: 10,
                  height: 10,
                ),
              ),
            ],
          ),
        ],
      ],
    ),
  );
  @override
  Widget build(BuildContext context) {
    if (!kDebugMode) return const LoginScreen();
    return PetDetailMainScreen.preview(
      subtitle: '레오파드 게코 · 탠저린 · 수컷 · 생후 1년 7개월',
      speech: '배고파요…',
      speechOpacity: 1,
      backgroundAsset: 'assets/images/pet_detail_health_warning_background.png',
      backgroundHeight: 1481,
      photoAsset: 'assets/icons/pet_detail_health_warning_photo.svg',
      beforeSummary: Builder(builder: _warning),
      summaryOverride: Builder(builder: _summary),
      recentOverride: Builder(builder: _recent),
      chartCaption: '최근 52.1g (−0.4g)',
      chartMaxCaption: '최대 52.5g · 10월 13일',
    );
  }
}
