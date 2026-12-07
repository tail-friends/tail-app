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
          (size == 11
              ? 14
              : size == 16
              ? 20
              : 19) /
          size,
      color: color,
    );

Widget _periodOption({
  required String label,
  required bool selected,
  required Key optionKey,
  required VoidCallback onPressed,
}) => Semantics(
  selected: selected,
  button: true,
  label: label,
  child: InkWell(
    key: optionKey,
    onTap: onPressed,
    borderRadius: BorderRadius.circular(999),
    child: ConstrainedBox(
      constraints: const BoxConstraints(minWidth: 44, minHeight: 44),
      child: Align(
        widthFactor: 1,
        heightFactor: 1,
        child: Container(
          margin: const EdgeInsets.symmetric(horizontal: 3),
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
          decoration: BoxDecoration(
            color: selected ? Colors.white : Colors.transparent,
            border: Border.all(
              color: selected ? const Color(0xE6E6E1D6) : Colors.transparent,
            ),
            borderRadius: BorderRadius.circular(999),
            boxShadow: selected
                ? const [
                    BoxShadow(
                      color: Color(0x193D2E1F),
                      offset: Offset(0, 2),
                      blurRadius: 8,
                    ),
                  ]
                : null,
          ),
          child: Text(
            label,
            style: _text(11).copyWith(
              color: selected
                  ? const Color(0xFF2B2A26)
                  : const Color(0xFF736E65),
            ),
          ),
        ),
      ),
    ),
  ),
);

class PetListWheelScreen extends StatefulWidget {
  const PetListWheelScreen.preview({super.key});
  @override
  State<PetListWheelScreen> createState() => _PreviewState();
}

