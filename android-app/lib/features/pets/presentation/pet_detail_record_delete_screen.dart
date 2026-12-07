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
      height: (size == 11 ? 14 : 19) / size,
      color: color,
    );

/// Figma 05-b: only the armed row changes. No record is removed.
class PetDetailRecordDeleteScreen extends StatefulWidget {
  const PetDetailRecordDeleteScreen.preview({super.key});
  @override
  State<PetDetailRecordDeleteScreen> createState() => _PreviewState();
}

class _PreviewState extends State<PetDetailRecordDeleteScreen> {
  int? _armed = 1;
  static const _records = [
    ('체중', '53.4g · +1.4g', '10.20', 'record_weight'),
    ('급여', '귀뚜라미 5마리', '10.16', 'pet_detail_record_delete_feed'),
    ('체중', '52.0g · +0.5g', '10.13', 'record_weight'),
  ];
  void _confirm(BuildContext context, int index) {
    if (_armed != index) return;
    setState(() => _armed = null);
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        const SnackBar(content: Text('UI 미리보기입니다. 실제 기록은 삭제되지 않았습니다.')),
      );
  }

  Widget _recordsCard(BuildContext context) => AppGlassSurface(
    key: const ValueKey('record_delete_card'),
    borderRadius: BorderRadius.circular(22),
    gradient: AppColors.glassSoftGradient,
    padding: const EdgeInsets.fromLTRB(16, 4, 10, 4),
    boxShadow: const [
      BoxShadow(
        color: Color(0x143D3329),
        offset: Offset(0, 12),
        blurRadius: 32,
      ),
    ],
    child: Column(
      children: [
        for (var i = 0; i < _records.length; i++) ...[
          if (i > 0) const Divider(height: 1, color: Color(0xFFE6E1D6)),
          Row(
            children: [
              Expanded(
                child: InkWell(
                  key: ValueKey('record_delete_row_$i'),
                  onTap: () => setState(() => _armed = _armed == i ? null : i),
                  child: AppRecordRow(
                    title: _records[i].$1,
                    meta: _records[i].$2,
                    trailing: _records[i].$3,
                    icon: SvgPicture.asset(
                      'assets/icons/${_records[i].$4}.svg',
                      width: 16,
                      height: 16,
                    ),
                    titleStyle: _text(13),
                    metaStyle: _text(11),
                    trailingStyle: _text(12, color: const Color(0xFF736E65)),
                  ),
                ),
              ),
              if (_armed == i)
                TextButton(
                  key: ValueKey('record_delete_confirm_$i'),
                  onPressed: () => _confirm(context, i),
                  style: TextButton.styleFrom(
                    minimumSize: const Size(44, 44),
                    padding: EdgeInsets.zero,
                  ),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 5,
                    ),
                    decoration: BoxDecoration(
                      color: const Color(0xFFF3E2C2),
                      border: Border.all(color: const Color(0xFFE6E1D6)),
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: Text(
                      '삭제',
                      style: _text(11, color: const Color(0xFFB23B30)),
                    ),
                  ),
                )
              else
                IconButton(
                  key: ValueKey('record_delete_arm_$i'),
                  tooltip: '${_records[i].$3} ${_records[i].$1} 기록 삭제 선택',
                  onPressed: () => setState(() => _armed = i),
                  constraints: const BoxConstraints(
                    minWidth: 44,
                    minHeight: 44,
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
      ],
    ),
  );

  @override
  Widget build(BuildContext context) {
    if (!kDebugMode) return const LoginScreen();
    return PopScope(
      canPop: _armed == null,
      onPopInvokedWithResult: (didPop, result) {
        if (!didPop && mounted) setState(() => _armed = null);
      },
      child: Builder(
        builder: (c) => PetDetailMainScreen.preview(
          subtitle: '레오파드 게코 · 탠저린 · 수컷 · 생후 1년 7개월',
          speechOpacity: 1,
          backgroundAsset:
              'assets/images/pet_detail_record_delete_background.png',
          photoAsset: 'assets/icons/pet_detail_record_delete_photo.svg',
          recentOverride: Builder(builder: _recordsCard),
        ),
      ),
    );
  }
}
