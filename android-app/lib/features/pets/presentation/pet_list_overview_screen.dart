import '../../../core/debug_preview/ui_preview_navigation.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import '../../../core/design_system/design_system.dart';
import '../../../core/design_system/widgets/app_glass_surface.dart';
import '../../auth/presentation/login_screen.dart';
import 'pet_list_loading_screen.dart';
import '../domain/animal_summary.dart';

TextStyle _text(double size, {Color color = const Color(0xFF2B2A26)}) =>
    TextStyle(
      fontFamily: 'Jua',
      fontSize: size,
      height: (size == 11 ? 14 : 19) / size,
      color: color,
    );

class PetListOverviewScreen extends StatelessWidget {
  const PetListOverviewScreen.preview({super.key})
    : animals = null,
      selectedId = null,
      onSelect = null;
  const PetListOverviewScreen.service({
    required this.animals,
    required this.selectedId,
    required this.onSelect,
    super.key,
  });
  final List<AnimalSummary>? animals;
  final int? selectedId;
  final ValueChanged<int>? onSelect;
  static const _pets = [
    ('욱이', '레오파드 게코 · 탠저린', '53.4g', ['오늘 급여']),
    ('치토', '비어디드 드래곤 · 하이포', '412g', ['D-1', '체중 12% 감소']),
    ('레오', '크레스티드 게코 · 할리퀸', '38.2g', ['2일 지남']),
    ('세라', '볼 파이톤 · 바나나', '1,240g', ['D-6']),
    ('토토', '육지거북 · 헤르만', '860g', ['휴면 중']),
    ('루비', '콘스네이크 · 아멜', '—', ['기록 없음']),
    ('하루', '펫테일 게코', '46.0g', ['D-2']),
  ];
  Widget _badge(String text) {
    final danger = text == '2일 지남' || text == '체중 12% 감소';
    final success = text.startsWith('D-');
    final warning = text == '오늘 급여';
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: danger
            ? const Color(0xFFFBE3DF)
            : success
            ? const Color(0xFFE4EEDF)
            : warning
            ? const Color(0xFFFBEBD3)
            : const Color(0xFFF3EFE6),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        text,
        style: _text(
          11,
          color: danger
              ? const Color(0xFFB23B30)
              : success
              ? const Color(0xFF336B41)
              : warning
              ? const Color(0xFF96570C)
              : const Color(0xFF736E65),
        ),
      ),
    );
  }

  Widget _card(BuildContext context, int i) {
    final animal = animals?[i];
    final pet = animal == null
        ? _pets[i]
        : (
            animal.name,
            animal.description,
            '—',
            [
              animal.feed.label,
              if (animal.alertCount > 0) '열린 경고 ${animal.alertCount}개',
            ],
          );
    final info = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Wrap(
          spacing: 6,
          runSpacing: 2,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            Text(pet.$1, style: _text(13)),
            Text(pet.$2, style: _text(11, color: const Color(0xFF736E65))),
          ],
        ),
        const SizedBox(height: 4),
        Wrap(spacing: 4, runSpacing: 4, children: pet.$4.map(_badge).toList()),
      ],
    );
    final weight = Column(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        Text(pet.$3, style: _text(13)),
        Text(
          animal == null ? '최근 체중' : '체중 조회 전',
          style: _text(11, color: const Color(0xFF736E65)),
        ),
      ],
    );
    return Padding(
      padding: EdgeInsets.only(bottom: i == (animals?.length ?? 7) - 1 ? 0 : 8),
      child: Semantics(
        button: true,
        selected: animal != null && animal.id == selectedId,
        label:
            '${pet.$1}, ${pet.$2}, ${pet.$4.join(', ')}${animal == null ? ', ${pet.$3}, 예시' : ''}',
        child: InkWell(
          key: ValueKey(
            animal == null ? 'pet_overview_$i' : 'animal_${animal.id}',
          ),
          borderRadius: BorderRadius.circular(22),
          onTap: animal != null
              ? () => onSelect?.call(animal.id)
              : () => openUiPreviewOr(
                  context,
                  '05',
                  () => ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('개체 상세 연결은 준비 중입니다. 실제 개체 정보는 조회하지 않았습니다.'),
                    ),
                  ),
                ),
          child: AppGlassSurface(
            borderColor: animal != null && animal.id == selectedId
                ? const Color(0xFF2F6B57)
                : Colors.white,
            borderRadius: BorderRadius.circular(22),
            gradient: AppColors.glassSoftGradient,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            boxShadow: const [
              BoxShadow(
                color: Color(0x143D3329),
                offset: Offset(0, 12),
                blurRadius: 32,
              ),
            ],
            child: LayoutBuilder(
              builder: (c, b) {
                final avatar = Container(
                  width: 48,
                  height: 48,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color:
                        (animal == null
                            ? i == 4
                            : animal.feed.status == AnimalFeedStatus.cooling)
                        ? const Color(0xFF736E65)
                        : const Color(0xFF2F6B57),
                    shape: BoxShape.circle,
                    border: Border.all(color: const Color(0xE6FFFFFF)),
                  ),
                  child: Text(
                    pet.$1.characters.first,
                    style: _text(13, color: Colors.white),
                  ),
                );
                if (b.maxWidth < 280 ||
                    MediaQuery.textScalerOf(context).scale(13) > 18) {
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          avatar,
                          const SizedBox(width: 12),
                          Expanded(child: info),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Align(alignment: Alignment.centerRight, child: weight),
                    ],
                  );
                }
                return Row(
                  children: [
                    avatar,
                    const SizedBox(width: 12),
                    Expanded(child: info),
                    const SizedBox(width: 8),
                    weight,
                  ],
                );
              },
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (animals != null) {
      return PetListLoadingScreen.service(
        count: animals!.length,
        content: Builder(
          builder: (inner) => Column(
            children: [
              for (var i = 0; i < animals!.length; i++) _card(inner, i),
            ],
          ),
        ),
      );
    }
    if (!kDebugMode) return const LoginScreen();
    return PetListLoadingScreen.contentPreview(
      content: Builder(
        builder: (inner) =>
            Column(children: [for (var i = 0; i < 7; i++) _card(inner, i)]),
      ),
    );
  }
}
