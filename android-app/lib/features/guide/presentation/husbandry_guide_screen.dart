import 'dart:math' as math;
import 'package:dio/dio.dart';
import '../../../core/network/app_api_scope.dart';
import '../data/species_guide_repository.dart';
import '../../pets/presentation/pet_species_picker_sheet.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_svg/flutter_svg.dart';
import '../../../core/design_system/design_system.dart';
import '../../../core/design_system/widgets/app_glass_surface.dart';
import '../../auth/presentation/login_screen.dart';

const husbandryGuideScreenPreviewNotice =
    '이 화면은 Figma 디자인 미리보기입니다. 관리자·수정일과 가이드 문구는 제공된 디자인 시안이며 검증된 수의학적 조언이나 개체별 사육 기준이 아닙니다. 실제 개체 상태 분석·건강 판단·맞춤 추천·데이터 조회를 실행하지 않습니다.';
final _openNavigators = Expando<bool>();
Future<void> showHusbandryGuideScreenPreview(BuildContext context) async {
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
        content: const Text(husbandryGuideScreenPreviewNotice),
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
      builder: (_) => const HusbandryGuideScreen.preview(),
    );
    await nav.push(route);
    await route.completed;
  } finally {
    _openNavigators[nav] = false;
  }
}

class HusbandryGuideScreen extends StatefulWidget {
  const HusbandryGuideScreen.preview({super.key})
    : serviceMode = false,
      speciesId = null,
      repository = null;
  const HusbandryGuideScreen.service({
    this.speciesId,
    this.repository,
    super.key,
  }) : serviceMode = true;
  final bool serviceMode;
  final int? speciesId;
  final SpeciesGuideRepository? repository;
  @override
  State<HusbandryGuideScreen> createState() => _PreviewState();
}

