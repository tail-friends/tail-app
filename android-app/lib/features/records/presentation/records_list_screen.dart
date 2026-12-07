import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../../core/design_system/design_system.dart';
import '../../../core/design_system/widgets/app_glass_surface.dart';
import '../../auth/presentation/login_screen.dart';
import 'record_pet_picker_sheet.dart';
import 'record_sheet_controls.dart';

enum _RecordKind {
  all('전체'),
  feeding('급여'),
  shedding('탈피'),
  weight('체중'),
  memo('메모');

  const _RecordKind(this.label);
  final String label;
}

// Figma fixtures only: these labels are not API IDs or stored records.
const _examples = [
  (
    day: '오늘 · 10월 20일',
    kind: _RecordKind.weight,
    meta: '53.4g · +1.4g',
    time: '09:12',
  ),
  (
    day: '오늘 · 10월 20일',
    kind: _RecordKind.feeding,
    meta: '귀뚜라미 5마리 · 칼슘',
    time: '09:05',
  ),
  (
    day: '10월 17일',
    kind: _RecordKind.feeding,
    meta: '귀뚜라미 5마리 · 잘 받아먹음',
    time: '20:30',
  ),
  (
    day: '10월 13일',
    kind: _RecordKind.weight,
    meta: '52.0g · +1g',
    time: '10:00',
  ),
  (
    day: '10월 8일',
    kind: _RecordKind.shedding,
    meta: '완전 탈피 · 발가락 확인',
    time: '07:40',
  ),
  (day: '10월 8일', kind: _RecordKind.feeding, meta: '밀웜 4마리', time: '19:10'),
];

TextStyle _text(double size, {Color color = const Color(0xFF2B2A26)}) =>
    AppTypography.bodyRegular.copyWith(
      fontFamily: 'Jua',
      fontSize: size,
      height:
          (size == 11
              ? 14
              : size == 12
              ? 16
              : size == 13
              ? 19
              : 20) /
          size,
      color: color,
      letterSpacing: size == 13
          ? -0.1
          : size == 14
          ? -0.2
          : 0,
    );

class RecordsListScreen extends StatefulWidget {
  const RecordsListScreen({super.key}) : designPreview = false;
  const RecordsListScreen.preview({super.key}) : designPreview = true;
  final bool designPreview;
  @override
  State<RecordsListScreen> createState() => _RecordsListScreenState();
}

class _RecordsListScreenState extends State<RecordsListScreen> {
  _RecordKind _kind = _RecordKind.all;
  late RecordPetPickerChoice _pet;
  bool _picking = false;
  bool get _fixture => kDebugMode && widget.designPreview;
  @override
  void initState() {
    super.initState();
    _pet = _fixture
        ? RecordPetPickerChoice.ukki
        : RecordPetPickerChoice.allFriends;
  }

