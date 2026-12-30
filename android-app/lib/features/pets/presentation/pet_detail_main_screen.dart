import '../../../core/debug_preview/ui_preview_navigation.dart';
import 'dart:math' as math;
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_svg/flutter_svg.dart';
import '../../../core/design_system/design_system.dart';
import '../../../core/design_system/widgets/app_glass_surface.dart';
import '../../auth/presentation/login_screen.dart';
import '../domain/animal_detail.dart';
import '../domain/animal_home_selection.dart';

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
  }) : detail = null,
       onChooseAnimal = null,
       onEdit = null,
       onDelete = null,
       onHome = null,
       onCooling = null,
       homeSelection = null,
       onFeedInterval = null,
       onGuide = null;
  const PetDetailMainScreen.service({
    required AnimalDetail this.detail,
    required this.onChooseAnimal,
    required this.onGuide,
    this.onEdit,
    this.onDelete,
    this.onHome,
    this.onCooling,
    this.homeSelection,
    this.onFeedInterval,
    super.key,
  }) : beforeSummary = null,
       summaryOverride = null,
       recentOverride = null,
       subtitle = '',
       speech = '',
       speechOpacity = .45,
       backgroundAsset = 'assets/images/pet_detail_main_background.png',
       backgroundHeight = 1354,
       photoAsset = 'assets/icons/pet_detail_empty_photo.svg',
       chartCaption = '',
       chartMaxCaption = '';
  final AnimalDetail? detail;
  final VoidCallback? onChooseAnimal,
      onGuide,
      onEdit,
      onFeedInterval,
      onDelete,
      onCooling,
      onHome;
  final AnimalHomeSelection? homeSelection;
  bool get _service => detail != null;
  // Debug-only presentation slots; the original 05 preview stays unchanged.
  final Widget? beforeSummary, summaryOverride, recentOverride;
  final String subtitle, speech, backgroundAsset, photoAsset;
  final String chartCaption, chartMaxCaption;
  final double speechOpacity, backgroundHeight;
  void _notice(BuildContext c, [String? message]) => ScaffoldMessenger.of(c)
    ..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(
        content: Text(
          message ??
              (_service
                  ? '이 기능은 아직 연결되지 않았습니다.'
                  : '디자인 미리보기입니다. 실제 개체·기록·사진·일정은 변경되지 않았습니다.'),
        ),
      ),
    );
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
    onPressed: _service
        ? (label == '수정' ? onEdit : onHome)
        : () => openUiPreviewOr(
            c,
            label == '수정' ? '05-1' : '09-2',
            () => _notice(c),
          ),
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
          if (!_service || detail!.mood != AnimalMood.sleeping)
            Positioned(
              right: 24,
              left: _service ? 24 : null,
              top: 73,
              child: Opacity(
                opacity: speechOpacity,
                child: _glass(
                  Text(_service ? _moodLabel : speech, style: _text(12)),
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
            right: _service ? 4 : null,
            bottom: 0,
            child: Opacity(
              opacity: .45,
              child: _pill(c, _service ? _homeLabel : '사막 · 평소'),
            ),
          ),
        ],
      ),
    ),
  );
  String get _moodLabel => switch (detail!.mood) {
    AnimalMood.sleeping => '휴면 중',
    AnimalMood.unwell => '열린 기록 경고가 있어요',
    AnimalMood.hungry => '급여일이 지났어요',
    AnimalMood.feedDay => '오늘 밥 먹는 날!',
    AnimalMood.justShed => '최근 탈피 기록이 있어요',
    AnimalMood.normal => '평소 상태',
  };
  String get _homeLabel {
    if (homeSelection != null) return '${homeSelection!.label} · 평소';
    final character = detail!.character;
    if (character?.enclosureId != null) {
      return '사진 사육장 · ${character!.enclosureId}';
    }
    return switch (character?.home) {
      AnimalHome.desert => '사막 · 평소',
      AnimalHome.forest => '열대우림 · 평소',
      AnimalHome.rock => '바위 협곡 · 평소',
      AnimalHome.night => '달밤 · 평소',
      AnimalHome.pond => '물가 · 평소',
      null => '사육장 정보 없음',
    };
  }

  String get _subtitle => [
    detail!.species,
    if (detail!.morph?.isNotEmpty == true) detail!.morph!,
    if (detail!.sex != null)
      switch (detail!.sex!) {
        AnimalSex.male => '수컷',
        AnimalSex.female => '암컷',
        AnimalSex.unknown => '미구분',
      },
    if (detail!.hatchDate != null) '${detail!.hatchDate} 해칭',
  ].join(' · ');

  Widget _serviceInformation() => _glass(
    Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (detail!.memo?.isNotEmpty == true)
          Text(detail!.memo!, style: _text(13)),
        Text(
          detail!.character == null ? '캐릭터 정보 없음' : '캐릭터 표시 기능은 아직 연결되지 않았습니다.',
          style: _text(11),
        ),
        if (detail!.shed.inBluePhase) Text('탈피 블루 단계', style: _text(11)),
        if (detail!.shed.predictedDate != null)
          Text('서버 탈피 예상일 ${detail!.shed.predictedDate}', style: _text(11)),
        if (detail!.cooling != null)
          Text(
            '쿨링 기간 ${detail!.cooling!.startDate} – ${detail!.cooling!.endDate ?? '종료일 미지정'}',
            style: _text(11),
          ),
        for (final alert in detail!.alerts)
          Padding(
            padding: const EdgeInsets.only(top: 8),
            child: Text(
              alert.message,
              key: ValueKey('detail_alert_${alert.id}'),
              style: _text(13),
            ),
          ),
        if (detail!.alerts.isNotEmpty)
          Text('기록 기반 참고 경고이며 진단이 아닙니다.', style: _text(11)),
        Text('상세 응답에 종 ID가 없어 가이드를 자동 연결할 수 없습니다.', style: _text(11)),
        TextButton(
          key: const ValueKey('detail_manual_guide'),
          onPressed: onGuide,
          child: const Text('종을 직접 선택해 가이드 보기'),
        ),
        TextButton(
          key: const ValueKey('detail_feed_interval'),
          onPressed: onFeedInterval,
          child: const Text('급여 주기 설정'),
        ),
      ],
    ),
    padding: const EdgeInsets.all(18),
  );

  Widget _serviceSummary() {
    final d = detail!;
    final cards = [
      ('다음 급여', d.feed.nextDate ?? d.feed.label, '${d.feedIntervalDays}일 주기'),
      (
        '마지막 탈피',
        d.shed.lastDate ?? '기록 없음',
        d.shed.avgIntervalDays == null
            ? '평균 정보 없음'
            : '평균 ${d.shed.avgIntervalDays}일',
      ),
      (
        '체중',
        d.weight.latest == null ? '기록 없음' : '${d.weight.latest}g',
        d.weight.diff == null ? '변화 정보 없음' : '${d.weight.diff}g',
      ),
    ];
    return _glass(
      LayoutBuilder(
        builder: (c, b) {
          final children = [
            for (final card in cards)
              Padding(
                padding: const EdgeInsets.all(12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(card.$1, style: _text(11)),
                    const SizedBox(height: 4),
                    Text(card.$2, style: _text(16)),
                    const SizedBox(height: 4),
                    Text(card.$3, style: _text(11)),
                  ],
                ),
              ),
          ];
          return b.maxWidth < 280 || MediaQuery.textScalerOf(c).scale(13) > 18
              ? Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: children,
                )
              : Row(
                  children: [
                    for (final child in children) Expanded(child: child),
                  ],
                );
        },
      ),
      padding: const EdgeInsets.all(6),
    );
  }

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
              onPressed: _service
                  ? () => _notice(context)
                  : () => openUiPreviewOr(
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
                onTap: _service
                    ? item.$1 == '쿨링(휴면) 모드' && onCooling != null
                          ? onCooling
                          : () => _notice(context)
                    : () => openUiPreviewOr(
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
                              child: Text(
                                _service &&
                                        item.$1 == '쿨링(휴면) 모드' &&
                                        onCooling != null
                                    ? '설정'
                                    : '준비 중',
                                style: _text(10),
                              ),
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
    if (!kDebugMode && !_service) return const LoginScreen();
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
                    if (_service)
                      InkWell(
                        key: const ValueKey('detail_choose_animal'),
                        onTap: onChooseAnimal,
                        child: ConstrainedBox(
                          constraints: const BoxConstraints(minHeight: 44),
                          child: Text(
                            detail!.name,
                            style: _text(24).copyWith(letterSpacing: -.6),
                          ),
                        ),
                      )
                    else
                      Text('욱이', style: _text(24).copyWith(letterSpacing: -.6)),
                    const SizedBox(height: 2),
                    Text(_service ? _subtitle : subtitle, style: _text(11)),
                    const SizedBox(height: 20),
                    if (beforeSummary != null) ...[
                      beforeSummary!,
                      const SizedBox(height: 20),
                    ],
                    if (_service) ...[
                      _serviceInformation(),
                      const SizedBox(height: 20),
                    ],
                    _service
                        ? _serviceSummary()
                        : summaryOverride ?? _summary(context),
                    const SizedBox(height: 20),
                    _quick(context),
                    const SizedBox(height: 20),
                    _service
                        ? _glass(
                            const SizedBox(
                              height: 120,
                              child: Center(
                                child: Text('체중 그래프는 아직 조회하지 않았어요'),
                              ),
                            ),
                            padding: const EdgeInsets.all(18),
                          )
                        : _chart(),
                    const SizedBox(height: 20),
                    Row(
                      children: [
                        Expanded(child: Text('최근 기록', style: _text(13))),
                        TextButton(
                          onPressed: _service
                              ? () => _notice(context)
                              : () => openUiPreviewOr(
                                  context,
                                  '08',
                                  () => _notice(context),
                                ),
                          child: Text('전체 보기', style: _text(14)),
                        ),
                      ],
                    ),
                    const SizedBox(height: 20),
                    _service
                        ? _glass(
                            Text('최근 기록은 아직 조회하지 않았어요', style: _text(13)),
                            padding: const EdgeInsets.all(18),
                          )
                        : recentOverride ?? _recent(context),
                    const SizedBox(height: 20),
                    Text('관리', style: _text(13)),
                    const SizedBox(height: 20),
                    _management(context),
                    if (_service)
                      TextButton(
                        key: const ValueKey('detail_delete_animal'),
                        onPressed: onDelete,
                        style: TextButton.styleFrom(
                          foregroundColor: const Color(0xFFB23B30),
                          minimumSize: const Size(44, 44),
                        ),
                        child: Text(
                          '이 친구 삭제',
                          style: _text(13, color: const Color(0xFFB23B30)),
                        ),
                      ),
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
