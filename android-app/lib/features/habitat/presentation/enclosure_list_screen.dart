import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import '../../../core/design_system/design_system.dart';
import '../../../core/design_system/widgets/app_glass_surface.dart';
import '../../../core/network/app_api_scope.dart';
import '../domain/enclosure_summary.dart';
import 'enclosure_list_controller.dart';

final _opening = Expando<bool>();
Future<EnclosureSummary?> pickPhotoEnclosure(BuildContext context) async {
  final nav = Navigator.of(context);
  if (_opening[nav] == true) return null;
  _opening[nav] = true;
  try {
    final route = MaterialPageRoute<EnclosureSummary>(
      builder: (_) =>
          const EnclosureListScreen(photoOnly: true, selectionOnly: true),
    );
    final value = await nav.push(route);
    await route.completed;
    return value;
  } finally {
    _opening[nav] = false;
  }
}

/// The server-backed catalogue also used by the existing 09-2 photo card.
/// No photo upload, enclosure creation or decoration editor is implemented here.
class EnclosureListScreen extends StatefulWidget {
  const EnclosureListScreen({
    this.photoOnly = false,
    this.selectionOnly = false,
    super.key,
  });
  final bool photoOnly, selectionOnly;
  @override
  State<EnclosureListScreen> createState() => _EnclosureListScreenState();
}

class _EnclosureListScreenState extends State<EnclosureListScreen> {
  EnclosureListController? _controller;
  bool _returned = false;
  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final next = AppApiScope.enclosuresOf(context);
    if (identical(next, _controller)) return;
    _controller?.removeListener(_changed);
    _controller?.release();
    _controller = next;
    next?.retain();
    next?.addListener(_changed);
    _ensureLoaded();
  }

  void _ensureLoaded() {
    final c = _controller;
    scheduleMicrotask(() {
      if (mounted && identical(c, _controller)) unawaited(c?.ensureLoaded());
    });
  }

  void _changed() {
    if (!mounted) return;
    setState(() {});
    _ensureLoaded();
  }

  @override
  void dispose() {
    _controller?.removeListener(_changed);
    _controller?.release();
    super.dispose();
  }

  void _select(EnclosureSummary value) {
    if (_returned || _controller?.select(value.id) != true) return;
    if (widget.selectionOnly) {
      _returned = true;
      Navigator.pop(context, value);
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = _controller;
    return Scaffold(
      backgroundColor: const Color(0xFFFAF7F0),
      body: Stack(
        fit: StackFit.expand,
        children: [
          Image.asset(
            'assets/images/account_withdrawal_background.png',
            fit: BoxFit.cover,
            excludeFromSemantics: true,
          ),
          SafeArea(
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 24,
                    vertical: 12,
                  ),
                  child: Row(
                    children: [
                      IconButton(
                        tooltip: '뒤로가기',
                        onPressed: () => Navigator.maybePop(context),
                        icon: SvgPicture.asset(
                          'assets/icons/terms_chevron_left.svg',
                          width: 16,
                          height: 16,
                        ),
                      ),
                      Expanded(
                        child: Text(
                          widget.photoOnly ? '사진 사육장 선택' : '사육장',
                          textAlign: TextAlign.center,
                          style: AppTypography.titleMedium,
                        ),
                      ),
                      const SizedBox(width: 48),
                    ],
                  ),
                ),
                Expanded(child: _content(c)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _content(EnclosureListController? c) {
    if (c == null ||
        !c.repository.canRead ||
        c.phase == EnclosureListPhase.signedOut) {
      return const Center(
        child: Padding(
          padding: EdgeInsets.all(24),
          child: Text(
            '사육장 목록은 로그인 연결 후 확인할 수 있습니다.',
            key: ValueKey('enclosure_auth_required'),
          ),
        ),
      );
    }
    if (c.phase == EnclosureListPhase.idle ||
        c.phase == EnclosureListPhase.loading) {
      return const Center(child: CircularProgressIndicator());
    }
    if (c.phase == EnclosureListPhase.error ||
        c.phase == EnclosureListPhase.forbidden) {
      return Center(
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                c.phase == EnclosureListPhase.forbidden
                    ? '사육장을 조회할 권한이 없습니다.'
                    : '사육장을 불러오지 못했습니다.',
              ),
              TextButton(
                key: const ValueKey('enclosure_retry'),
                onPressed: c.load,
                child: const Text('다시 시도'),
              ),
            ],
          ),
        ),
      );
    }
    final items = c.items.where((e) => !widget.photoOnly || e.isPhoto).toList();
    return ListView(
      padding: const EdgeInsets.fromLTRB(24, 8, 24, 24),
      children: [
        if (items.isEmpty)
          Text(
            widget.photoOnly ? '저장된 사진 사육장이 없습니다.' : '사육장이 없습니다.',
            key: const ValueKey('enclosure_empty'),
          ),
        for (var i = 0; i < items.length; i += 2) ...[
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(child: _card(items[i], c)),
              const SizedBox(width: 10),
              Expanded(
                child: i + 1 < items.length
                    ? _card(items[i + 1], c)
                    : const SizedBox(),
              ),
            ],
          ),
          const SizedBox(height: 10),
        ],
        TextButton(
          onPressed: () => c.load(refresh: true),
          child: const Text('목록 새로고침'),
        ),
      ],
    );
  }

  Widget _card(EnclosureSummary value, EnclosureListController c) {
    final selected = c.selectedId == value.id;
    Color color(String? hex) => hex == null
        ? const Color(0xFFE4DDD3)
        : Color(0xFF000000 | int.parse(hex.substring(1), radix: 16));
    return Semantics(
      button: true,
      selected: selected,
      label: '${value.label}, 장식 ${value.decorationCount}개',
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          key: ValueKey('enclosure_${value.id}'),
          onTap: () => _select(value),
          borderRadius: BorderRadius.circular(22),
          child: AppGlassSurface(
            borderRadius: BorderRadius.circular(22),
            padding: const EdgeInsets.all(12),
            borderColor: selected ? const Color(0xFF2F6B57) : Colors.white,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: SizedBox(
                    height: 96,
                    child: Stack(
                      fit: StackFit.expand,
                      children: [
                        Column(
                          children: [
                            Expanded(
                              child: ColoredBox(
                                color: color(value.wallColor),
                                child: const SizedBox.expand(),
                              ),
                            ),
                            Expanded(
                              child: ColoredBox(
                                color: color(value.floorColor),
                                child: const SizedBox.expand(),
                              ),
                            ),
                          ],
                        ),
                        Center(
                          child: SvgPicture.asset(
                            'assets/icons/terrarium_theme_placeholder.svg',
                            excludeFromSemantics: true,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                Text(value.label, style: AppTypography.bodyRegular),
                Text(
                  '장식 ${value.decorationCount}개',
                  style: AppTypography.captionRegular,
                ),
                if (value.isPhoto && value.photoId == null)
                  Text('원본 사진 없음', style: AppTypography.captionRegular),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
