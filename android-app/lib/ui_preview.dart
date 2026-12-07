import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import 'core/debug_preview/ui_preview_navigation.dart';
import 'core/design_system/design_system.dart';
import 'core/design_system/font_license.dart';
import 'features/ui_preview/ui_preview_catalog.dart';
import 'main.dart' as app;

void main() {
  if (!kDebugMode) {
    app.main();
    return;
  }
  registerDesignSystemLicenses();
  runApp(const UiPreviewApp());
}

class UiPreviewApp extends StatefulWidget {
  const UiPreviewApp({super.key});
  @override
  State<UiPreviewApp> createState() => _UiPreviewAppState();
}

class _UiPreviewAppState extends State<UiPreviewApp> {
  final _opening = <Object>{};
  final _entries = {for (final entry in uiPreviewCatalog) entry.id: entry};

  Future<void> _open(BuildContext context, String id) async {
    if (!kDebugMode || !context.mounted) return;
    final entry = _entries[id];
    if (entry == null) return;
    final navigator = Navigator.of(context);
    final origin = ModalRoute.of(context) ?? navigator;
    if (!_opening.add(origin)) return;
    try {
      final route = MaterialPageRoute<void>(
        settings: RouteSettings(name: '/ui-preview/$id'),
        builder: entry.builder,
      );
      await navigator.push(route);
      await route.completed;
    } finally {
      _opening.remove(origin);
    }
  }

  @override
  Widget build(BuildContext context) => MaterialApp(
    theme: AppTheme.mist,
    debugShowCheckedModeBanner: false,
    builder: (c, child) => UiPreviewNavigationScope(
      open: _open,
      ids: _entries.keys.toSet(),
      child: Banner(
        message: 'UI PREVIEW',
        location: BannerLocation.topEnd,
        child: child!,
      ),
    ),
    home: const UiPreviewGallery(),
  );
}

class UiPreviewGallery extends StatefulWidget {
  const UiPreviewGallery({super.key});
  @override
  State<UiPreviewGallery> createState() => _UiPreviewGalleryState();
}

class _UiPreviewGalleryState extends State<UiPreviewGallery> {
  String _query = '';
  bool _accepted = false;
  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Android UI 점검 · 89개')),
    body: SafeArea(
      child: ListView(
        key: const ValueKey('ui_preview_gallery_scroll'),
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Text(
                  'Debug 전용 디자인 예시입니다. 실제 로그인·API·저장·삭제·업로드·알림은 실행하지 않습니다. 화면 이동은 예시 UI만 연결하며 입력은 영구 저장하지 않습니다.',
                ),
                CheckboxListTile(
                  key: const ValueKey('ui_preview_accept'),
                  title: const Text('예시 화면임을 확인했어요'),
                  value: _accepted,
                  onChanged: (value) =>
                      setState(() => _accepted = value ?? false),
                ),
                TextField(
                  key: const ValueKey('ui_preview_search'),
                  decoration: const InputDecoration(
                    labelText: 'Figma 번호 또는 화면 이름 검색',
                  ),
                  onChanged: (value) =>
                      setState(() => _query = value.trim().toLowerCase()),
                ),
              ],
            ),
          ),
          for (final entry in uiPreviewCatalog.where(
            (e) => ('${e.id} ${e.title}').toLowerCase().contains(_query),
          ))
            ListTile(
              key: ValueKey('ui_preview_entry_${entry.id}'),
              title: Text('${entry.id} · ${entry.title}'),
              trailing: const Icon(Icons.chevron_right),
              enabled: _accepted,
              onTap: _accepted
                  ? () => tryOpenUiPreview(context, entry.id)
                  : null,
            ),
        ],
      ),
    ),
  );
}
