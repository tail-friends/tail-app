import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import '../../../core/design_system/design_system.dart';
import '../../../core/design_system/widgets/app_glass_surface.dart';
import '../../auth/presentation/login_screen.dart';
import 'pet_detail_empty_screen.dart';
import '../../../core/debug_preview/ui_preview_navigation.dart';

TextStyle _text(double size) => TextStyle(
  fontFamily: 'Jua',
  fontSize: size,
  height: (size == 11 ? 14 : 19) / size,
  color: const Color(0xFF2B2A26),
);

class PetDetailFeedingRefusalScreen extends StatefulWidget {
  const PetDetailFeedingRefusalScreen.preview({super.key}) : expanded = false;

  /// Figma 05-a: same local form, initially not refused. No persistence.
  const PetDetailFeedingRefusalScreen.feedingExpandedPreview({super.key})
    : expanded = true;
  final bool expanded;
  @override
  State<PetDetailFeedingRefusalScreen> createState() => _PreviewState();
}

class _PreviewState extends State<PetDetailFeedingRefusalScreen> {
  late bool _refused;
  bool _formOpen = true, _picking = false;
  int _quantity = 5;
  String _food = '귀뚜라미';
  DateTime _date = DateTime(2026, 10, 20);
  final _memo = TextEditingController();
  @override
  void initState() {
    super.initState();
    _refused = !widget.expanded;
  }

  @override
  void dispose() {
    _memo.dispose();
    super.dispose();
  }