class _PreviewState extends State<PetListWheelScreen> {
  static const _pets = [
    ('토토', '육지거북'),
    ('루비', '콘스네이크'),
    ('치토', '비어디드 드래곤'),
    ('욱이', '레오파드 게코'),
    ('레오', '크레스티드 게코'),
    ('세라', '볼 파이톤'),
    ('하루', '펫테일 게코'),
  ];
  static const _positions = [
    Offset(295.12, 118.06),
    Offset(237.27, 185.11),
    Offset(199.23, 265.09),
    Offset(106, 349),
    Offset(196.58, 440.6),
    Offset(231.98, 520.17),
    Offset(287.22, 585.49),
  ];
  int _selected = 3;
  double _drag = 0;
  void _notice([String message = '아직 연결되지 않은 디자인 미리보기 기능입니다.']) =>
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(message)));
  Widget _glass(
    Widget child, {
    double radius = 999,
    EdgeInsets padding = EdgeInsets.zero,
  }) => AppGlassSurface(
    borderRadius: BorderRadius.circular(radius),
    padding: padding,
    gradient: AppColors.glassStrongGradient,
    child: child,
  );
  Widget _avatar(String name, {bool selected = false, double size = 48}) =>
      Container(
        width: selected ? 60 : size,
        height: selected ? 44 : 38,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: selected ? const Color(0xEB2F6B57) : const Color(0x80FFFFFF),
          borderRadius: BorderRadius.circular(999),
          boxShadow: [
            BoxShadow(
              color: selected
                  ? const Color(0x592F6B57)
                  : const Color(0x1A3C3228),
              offset: Offset(0, selected ? 8 : 4),
              blurRadius: selected ? 20 : 12,
            ),
          ],
        ),
        child: Text(
          name.substring(0, 1),
          style: _text(
            16,
            color: selected
                ? Colors.white
                : name == '토토'
                ? const Color(0xFF8C877D)
                : const Color(0xFF2F6B57),
          ),
        ),
      );
  Widget _item(int index, bool selected) {
    final pet = _pets[index];
    return Semantics(
      selected: selected,
      button: true,
      label: '${pet.$1}, ${pet.$2}, 예시',
      child: InkWell(
        key: ValueKey('wheel_pet_$index'),
        onTap: () => setState(() => _selected = index),
        borderRadius: BorderRadius.circular(999),
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 44, minWidth: 44),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (selected)
                _glass(
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(pet.$1, style: _text(13)),
                      Text(
                        pet.$2,
                        style: _text(11, color: const Color(0xFF736E65)),
                      ),
                    ],
                  ),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 6,
                  ),
                )
              else
                Text(pet.$1, style: _text(11, color: const Color(0xFF6B675E))),
              const SizedBox(width: 10),
              _avatar(pet.$1, selected: selected),
            ],
          ),
        ),
      ),
    );
  }

  Widget _wheel() => LayoutBuilder(
    builder: (c, b) {
      if (MediaQuery.textScalerOf(context).scale(13) > 18) {
        return Column(
          children: [
            for (var index = 0; index < 7; index++)
              Semantics(
                selected: index == _selected,
                child: ListTile(
                  key: ValueKey('wheel_pet_$index'),
                  selected: index == _selected,
                  onTap: () => setState(() => _selected = index),
                  leading: CircleAvatar(
                    backgroundColor: const Color(0xFF2F6B57),
                    child: Text(
                      _pets[index].$1.substring(0, 1),
                      style: _text(16, color: Colors.white),
                    ),
                  ),
                  title: Text(_pets[index].$1, style: _text(13)),
                  subtitle: Text(_pets[index].$2, style: _text(11)),
                ),
              ),
          ],
        );
      }
      return SizedBox(
        height: 530,
        child: GestureDetector(
          key: const ValueKey('pet_wheel_drag'),
          behavior: HitTestBehavior.opaque,
          onVerticalDragUpdate: (d) {
            _drag += d.delta.dy;
            if (_drag.abs() > 32) {
              setState(
                () => _selected = (_selected + (_drag < 0 ? 1 : -1) + 7) % 7,
              );
              _drag = 0;
            }
          },
          onVerticalDragEnd: (_) => _drag = 0,
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              Positioned(
                left: 286 * b.maxWidth / 342,
                top: -36,
                width: 580,
                height: 580,
                child: SvgPicture.asset(
                  'assets/images/pet_list_wheel_arc.svg',
                  excludeFromSemantics: true,
                ),
              ),
              for (var slot = 0; slot < 7; slot++)
                Positioned(
                  left: (_positions[slot].dx - 24) * b.maxWidth / 342,
                  top: _positions[slot].dy - 118,
                  child: Opacity(
                    opacity: slot == 0 || slot == 6
                        ? 0.55
                        : slot == 1 || slot == 5
                        ? 0.75
                        : 1.0,
                    child: _item((slot + _selected - 3 + 7) % 7, slot == 3),
                  ),
                ),
            ],
          ),
        ),
      );
    },
  );
  Widget _header() => LayoutBuilder(
    builder: (c, b) {
      final title = Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('내 아이들', style: _text(13)),
          Text('함께하는 친구 7마리', style: _text(11, color: const Color(0xFF736E65))),
        ],
      );
      final controls = Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Stack(
            children: [
              Positioned.fill(
                top: 4,
                bottom: 4,
                child: AppGlassSurface(
                  borderRadius: BorderRadius.circular(999),
                  gradient: AppColors.glassSoftGradient,
                  child: const SizedBox(),
                ),
              ),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  _periodOption(
                    label: '목록',
                    selected: false,
                    optionKey: const ValueKey('wheel_mode_목록'),
                    onPressed: () => openUiPreviewOr(
                      context,
                      '06-0',
                      () => _notice('목록 보기는 별도 디자인 미리보기에서 확인해 주세요.'),
                    ),
                  ),
                  _periodOption(
                    label: '휠',
                    selected: true,
                    optionKey: const ValueKey('wheel_mode_휠'),
                    onPressed: () {},
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(width: 8),
          IconButton(
            tooltip: '개체 추가',
            padding: EdgeInsets.zero,
            constraints: const BoxConstraints(minWidth: 44, minHeight: 44),
            onPressed: () => openUiPreviewOr(context, '03', () => _notice()),
            icon: DecoratedBox(
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Color(0xF02F6B57), Color(0xA32F6B57)],
                ),
                borderRadius: BorderRadius.circular(999),
                border: Border.all(color: Colors.white),
              ),
              child: SizedBox.square(
                dimension: 36,
                child: Center(
                  child: SvgPicture.asset(
                    'assets/icons/pet_list_loading_plus.svg',
                    width: 16,
                    height: 16,
                  ),
                ),
              ),
            ),
          ),
        ],
      );
      return b.maxWidth < 310 || MediaQuery.textScalerOf(c).scale(13) > 18
          ? Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                title,
                Align(alignment: Alignment.centerRight, child: controls),
              ],
            )
          : Row(
              children: [
                Expanded(child: title),
                controls,
              ],
            );
    },
  );
  Widget _selectedCard() {
    final pet = _pets[_selected];
    return InkWell(
      key: const ValueKey('wheel_selected_card'),
      onTap: () =>
          openUiPreviewOr(context, '05', () => _notice('개체 상세 연결은 준비 중입니다.')),
      borderRadius: BorderRadius.circular(24),
      child: AppGlassSurface(
        borderRadius: BorderRadius.circular(24),
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
        child: Row(
          children: [
            Container(
              width: 52,
              height: 52,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: const Color(0xFF2F6B57),
                borderRadius: BorderRadius.circular(18),
              ),
              child: Text(
                pet.$1.substring(0, 1),
                style: _text(14, color: Colors.white),
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    pet.$1,
                    key: const ValueKey('wheel_selected_name'),
                    style: _text(13),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    _selected == 3
                        ? '급여 오늘 · 탈피 12일 전 · 52g'
                        : '${pet.$2} · 디자인 예시',
                    style: _text(11),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            Container(
              width: 34,
              height: 34,
              decoration: const BoxDecoration(
                color: Color(0xFF2F6B57),
                shape: BoxShape.circle,
              ),
              child: Center(
                child: SvgPicture.asset(
                  'assets/icons/pet_list_wheel_chevron.svg',
                  width: 16,
                  height: 16,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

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
          fit: StackFit.expand,
          children: [
            Image.asset(
              'assets/images/photo_theme_background.png',
              fit: BoxFit.cover,
              excludeFromSemantics: true,
            ),
            SafeArea(
              minimum: const EdgeInsets.fromLTRB(24, 0, 24, 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Expanded(
                    child: SingleChildScrollView(
                      key: const ValueKey('wheel_scroll'),
                      clipBehavior: Clip.none,
                      padding: EdgeInsets.only(
                        top: math.max(
                          4,
                          62 - MediaQuery.paddingOf(context).top,
                        ),
                        bottom: 32,
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          _header(),
                          const SizedBox(height: 12),
                          _wheel(),
                          _selectedCard(),
                        ],
                      ),
                    ),
                  ),
                  AppBottomNavigation(
                    currentTab: AppTab.pets,
                    labelStyle: _text(10),
                    labelMaxLines: 2,
                    selectedLabelColor: const Color(0xFF2B2A26),
                    unselectedLabelColor: const Color(0xFF6B675E),
                    iconAssets: const {
                      AppTab.habitat:
                          'assets/icons/pet_list_loading_nav_home.svg',
                      AppTab.records:
                          'assets/icons/home_first_visit_nav_record.svg',
                      AppTab.pets: 'assets/icons/pet_list_loading_nav_pets.svg',
                      AppTab.profile:
                          'assets/icons/home_first_visit_nav_profile.svg',
                    },
                    onTabSelected: (tab) {
                      if (tab != AppTab.pets) _notice();
                    },
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
