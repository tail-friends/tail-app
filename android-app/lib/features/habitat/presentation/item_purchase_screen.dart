import 'dart:math' as math;
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import 'package:flutter_svg/flutter_svg.dart';
import '../../../core/design_system/design_system.dart';
import '../../../core/design_system/widgets/app_glass_surface.dart';
import '../../auth/presentation/login_screen.dart';
import 'habitat_decoration_screen.dart';

const itemPurchaseScreenPreviewNotice =
    '이 화면은 Figma 디자인 미리보기입니다. 포인트와 아이템은 예시이며 구매·차감·보유 상태 변경·저장을 실행하지 않습니다.';
final _openNavigators = Expando<bool>();
Future<void> showItemPurchaseScreenPreview(BuildContext context) async {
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
        content: const Text(itemPurchaseScreenPreviewNotice),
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
      builder: (_) => const ItemPurchaseScreen.preview(),
    );
    await nav.push(route);
    await route.completed;
  } finally {
    _openNavigators[nav] = false;
  }
}

class ItemPurchaseScreen extends StatefulWidget {
  const ItemPurchaseScreen.preview({super.key});
  @override
  State<ItemPurchaseScreen> createState() => _PreviewState();
}

class _PreviewState extends State<ItemPurchaseScreen> {
  bool _opened = false;
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && kDebugMode) _open();
    });
  }

  Future<void> _open() async {
    if (_opened || !kDebugMode) return;
    _opened = true;
    try {
      await showModalBottomSheet<void>(
        context: context,
        isScrollControlled: true,
        useSafeArea: true,
        backgroundColor: Colors.transparent,
        barrierColor: const Color(0x332F6B57),
        builder: (_) => const _PurchaseSheet(),
      );
    } finally {
      _opened = false;
    }
  }

  @override
  Widget build(BuildContext context) => !kDebugMode
      ? const LoginScreen()
      : const HabitatDecorationScreen.preview();
}

class _PurchaseSheet extends StatefulWidget {
  const _PurchaseSheet();
  @override
  State<_PurchaseSheet> createState() => _PurchaseSheetState();
}

class _PurchaseSheetState extends State<_PurchaseSheet> {
  bool _confirming = false;
  TextStyle _text(double size, [Color color = const Color(0xFF2B2A26)]) =>
      AppTypography.bodyRegular.copyWith(
        fontFamily: 'Jua',
        fontSize: size,
        height:
            (size == 16
                ? 23
                : size == 13
                ? 18
                : size == 11
                ? 16
                : 20) /
            size,
        color: color,
      );
  @override
  Widget build(BuildContext context) {
    final available =
        MediaQuery.sizeOf(context).height - MediaQuery.paddingOf(context).top;
    return ConstrainedBox(
      constraints: BoxConstraints(
        maxHeight: math.min(
          available,
          MediaQuery.textScalerOf(context).scale(14) > 18 ? available : 469,
        ),
      ),
      child: AppGlassSurface(
        borderRadius: const BorderRadius.vertical(top: Radius.circular(32)),
        boxShadow: const [
          BoxShadow(
            color: Color(0x143D3329),
            blurRadius: 32,
            offset: Offset(0, -12),
          ),
        ],
        child: SafeArea(
          top: false,
          child: SingleChildScrollView(
            key: const ValueKey('purchase_scroll'),
            padding: const EdgeInsets.fromLTRB(24, 10, 24, 10),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Center(
                  child: Container(
                    width: 32,
                    height: 4,
                    decoration: BoxDecoration(
                      color: const Color(0xFFE6E1D6),
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
                const SizedBox(height: 20),
                Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('코르크 은신처', style: _text(16)),
                          const SizedBox(height: 2),
                          Text(
                            '은신처 · 사육장당 장식 최대 20개',
                            style: _text(11, const Color(0xFF736E65)),
                          ),
                        ],
                      ),
                    ),
                    Semantics(
                      button: true,
                      label: '구매 취소하고 닫기',
                      child: IconButton(
                        key: const ValueKey('close'),
                        onPressed: () => Navigator.pop(context),
                        icon: SvgPicture.asset(
                          'assets/icons/item_purchase_close.svg',
                          width: 16,
                          height: 16,
                        ),
                        style: IconButton.styleFrom(
                          backgroundColor: const Color(0xBFFFFFFF),
                          minimumSize: const Size(44, 44),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 20),
                AppGlassSurface(
                  borderRadius: BorderRadius.circular(22),
                  gradient: AppColors.glassSoftGradient,
                  padding: const EdgeInsets.all(20),
                  child: Center(
                    child: SvgPicture.asset(
                      'assets/images/item_purchase_cork.svg',
                      width: 120,
                      height: 66,
                      semanticsLabel: '코르크 은신처 디자인 예시',
                    ),
                  ),
                ),
                const SizedBox(height: 20),
                for (var i = 0; i < 3; i++) ...[
                  if (i > 0)
                    const Divider(
                      height: 1,
                      thickness: 1,
                      color: Color(0xFFE6E1D6),
                    ),
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    child: Row(
                      children: [
                        Expanded(
                          child: Text(
                            ['가격', '보유 포인트', '구매 후'][i],
                            style: _text(13),
                          ),
                        ),
                        Text(
                          ['300P', '1,240P', '940P'][i],
                          style: _text(13, const Color(0xFF6B675E)),
                        ),
                      ],
                    ),
                  ),
                ],
                const SizedBox(height: 20),
                LayoutBuilder(
                  builder: (context, box) {
                    final buttons = [
                      AppButton(
                        key: const ValueKey('cancel'),
                        label: '취소',
                        variant: AppButtonVariant.secondary,
                        textStyle: _text(14),
                        onPressed: () => Navigator.pop(context),
                      ),
                      AppButton(
                        key: const ValueKey('buy'),
                        label: '300P로 구매',
                        backgroundColor: const Color(0xFF2F6B57),
                        textStyle: _text(14, Colors.white),
                        onPressed: () async {
                          if (_confirming) return;
                          _confirming = true;
                          try {
                            await showDialog<void>(
                              context: context,
                              builder: (c) => AlertDialog(
                                scrollable: true,
                                content: const Text(
                                  'UI 미리보기입니다. 실제 구매나 포인트 차감은 실행되지 않았습니다.',
                                ),
                                actions: [
                                  TextButton(
                                    onPressed: () => Navigator.pop(c),
                                    child: const Text('확인'),
                                  ),
                                ],
                              ),
                            );
                          } finally {
                            _confirming = false;
                          }
                        },
                      ),
                    ];
                    return MediaQuery.textScalerOf(context).scale(14) > 21
                        ? Column(
                            children: [
                              buttons[0],
                              const SizedBox(height: 8),
                              buttons[1],
                            ],
                          )
                        : Row(
                            children: [
                              Expanded(child: buttons[0]),
                              const SizedBox(width: 8),
                              Expanded(child: buttons[1]),
                            ],
                          );
                  },
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