class _PreviewState extends State<HusbandryGuideScreen> {
  final _messenger = GlobalKey<ScaffoldMessengerState>();
  bool _leaving = false;
  SpeciesGuide? _guide;
  SpeciesGuideRepository? _repository;
  CancelToken? _request;
  int? _speciesId;
  bool _started = false, _loading = false, _failed = false, _picking = false;
  bool get _service => widget.serviceMode;
  List<(String, String)> get _sections => _service
      ? [for (final s in _guide?.sections ?? <GuideCard>[]) (s.title, s.body)]
      : _previewSections;
  String get _name => _service ? (_guide?.name ?? '종을 선택해 주세요') : '레오파드 게코';
  String get _meta {
    if (!_service) return '관리자 작성 · 2026.10.02 수정';
    final dates = [
      for (final s in _guide?.sections ?? <GuideCard>[]) s.updatedAt,
    ]..sort();
    return dates.isEmpty
        ? '종을 선택하면 가이드를 볼 수 있어요'
        : '${dates.last.replaceAll('-', '.')} 수정';
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_service || _started) return;
    _started = true;
    _repository = widget.repository ?? AppApiScope.guideOf(context);
    _speciesId = widget.speciesId;
    if (_speciesId != null) _load();
  }

  Future<void> _load() async {
    _request?.cancel();
    final token = CancelToken();
    _request = token;
    final id = _speciesId;
    if (id == null) return;
    setState(() {
      _loading = true;
      _failed = false;
      _guide = null;
    });
    try {
      final repo = _repository;
      if (repo == null) throw StateError('API configuration required.');
      final guide = await repo.load(id, cancelToken: token);
      if (!mounted || token.isCancelled) return;
      setState(() {
        _guide = guide;
        _loading = false;
      });
    } catch (_) {
      if (!mounted || token.isCancelled) return;
      setState(() {
        _failed = true;
        _loading = false;
      });
    }
  }

  Future<void> _pickSpecies() async {
    if (_picking) return;
    final repo = AppApiScope.speciesOf(context);
    if (repo == null) return;
    _picking = true;
    try {
      final selected = await showServiceSpeciesPicker(
        context: context,
        repository: repo,
      );
      if (!mounted || selected == null) return;
      if (selected.serverId == null) {
        _messenger.currentState?.showSnackBar(
          const SnackBar(content: Text('직접 입력한 종의 서버 가이드는 아직 없어요.')),
        );
        return;
      }
      _speciesId = selected.serverId;
      await _load();
    } finally {
      _picking = false;
    }
  }

  @override
  void dispose() {
    _request?.cancel();
    super.dispose();
  }

  static const _previewSections = [
    ('습성', '야행성이며 온순해요. 꼬리에 영양을 저장해서 꼬리가 통통하면 건강한 편이에요.'),
    ('먹이', '성체는 4일마다 귀뚜라미·밀웜 4~6마리. 칼슘 더스팅을 함께 해 주세요.'),
    ('환경', '핫존 30–32°C, 쿨존 24–27°C, 습도 30–40%. 탈피 때는 습식 은신처를 넣어 주세요.'),
    ('건강', '거식이 길어지거나 꼬리가 가늘어지면 특수동물 병원 진료를 권해요.'),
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
            child: Text(
              '사육 가이드',
              textAlign: TextAlign.center,
              style: _text(14),
            ),
          ),
        ),
        const SizedBox(width: 44),
      ],
    ),
  );
  @override
  Widget build(BuildContext context) {
    if (!_service && !kDebugMode) return const LoginScreen();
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
                                Semantics(
                                  button: _service,
                                  label: _service ? '가이드를 볼 종 선택' : null,
                                  child: GestureDetector(
                                    key: const ValueKey('guide_species_select'),
                                    behavior: HitTestBehavior.opaque,
                                    onTap: _service ? _pickSpecies : null,
                                    child: Row(
                                      children: [
                                        SizedBox.square(
                                          key: const ValueKey('avatar'),
                                          dimension: 52,
                                          child: DecoratedBox(
                                            decoration: BoxDecoration(
                                              color: const Color(0xFF2F6B57),
                                              borderRadius:
                                                  BorderRadius.circular(999),
                                            ),
                                            child: Center(
                                              child: Text(
                                                _service
                                                    ? (_guide == null
                                                          ? '?'
                                                          : _name
                                                                .characters
                                                                .first)
                                                    : '레',
                                                style: _text(
                                                  14,
                                                  Colors.white,
                                                ).copyWith(height: 18 / 14),
                                              ),
                                            ),
                                          ),
                                        ),
                                        const SizedBox(width: 12),
                                        Expanded(
                                          child: Column(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            children: [
                                              Text(
                                                _name,
                                                style: _text(
                                                  13,
                                                ).copyWith(letterSpacing: -0.1),
                                              ),
                                              Text(
                                                _meta,
                                                style: _text(
                                                  11,
                                                  const Color(0xFF736E65),
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                                if (_service && _loading)
                                  const Padding(
                                    padding: EdgeInsets.all(24),
                                    child: Center(
                                      child: CircularProgressIndicator(
                                        key: ValueKey('guide_loading'),
                                      ),
                                    ),
                                  ),
                                if (_service && _failed)
                                  Column(
                                    children: [
                                      const Text(
                                        '가이드를 불러오지 못했어요.',
                                        key: ValueKey('guide_error'),
                                      ),
                                      TextButton(
                                        key: const ValueKey('guide_retry'),
                                        onPressed: _load,
                                        child: const Text('다시 시도'),
                                      ),
                                    ],
                                  ),
                                if (_service &&
                                    !_loading &&
                                    !_failed &&
                                    _guide != null &&
                                    _sections.isEmpty)
                                  const Padding(
                                    padding: EdgeInsets.all(24),
                                    child: Text(
                                      '아직 작성된 가이드가 없어요.',
                                      key: ValueKey('guide_empty'),
                                    ),
                                  ),
                                for (var i = 0; i < _sections.length; i++) ...[
                                  const SizedBox(height: 18),
                                  AppGlassSurface(
                                    key: ValueKey('guide_$i'),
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
                                      crossAxisAlignment:
                                          CrossAxisAlignment.stretch,
                                      children: [
                                        Semantics(
                                          header: true,
                                          child: Text(
                                            _sections[i].$1,
                                            style: _text(
                                              13,
                                            ).copyWith(letterSpacing: -0.1),
                                          ),
                                        ),
                                        const SizedBox(height: 6),
                                        Text(
                                          _sections[i].$2,
                                          style: _text(
                                            13,
                                            const Color(0xFF6B675E),
                                          ).copyWith(letterSpacing: -0.1),
                                        ),
                                      ],
                                    ),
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
}
