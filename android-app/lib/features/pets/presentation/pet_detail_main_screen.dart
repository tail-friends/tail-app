import '../../../core/debug_preview/ui_preview_navigation.dart';
import 'dart:math' as math;
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_svg/flutter_svg.dart';
import '../../../core/design_system/design_system.dart';
import '../../../core/design_system/widgets/app_glass_surface.dart';
import '../../auth/presentation/login_screen.dart';

TextStyle _text(double size, {Color color = const Color(0xFF2B2A26)}) =>
    TextStyle(
      fontFamily: 'Jua',
      fontSize: size,
      height:
          (size == 24
              ? 32
              : size == 11
              ? 14
              : size == 16
              ? 21
              : 19) /
          size,
      color: color,
    );

class PetDetailMainScreen extends StatelessWidget {
  const PetDetailMainScreen.preview({
    super.key,
    this.beforeSummary,
    this.summaryOverride,
    this.recentOverride,
    this.subtitle = '레오파드 게코 · 탠저린 · 수컷 · 생후 2년 3개월',
    this.speech = '오늘 밥 먹는 날!',
    this.speechOpacity = .45,
    this.backgroundAsset = 'assets/images/pet_detail_main_background.png',
    this.backgroundHeight = 1354,
    this.photoAsset = 'assets/icons/pet_detail_empty_photo.svg',
    this.chartCaption = '최근 53.4g (+1.4g)',
    this.chartMaxCaption = '최대 53.4g · 10월 20일',
  });
  // Debug-only presentation slots; the original 05 preview stays unchanged.
  final Widget? beforeSummary, summaryOverride, recentOverride;
  final String subtitle, speech, backgroundAsset, photoAsset;
  final String chartCaption, chartMaxCaption;
  final double speechOpacity, backgroundHeight;
  void _notice(
    BuildContext c, [
    String message = '디자인 미리보기입니다. 실제 개체·기록·사진·일정은 변경되지 않았습니다.',
  ]) => ScaffoldMessenger.of(c)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(message)));
  Widget _icon(String name, [double size = 16]) => SvgPicture.asset(
    'assets/icons/$name.svg',
    width: size,
    height: size,
    excludeFromSemantics: true,
  );
  Widget _glass(
    Widget child, {
    double radius = 22,
    EdgeInsets padding = EdgeInsets.zero,
  }) => AppGlassSurface(
    borderRadius: BorderRadius.circular(radius),
    gradient: AppColors.glassSoftGradient,
    padding: padding,
    boxShadow: const [
      BoxShadow(
        color: Color(0x143D3329),
        offset: Offset(0, 12),
        blurRadius: 32,
      ),
    ],
    child: child,
  );
  Widget _pill(BuildContext c, String label) => TextButton(
    style: TextButton.styleFrom(minimumSize: const Size(44, 44)),
    onPressed: () =>
        openUiPreviewOr(c, label == '수정' ? '05-1' : '09-2', () => _notice(c)),
    child: _glass(
      Text(label, style: _text(12)),
      radius: 999,
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
    ),
  );
  Widget _hero(BuildContext c) => SizedBox(
    height: 230,
    child: DecoratedBox(
      decoration: BoxDecoration(
        color: const Color(0xFFE4DDD3),
        borderRadius: BorderRadius.circular(24),
      ),
      child: Stack(
        children: [
          Center(
            child: SizedBox(
              width: 28,
              height: 24,
              child: SvgPicture.asset(photoAsset, excludeFromSemantics: true),
            ),
          ),
          Positioned(
            left: 11,
            right: 11,
            top: 7,
            child: Row(
              children: [
                IconButton(
                  key: const ValueKey('pet_detail_main_back'),
                  tooltip: '뒤로가기',
                  padding: EdgeInsets.zero,
                  onPressed: () => Navigator.maybePop(c),
                  icon: _glass(
                    SizedBox.square(
                      dimension: 36,
                      child: Center(child: _icon('terms_chevron_left')),
                    ),
                    radius: 999,
                  ),
                ),
                const Spacer(),
                _pill(c, '수정'),
              ],
            ),
          ),
          Positioned(
            right: 24,
            top: 73,
            child: Opacity(
              opacity: speechOpacity,
              child: _glass(
                Text(speech, style: _text(12)),
                radius: 999,
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 6,
                ),
              ),
            ),
          ),
          Positioned(
            left: 4,
            bottom: 0,
            child: Opacity(opacity: .45, child: _pill(c, '사막 · 평소')),
          ),
        ],
      ),
    ),
  );
  Widget _summary(BuildContext context) => _glass(
    LayoutBuilder(
      builder: (c, b) {
        final cards = [
          for (final item in [
            ('다음 급여', '오늘', '4일 주기'),
            ('마지막 탈피', '12일 전', '평균 21일'),
            ('체중', '53.4g', '+1.4g'),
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
                          ? const Color(0xFF96570C)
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
                children: cards,
              )
            : Row(children: [for (final card in cards) Expanded(child: card)]);
      },
    ),
    padding: const EdgeInsets.all(6),
  );
  Widget _quick(BuildContext context) => _glass(
    LayoutBuilder(
      builder: (c, b) {
        final items = [
          for (final item in [
            ('급여', 'feed'),
            ('탈피', 'shed'),
            ('체중', 'weight'),
            ('청소', 'drop'),
            ('환경', 'thermo_small'),
          ])
            TextButton(
              key: ValueKey('pet_detail_action_${item.$2}'),
              onPressed: () => openUiPreviewOr(
                context,
                const {
                  'feed': '05-a',
                  'shed': '05-4',
                  'weight': '05-3',
                  'drop': '05-e',
                  'thermo_small': '05-f',
                }[item.$2]!,
                () => _notice(context),
              ),
              style: TextButton.styleFrom(
                padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 9),
                minimumSize: const Size(44, 44),
              ),
              child: Column(
                children: [
                  _icon('pet_detail_empty_${item.$2}', 14),
                  const SizedBox(height: 5),
                  Text(item.$1, style: _text(12)),
                ],
              ),
            ),
        ];
        return MediaQuery.textScalerOf(c).scale(12) > 18
            ? Wrap(
                children: [
                  for (final item in items)
                    SizedBox(width: (b.maxWidth - 8) / 3, child: item),
                ],
              )
            : Row(children: [for (final item in items) Expanded(child: item)]);
      },
    ),
    padding: const EdgeInsets.all(6),
  );
  Widget _chart() => _glass(
    Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Wrap(
          alignment: WrapAlignment.spaceBetween,
          spacing: 12,
          runSpacing: 4,
          children: [
            Text('체중 변화', style: _text(13)),
            Text(chartCaption, style: _text(11)),
          ],
        ),
        const SizedBox(height: 10),
        SizedBox(
          height: 120,
          child: LayoutBuilder(
            builder: (c, b) => Stack(
              children: [
                Positioned(
                  left: 0,
                  right: 0,
                  top: 13.5,
                  height: 1,
                  child: SvgPicture.asset(
                    'assets/images/pet_detail_main_graph_0.svg',
                    fit: BoxFit.fill,
                  ),
                ),
                Positioned(
                  left: 0,
                  right: 0,
                  top: 103.5,
                  height: 1,
                  child: SvgPicture.asset(
                    'assets/images/pet_detail_main_graph_1.svg',
                    fit: BoxFit.fill,
                  ),
                ),
                Positioned(
                  left: b.maxWidth * .0168,
                  right: b.maxWidth * .0168,
                  top: 12.6,
                  height: 85.9,
                  child: SvgPicture.asset(
                    'assets/images/pet_detail_main_graph_2.svg',
                    fit: BoxFit.fill,
                  ),
                ),
                Positioned(
                  right: b.maxWidth * .0048,
                  top: 17.5,
                  width: b.maxWidth * .0291,
                  height: 9,
                  child: SvgPicture.asset(
                    'assets/images/pet_detail_main_graph_3.svg',
                    fit: BoxFit.fill,
                  ),
                ),
                Positioned(
                  right: -b.maxWidth * .0065,
                  top: 13.5,
                  width: b.maxWidth * .053,
                  height: 17,
                  child: SvgPicture.asset(
                    'assets/images/pet_detail_main_graph_4.svg',
                    fit: BoxFit.fill,
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 10),
        Wrap(
          alignment: WrapAlignment.spaceBetween,
          spacing: 12,
          runSpacing: 4,
          children: [
            Text('최소 41.0g · 5월', style: _text(11)),
            Text(chartMaxCaption, style: _text(11)),
          ],
        ),
      ],
    ),
    padding: const EdgeInsets.all(18),
  );
  Widget _recent(BuildContext context) => _glass(
    Column(
      children: [
        for (final item in [
          ('체중', '53.4g · +1.4g', '10.20', 'weight'),
          ('급여', '귀뚜라미 5마리', '10.16', 'feed'),
          ('체중', '52.0g · +0.5g', '10.13', 'weight'),
        ])
          Column(
            children: [
              if (item.$3 != '10.20')
                const Divider(height: 1, color: Color(0xFFE6E1D6)),
              Row(
                children: [
                  Expanded(
                    child: AppRecordRow(
                      title: item.$1,
                      meta: item.$2,
                      trailing: item.$3,
                      icon: _icon('pet_detail_empty_${item.$4}'),
                      titleStyle: _text(13),
                      metaStyle: _text(11),
                      trailingStyle: _text(12),
                    ),
                  ),
                  IconButton(
                    tooltip: '${item.$3} ${item.$1} 기록 삭제 미리보기',
                    onPressed: () => openUiPreviewOr(
                      context,
                      '05-b',
                      () => _notice(context, '기록 삭제 기능은 아직 연결되지 않았습니다.'),
                    ),
                    icon: _icon('pet_detail_main_remove', 9),
                  ),
                ],
              ),
            ],
          ),
      ],
    ),
    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
  );
  Widget _management(BuildContext context) => _glass(
    Column(
      children: [
        for (final item in [
          ('성장 앨범', 'photo_add_camera'),
          ('합사 보기', 'profile_settings_home'),
          ('번식 기록', 'notification_egg'),
          ('쿨링(휴면) 모드', 'pet_detail_empty_thermo'),
        ])
          Column(
            children: [
              if (item.$1 != '성장 앨범')
                const Divider(height: 1, color: Color(0xFFE6E1D6)),
              InkWell(
                key: ValueKey('pet_detail_manage_${item.$1}'),
                onTap: () => openUiPreviewOr(
                  context,
                  const {
                    '성장 앨범': '13',
                    '합사 보기': '12-3',
                    '번식 기록': '16',
                    '쿨링(휴면) 모드': '05-g',
                  }[item.$1]!,
                  () => _notice(context),
                ),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 14,
                  ),
                  child: Row(
                    children: [
                      _icon(item.$2, 18),
                      const SizedBox(width: 10),
                      Expanded(
                        child: LayoutBuilder(
                          builder: (c, b) {
                            final badge = Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 7,
                                vertical: 2,
                              ),
                              decoration: BoxDecoration(
                                color: const Color(0xFFF3EFE6),
                                borderRadius: BorderRadius.circular(999),
                              ),
                              child: Text('준비 중', style: _text(10)),
                            );
                            return b.maxWidth < 170 ||
                                    MediaQuery.textScalerOf(c).scale(13) > 18
                                ? Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(item.$1, style: _text(13)),
                                      const SizedBox(height: 4),
                                      badge,
                                    ],
                                  )
                                : Row(
                                    children: [
                                      Expanded(
                                        child: Text(item.$1, style: _text(13)),
                                      ),
                                      badge,
                                    ],
                                  );
                          },
                        ),
                      ),
                      const SizedBox(width: 8),
                      _icon('home_metric_chevron_right', 14),
                    ],
                  ),
                ),
              ),
            ],
          ),
      ],
    ),
    padding: const EdgeInsets.symmetric(horizontal: 2, vertical: 4),
  );
  @override
  Widget build(BuildContext context) {
    if (!kDebugMode) return const LoginScreen();
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: const SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.dark,
      ),
      child: Scaffold(
        backgroundColor: const Color(0xFFFAF7F0),
        body: Stack(
          children: [
            Positioned(
              top: 0,
              left: 0,
              right: 0,
              height: backgroundHeight,
              child: Image.asset(
                backgroundAsset,
                fit: BoxFit.fill,
                excludeFromSemantics: true,
              ),
            ),
            SafeArea(
              child: SingleChildScrollView(
                key: const ValueKey('pet_detail_main_scroll'),
                padding: EdgeInsets.fromLTRB(
                  24,
                  math.max(4, 54 - MediaQuery.paddingOf(context).top),
                  24,
                  31,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _hero(context),
                    const SizedBox(height: 20),
                    Text('욱이', style: _text(24).copyWith(letterSpacing: -.6)),
                    const SizedBox(height: 2),
                    Text(subtitle, style: _text(11)),
                    const SizedBox(height: 20),
                    if (beforeSummary != null) ...[
                      beforeSummary!,
                      const SizedBox(height: 20),
                    ],
                    summaryOverride ?? _summary(context),
                    const SizedBox(height: 20),
                    _quick(context),
                    const SizedBox(height: 20),
                    _chart(),
                    const SizedBox(height: 20),
                    Row(
                      children: [
                        Expanded(child: Text('최근 기록', style: _text(13))),
                        TextButton(
                          onPressed: () => openUiPreviewOr(
                            context,
                            '08',
                            () => _notice(context),
                          ),
                          child: Text('전체 보기', style: _text(14)),
                        ),
                      ],
                    ),
                    const SizedBox(height: 20),
                    recentOverride ?? _recent(context),
                    const SizedBox(height: 20),
                    Text('관리', style: _text(13)),
                    const SizedBox(height: 20),
                    _management(context),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
