import '../../../core/debug_preview/ui_preview_navigation.dart';
import 'dart:math' as math;
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_svg/flutter_svg.dart';
import '../../../core/design_system/design_system.dart';
import '../../../core/design_system/widgets/app_glass_surface.dart';
import '../../auth/presentation/login_screen.dart';
import 'feeding_dial_screen.dart';
import 'widgets/dial_asset_shadow.dart';

TextStyle _text(double size, {double? height}) => TextStyle(
  fontFamily: 'Jua',
  fontSize: size,
  height:
      height ??
      (size == 11
              ? 14
              : size == 19
              ? 26
              : size == 28
              ? 32
              : 19) /
          size,
  color: const Color(0xFF2B2A26),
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
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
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
            style: _text(12).copyWith(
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

class CareDialMainScreen extends StatelessWidget {
  const CareDialMainScreen.preview({super.key});
  void _notice(BuildContext c) => ScaffoldMessenger.of(c)
    ..hideCurrentSnackBar()
    ..showSnackBar(
      const SnackBar(
        content: Text('별도 디자인 미리보기에서 확인할 수 있는 기능입니다. 실제 기록이나 알림은 변경되지 않았습니다.'),
      ),
    );
  Widget _glass(
    Widget child, {
    double radius = 999,
    EdgeInsets padding = EdgeInsets.zero,
  }) => AppGlassSurface(
    borderRadius: BorderRadius.circular(radius),
    gradient: AppColors.glassSoftGradient,
    padding: padding,
    child: child,
  );
  Widget _asset(String file, double width, double height, {String? shadow}) {
    final child = SvgPicture.asset(
      'assets/images/$file.svg',
      width: width,
      height: height,
      excludeFromSemantics: true,
    );
    return shadow == null
        ? child
        : DialAssetShadow(assetName: shadow, child: child);
  }

  Widget _dial() => LayoutBuilder(
    builder: (c, b) {
      final scale = math.min(1.0, (b.maxWidth + 8) / 350);
      return SizedBox(
        height: 350 * scale,
        child: OverflowBox(
          minWidth: 350,
          maxWidth: 350,
          minHeight: 350,
          maxHeight: 350,
          alignment: Alignment.topCenter,
          child: Transform.scale(
            scale: scale,
            alignment: Alignment.topCenter,
            child: SizedBox(
              width: 350,
              height: 350,
              child: Stack(
                clipBehavior: Clip.none,
                children: [
                  Positioned(
                    left: -19,
                    top: -1,
                    width: 388,
                    height: 388,
                    child: _asset(
                      'care_dial_main_3',
                      388,
                      388,
                      shadow: 'imgDialGlass',
                    ),
                  ),
                  Positioned(
                    left: 25,
                    top: 19,
                    width: 300,
                    height: 300,
                    child: Image.asset(
                      'assets/images/care_dial_main_ring.png',
                      width: 300,
                      height: 300,
                      excludeFromSemantics: true,
                    ),
                  ),
                  Positioned(
                    left: 59,
                    top: 67,
                    width: 232,
                    height: 232,
                    child: _asset(
                      'care_dial_main_5',
                      232,
                      232,
                      shadow: 'imgDialCore',
                    ),
                  ),
                  Positioned(
                    left: 88,
                    top: 85,
                    width: 174,
                    height: 168,
                    child: Center(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            '다음 급여까지',
                            textAlign: TextAlign.center,
                            style: _text(
                              15,
                            ).copyWith(color: const Color(0xFF736E65)),
                          ),
                          const SizedBox(height: 4),
                          Text.rich(
                            TextSpan(
                              children: [
                                TextSpan(text: '6', style: _text(28)),
                                TextSpan(text: ' 시간', style: _text(12)),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  Positioned(
                    left: 160,
                    top: 0,
                    width: 30,
                    child: Text(
                      '0',
                      textAlign: TextAlign.center,
                      style: _text(11),
                    ),
                  ),
                  Positioned(
                    right: -2,
                    top: 162,
                    width: 32,
                    child: Text('1일', style: _text(11)),
                  ),
                  Positioned(
                    left: -2,
                    top: 162,
                    width: 32,
                    child: Text('3일', style: _text(11)),
                  ),
                  Positioned(
                    left: 155,
                    top: 324,
                    width: 40,
                    child: Text(
                      '2일',
                      textAlign: TextAlign.center,
                      style: _text(11),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      );
    },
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
          fit: StackFit.expand,
          children: [
            Image.asset(
              'assets/images/schedule_inventory_background.png',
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
                      key: const ValueKey('care_main_scroll'),
                      clipBehavior: Clip.none,
                      padding: EdgeInsets.only(
                        top: math.max(
                          4,
                          62 - MediaQuery.paddingOf(context).top,
                        ),
                        bottom: 46,
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Row(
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
                                        label: '오늘',
                                        selected: true,
                                        optionKey: const ValueKey(
                                          'care_period_오늘',
                                        ),
                                        onPressed: () {},
                                      ),
                                      _periodOption(
                                        label: '주간',
                                        selected: false,
                                        optionKey: const ValueKey(
                                          'care_period_주간',
                                        ),
                                        onPressed: () => openUiPreviewOr(
                                          context,
                                          '07-1',
                                          () => _notice(context),
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                              const Spacer(),
                              IconButton(
                                tooltip: '케어 캘린더',
                                padding: EdgeInsets.zero,
                                constraints: const BoxConstraints(
                                  minWidth: 44,
                                  minHeight: 44,
                                ),
                                onPressed: () => openUiPreviewOr(
                                  context,
                                  '07-2',
                                  () => _notice(context),
                                ),
                                icon: _glass(
                                  SizedBox.square(
                                    dimension: 36,
                                    child: Center(
                                      child: _asset(
                                        'care_fed_imgIconCalendar',
                                        16,
                                        16,
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 12),
                          Text(
                            '오늘 욱이를\n돌봐줄 시간이에요',
                            style: _text(19).copyWith(letterSpacing: -.4),
                          ),
                          const SizedBox(height: 8),
                          Wrap(
                            spacing: 12,
                            runSpacing: 8,
                            children: [
                              for (final item in [
                                ('급여', 'care_fed_imgEllipse'),
                                ('탈피', 'care_fed_imgEllipse1'),
                                ('체중', 'care_fed_imgEllipse2'),
                              ])
                                Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    _asset(item.$2, 6, 6),
                                    const SizedBox(width: 5),
                                    Text(item.$1, style: _text(11)),
                                  ],
                                ),
                            ],
                          ),
                          const SizedBox(height: 27),
                          Semantics(
                            label: '다음 급여까지 6시간, 96시간 주기 디자인 예시',
                            image: true,
                            child: _dial(),
                          ),
                          const SizedBox(height: 31),
                          LayoutBuilder(
                            builder: (c, b) {
                              final items = [
                                for (final item in [
                                  ('마지막 급여', '3일 18시간 전'),
                                  ('먹이', '귀뚜라미 5'),
                                  ('주기', '96시간'),
                                ])
                                  _glass(
                                    Column(
                                      children: [
                                        Text(
                                          item.$1,
                                          style: _text(11),
                                          textAlign: TextAlign.center,
                                        ),
                                        Text(
                                          item.$2,
                                          style: _text(13),
                                          textAlign: TextAlign.center,
                                        ),
                                      ],
                                    ),
                                    radius: 12,
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 14,
                                      vertical: 8,
                                    ),
                                  ),
                              ];
                              return MediaQuery.textScalerOf(c).scale(13) > 18
                                  ? Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.stretch,
                                      children: [
                                        for (final item in items)
                                          Padding(
                                            padding: const EdgeInsets.only(
                                              bottom: 8,
                                            ),
                                            child: item,
                                          ),
                                      ],
                                    )
                                  : Row(
                                      children: [
                                        for (
                                          var i = 0;
                                          i < items.length;
                                          i++
                                        ) ...[
                                          if (i > 0) const SizedBox(width: 8),
                                          Expanded(child: items[i]),
                                        ],
                                      ],
                                    );
                            },
                          ),
                          const SizedBox(height: 20),
                          AppButton(
                            key: const ValueKey('care_main_record'),
                            label: '급여 기록하기',
                            backgroundColor: const Color(0xFF2F6B57),
                            textStyle: _text(14),
                            onPressed: () =>
                                showFeedingDialScreenPreview(context),
                          ),
                        ],
                      ),
                    ),
                  ),
                  AppBottomNavigation(
                    currentTab: AppTab.records,
                    onTabSelected: (tab) {
                      if (tab != AppTab.records) _notice(context);
                    },
                    labelStyle: _text(10),
                    labelMaxLines: 2,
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