  Future<void> _pickPet() async {
    if (_picking || !mounted) return;
    if (!_fixture) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          const SnackBar(content: Text('친구 선택 기능은 아직 연결되지 않았습니다.')),
        );
      return;
    }
    _picking = true;
    try {
      final choice = await showRecordPetPickerPreviewSheet(
        context,
        initialSelection: _pet,
      );
      if (!mounted || choice == null) return;
      setState(() => _pet = choice);
    } finally {
      _picking = false;
    }
  }

  Widget _glass(Widget child, {EdgeInsets padding = EdgeInsets.zero}) =>
      AppGlassSurface(
        borderRadius: BorderRadius.circular(22),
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

  Widget _back() => RecordTouchTarget(
    key: const ValueKey('records_back'),
    label: '뒤로가기',
    alignment: Alignment.centerLeft,
    onTap: () => Navigator.maybePop(context),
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
  );

  Widget _petFilter() => RecordTouchTarget(
    key: const ValueKey('records_pet_filter'),
    label: '친구 선택, ${_pet.label}',
    onTap: _pickPet,
    child: AppGlassSurface(
      borderRadius: BorderRadius.circular(999),
      padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 8),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(_pet.label, style: _text(13)),
          const SizedBox(width: 4),
          SvgPicture.asset(
            'assets/icons/records_list_chevron_down.svg',
            width: 12,
            height: 12,
            excludeFromSemantics: true,
          ),
        ],
      ),
    ),
  );

  Widget _header() => LayoutBuilder(
    builder: (c, b) {
      final title = Text(
        '기록 전체',
        style: _text(14),
        textAlign: TextAlign.center,
      );
      if (MediaQuery.textScalerOf(c).scale(14) > 21) {
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                _back(),
                Expanded(child: title),
                const SizedBox(width: 44),
              ],
            ),
            Align(alignment: Alignment.centerRight, child: _petFilter()),
          ],
        );
      }
      return Row(
        children: [
          _back(),
          Expanded(child: title),
          _petFilter(),
        ],
      );
    },
  );

  Widget _filters() => Wrap(
    spacing: 8,
    runSpacing: 4,
    children: [
      for (final kind in _RecordKind.values)
        RecordTouchTarget(
          key: ValueKey('records_filter_${kind.name}'),
          label: kind.label,
          selected: _kind == kind,
          onTap: () => setState(() => _kind = kind),
          child: AppGlassSurface(
            borderRadius: BorderRadius.circular(999),
            gradient: _kind == kind
                ? const LinearGradient(colors: [Colors.white, Colors.white])
                : AppColors.glassStrongGradient,
            borderColor: _kind == kind ? const Color(0xE6E6E1D6) : Colors.white,
            boxShadow: _kind == kind ? RecordTypeTabs.selectedShadow : const [],
            padding: EdgeInsets.symmetric(
              horizontal: _kind == kind ? 13 : 15,
              vertical: 8,
            ),
            child: Text(
              kind.label,
              style: _text(
                12,
                color: _kind == kind
                    ? const Color(0xFF2B2A26)
                    : const Color(0xFF6B675E),
              ),
            ),
          ),
        ),
    ],
  );

  String _icon(_RecordKind kind) => switch (kind) {
    _RecordKind.weight => 'record_weight',
    _RecordKind.shedding => 'records_list_shed',
    _ => 'pet_detail_record_delete_feed',
  };

  Widget _record({
    required String title,
    required String meta,
    required String time,
    required _RecordKind kind,
  }) {
    void notice() => ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        const SnackBar(content: Text('기록 수정 기능은 이 미리보기에서 연결되지 않았습니다.')),
      );
    final icon = SvgPicture.asset(
      'assets/icons/${_icon(kind)}.svg',
      width: 16,
      height: 16,
      excludeFromSemantics: true,
    );
    // Preserve full copy at large text sizes instead of a one-line ellipsis.
    if (MediaQuery.textScalerOf(context).scale(13) > 18) {
      return Semantics(
        button: true,
        label: '$title, $meta, $time',
        child: InkWell(
          onTap: notice,
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 14),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                AppGlassSurface(
                  borderRadius: BorderRadius.circular(12),
                  child: SizedBox.square(
                    dimension: 34,
                    child: Center(child: icon),
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(title, style: _text(13)),
                      Text(
                        meta,
                        style: _text(11, color: const Color(0xFF6B675E)),
                      ),
                      Text(
                        time,
                        style: _text(12, color: const Color(0xFF736E65)),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    }
    return AppRecordRow(
      title: title,
      meta: meta,
      trailing: time,
      icon: icon,
      onTap: notice,
      titleStyle: _text(13),
      metaStyle: _text(11),
      trailingStyle: _text(12),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (!kDebugMode) return const LoginScreen();
    final records = _examples
        .where(
          (r) =>
              _fixture &&
              (_pet == RecordPetPickerChoice.ukki ||
                  _pet == RecordPetPickerChoice.allFriends) &&
              (_kind == _RecordKind.all || r.kind == _kind),
        )
        .toList();
    final days = records.map((r) => r.day).toSet();
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: const SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.dark,
      ),
      child: Scaffold(
        backgroundColor: const Color(0xFFFAF7F0),
        body: Stack(
          fit: StackFit.expand,
          children: [
            Image.asset(
              'assets/images/records_list_background.png',
              fit: BoxFit.cover,
              excludeFromSemantics: true,
            ),
            SafeArea(
              child: SingleChildScrollView(
                key: const ValueKey('records_scroll'),
                padding: EdgeInsets.fromLTRB(
                  24,
                  math.max(4, 58 - MediaQuery.paddingOf(context).top),
                  24,
                  34,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _header(),
                    const SizedBox(height: 11),
                    _filters(),
                    const SizedBox(height: 13),
                    if (records.isEmpty)
                      _glass(
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('아직 기록이 없어요', style: _text(14)),
                            const SizedBox(height: 8),
                            Text(
                              '선택한 조건에 맞는 기록이 없어요.',
                              style: _text(12, color: const Color(0xFF6B675E)),
                            ),
                          ],
                        ),
                        padding: const EdgeInsets.all(18),
                      ),
                    for (final day in days) ...[
                      Text(
                        day,
                        style: _text(
                          day == '오늘 · 10월 20일' ? 12 : 11,
                          color: const Color(0xFF6B675E),
                        ),
                      ),
                      const SizedBox(height: 18),
                      _glass(
                        Column(
                          children: [
                            for (final (index, record)
                                in records
                                    .where((r) => r.day == day)
                                    .indexed) ...[
                              if (index > 0)
                                const Divider(
                                  height: 1,
                                  color: Color(0xFFE6E1D6),
                                ),
                              _record(
                                title: record.kind.label,
                                meta: record.meta,
                                time: record.time,
                                kind: record.kind,
                              ),
                            ],
                          ],
                        ),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 17,
                          vertical: 5,
                        ),
                      ),
                      const SizedBox(height: 18),
                    ],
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