  void _notice(BuildContext c, String message) {
    ScaffoldMessenger.of(c)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _pickDate(BuildContext c) async {
    if (_picking) return;
    _picking = true;
    FocusScope.of(c).unfocus();
    try {
      final value = await showDatePicker(
        context: c,
        initialDate: _date,
        firstDate: DateTime(1900),
        lastDate: DateTime(2100, 12, 31),
      );
      if (mounted && value != null) setState(() => _date = value);
    } finally {
      _picking = false;
    }
  }

  Widget _glass(
    Widget child, {
    EdgeInsets padding = const EdgeInsets.all(16),
  }) => AppGlassSurface(
    borderRadius: BorderRadius.circular(22),
    gradient: widget.expanded
        ? AppColors.glassSoftGradient
        : AppColors.glassStrongGradient,
    padding: padding,
    child: child,
  );
  Widget _form(BuildContext c) => AppGlassSurface(
    borderRadius: BorderRadius.circular(22),
    padding: const EdgeInsets.all(16),
    gradient: widget.expanded
        ? const LinearGradient(colors: [Colors.white, Colors.white])
        : AppColors.glassStrongGradient,
    borderColor: widget.expanded ? const Color(0xE6E6E1D6) : Colors.white,
    boxShadow: widget.expanded
        ? const [
            BoxShadow(
              color: Color(0x1F3D2E1F),
              offset: Offset(0, 4),
              blurRadius: 7,
            ),
          ]
        : const [],
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Wrap(
          alignment: WrapAlignment.spaceBetween,
          spacing: 12,
          runSpacing: 4,
          children: [
            Text('급여 기록', style: _text(13)),
            Text('직전 기록으로 채웠어요', style: _text(11)),
          ],
        ),
        const SizedBox(height: 14),
        InkWell(
          key: const ValueKey('detail_feeding_date'),
          onTap: () => _pickDate(c),
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 44),
            child: Row(
              children: [
                Expanded(child: Text('날짜', style: _text(13))),
                Flexible(
                  child: Text(
                    _date == DateTime(2026, 10, 20)
                        ? '오늘 · 10월 20일'
                        : '${_date.year}.${_date.month.toString().padLeft(2, '0')}.${_date.day.toString().padLeft(2, '0')}',
                    style: _text(13),
                  ),
                ),
                SvgPicture.asset(
                  'assets/icons/home_metric_chevron_right.svg',
                  width: 14,
                  height: 14,
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 8),
        Opacity(
          opacity: _refused ? 0.4 : 1.0,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text('먹이 종류', style: _text(11)),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 4,
                children: [
                  for (final food in ['귀뚜라미', '밀웜', '듀비아'])
                    Semantics(
                      selected: _food == food,
                      enabled: !_refused,
                      child: TextButton(
                        key: ValueKey('detail_food_$food'),
                        onPressed: _refused
                            ? null
                            : () => setState(() => _food = food),
                        style: TextButton.styleFrom(
                          backgroundColor: _food == food ? Colors.white : null,
                          side: BorderSide(
                            color: _food == food
                                ? const Color(0xFFE6E1D6)
                                : Colors.white,
                          ),
                          shape: const StadiumBorder(),
                          minimumSize: const Size(44, 44),
                        ),
                        child: Text(food, style: _text(12)),
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 8),
              Wrap(
                alignment: WrapAlignment.spaceBetween,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  Text('개수', style: _text(13)),
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IconButton(
                        key: const ValueKey('detail_quantity_minus'),
                        tooltip: '수량 감소',
                        onPressed: _refused
                            ? null
                            : () => setState(
                                () => _quantity = _quantity > 0
                                    ? _quantity - 1
                                    : 0,
                              ),
                        icon: _quantityIcon('−'),
                      ),
                      Text('${_refused ? 0 : _quantity}마리', style: _text(13)),
                      IconButton(
                        key: const ValueKey('detail_quantity_plus'),
                        tooltip: '수량 증가',
                        onPressed: _refused
                            ? null
                            : () => setState(() => _quantity++),
                        icon: _quantityIcon('+'),
                      ),
                    ],
                  ),
                ],
              ),
            ],
          ),
        ),
        Semantics(
          checked: _refused,
          label: '안 먹음',
          child: InkWell(
            key: const ValueKey('detail_refused'),
            onTap: () => setState(() => _refused = !_refused),
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 44),
              child: Row(
                children: [
                  _refused
                      ? SvgPicture.asset(
                          'assets/icons/pet_detail_refusal_check.svg',
                          width: 18,
                          height: 18,
                        )
                      : widget.expanded
                      ? SvgPicture.asset(
                          'assets/icons/pet_detail_feeding_unchecked.svg',
                          width: 18,
                          height: 18,
                        )
                      : const SizedBox.square(
                          dimension: 18,
                          child: DecoratedBox(
                            decoration: BoxDecoration(
                              border: Border.fromBorderSide(
                                BorderSide(color: Color(0xFF6B675E)),
                              ),
                            ),
                          ),
                        ),
                  const SizedBox(width: 8),
                  Text('안 먹음', style: _text(13)),
                ],
              ),
            ),
          ),
        ),
        if (!widget.expanded || _refused)
          Text('안 먹음으로 저장하면 개수는 0이 되고 다음 급여일 계산에서 빠져요', style: _text(11)),
        const SizedBox(height: 14),
        AppGlassSurface(
          borderRadius: BorderRadius.circular(12),
          child: TextField(
            key: const ValueKey('detail_feeding_memo'),
            controller: _memo,
            style: _text(11),
            maxLines: null,
            decoration: const InputDecoration(
              hintText: '메모 (선택)',
              contentPadding: EdgeInsets.symmetric(
                horizontal: 14,
                vertical: 13,
              ),
              border: InputBorder.none,
            ),
          ),
        ),
        const SizedBox(height: 14),
        Row(
          children: [
            Expanded(
              child: AppButton(
                key: const ValueKey('detail_feeding_cancel'),
                label: '취소',
                textStyle: _text(14),
                variant: AppButtonVariant.secondary,
                minHeight: 48,
                onPressed: () => setState(() => _formOpen = false),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: AppButton(
                key: const ValueKey('detail_feeding_save'),
                label: '저장',
                textStyle: _text(14),
                backgroundColor: const Color(0xFF2F6B57),
                minHeight: 48,
                onPressed: () =>
                    _notice(c, 'UI 미리보기입니다. 실제 급여 기록이나 건강 알림은 저장되지 않았습니다.'),
              ),
            ),
          ],
        ),
      ],
    ),
  );
  Widget _quantityIcon(String label) => widget.expanded
      ? AppGlassSurface(
          borderRadius: BorderRadius.circular(999),
          child: SizedBox.square(
            dimension: 28,
            child: Center(child: Text(label, style: _text(13))),
          ),
        )
      : Text(label, style: _text(13));

  Widget _chart() => _glass(
    Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Wrap(
          alignment: WrapAlignment.spaceBetween,
          spacing: 12,
          children: [
            Text('체중 변화', style: _text(13)),
            Text('최근 53.4g (+1.4g)', style: _text(11)),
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
                    'assets/images/pet_detail_refusal_graph_0.svg',
                    fit: BoxFit.fill,
                  ),
                ),
                Positioned(
                  left: 0,
                  right: 0,
                  top: 103.5,
                  height: 1,
                  child: SvgPicture.asset(
                    'assets/images/pet_detail_refusal_graph_1.svg',
                    fit: BoxFit.fill,
                  ),
                ),
                Positioned(
                  left: b.maxWidth * .0168,
                  right: b.maxWidth * .0168,
                  top: 12.6,
                  height: 85.9,
                  child: SvgPicture.asset(
                    'assets/images/pet_detail_refusal_graph_2.svg',
                    fit: BoxFit.fill,
                  ),
                ),
                Positioned(
                  right: b.maxWidth * .0048,
                  top: 17.5,
                  width: b.maxWidth * .0291,
                  height: 9,
                  child: SvgPicture.asset(
                    'assets/images/pet_detail_refusal_graph_3.svg',
                    fit: BoxFit.fill,
                  ),
                ),
                Positioned(
                  right: -b.maxWidth * .0065,
                  top: 13.5,
                  width: b.maxWidth * .053,
                  height: 17,
                  child: SvgPicture.asset(
                    'assets/images/pet_detail_refusal_graph_4.svg',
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
            Text('최대 53.4g · 10월 20일', style: _text(11)),
          ],
        ),
      ],
    ),
    padding: const EdgeInsets.all(18),
  );
  Widget _recent(BuildContext inner) => _glass(
    Column(
      children: [
        for (final item in [
          ('체중', '53.4g · +1.4g', '10.20', 'weight'),
          ('급여', '귀뚜라미 5마리', '10.16', 'feed'),
          ('체중', '52.0g · +0.5g', '10.13', 'weight'),
        ])
          Column(
            children: [
              if (widget.expanded && item.$3 != '10.20')
                const Divider(height: 1, color: Color(0xFFE6E1D6)),
              Row(
                children: [
                  Expanded(
                    child: AppRecordRow(
                      title: item.$1,
                      meta: item.$2,
                      trailing: item.$3,
                      icon: SvgPicture.asset(
                        widget.expanded && item.$4 == 'feed'
                            ? 'assets/icons/pet_detail_feeding_recent_feed.svg'
                            : 'assets/icons/pet_detail_empty_${item.$4}.svg',
                        width: 16,
                        height: 16,
                      ),
                      titleStyle: _text(13),
                      metaStyle: _text(11),
                      trailingStyle: _text(11),
                    ),
                  ),
                  if (widget.expanded)
                    IconButton(
                      tooltip: '${item.$3} ${item.$1} 기록 삭제 미리보기',
                      onPressed: () => openUiPreviewOr(
                        inner,
                        '05-b',
                        () => _notice(inner, '기록 삭제 기능은 아직 연결되지 않았습니다.'),
                      ),
                      icon: SvgPicture.asset(
                        'assets/icons/pet_detail_main_remove.svg',
                        width: 10,
                        height: 10,
                      ),
                    ),
                ],
              ),
            ],
          ),
      ],
    ),
  );
  @override
  Widget build(BuildContext context) {
    if (!kDebugMode) return const LoginScreen();
    return Builder(
      builder: (c) => PetDetailEmptyScreen.recordDesignPreview(
        photoAsset: widget.expanded
            ? 'assets/icons/pet_detail_feeding_photo.svg'
            : null,
        feedAsset: widget.expanded
            ? 'assets/icons/pet_detail_feeding_active_feed.svg'
            : null,
        backgroundAsset: widget.expanded
            ? 'assets/images/pet_detail_feeding_expanded_background.png'
            : null,
        subtitle: widget.expanded ? '레오파드 게코 · 탠저린 · 수컷 · 생후 1년 7개월' : null,
        recordForm: Builder(
          builder: (inner) => _formOpen
              ? _form(inner)
              : TextButton(
                  key: const ValueKey('detail_feeding_reopen'),
                  onPressed: () => setState(() => _formOpen = true),
                  child: const Text('급여 기록 다시 열기 · 미리보기'),
                ),
        ),
        chart: _chart(),
        recent: Builder(builder: _recent),
      ),
    );
  }
}
