import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import 'core/design_system/design_system.dart';
import 'core/design_system/font_license.dart';
import 'features/auth/presentation/login_screen.dart';
import 'features/records/presentation/record_saved_preview_screen.dart';
import 'main.dart' as app;

void main() {
  if (!kDebugMode) {
    app.main();
    return;
  }
  registerDesignSystemLicenses();
  runApp(
    MaterialApp(
      theme: AppTheme.mist,
      debugShowCheckedModeBanner: false,
      home: const RecordSavedPreviewHost(),
    ),
  );
}

class RecordSavedPreviewHost extends StatefulWidget {
  const RecordSavedPreviewHost({super.key});
  @override
  State<RecordSavedPreviewHost> createState() => _HostState();
}

class _HostState extends State<RecordSavedPreviewHost> {
  @override
  void initState() {
    super.initState();
    if (kDebugMode) {
      WidgetsBinding.instance.addPostFrameCallback((_) async {
        if (!mounted) return;
        final accepted = await showDialog<bool>(
          context: context,
          builder: (c) => AlertDialog(
            title: const Text('디자인 미리보기'),
            scrollable: true,
            content: const Text(recordSavedPreviewNotice),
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
        if (accepted != true || !mounted) return;
        await Navigator.of(context).push<void>(
          MaterialPageRoute(builder: (_) => const RecordSavedPreviewScreen()),
        );
      });
    }
  }

  @override
  Widget build(BuildContext context) => const LoginScreen();
}
