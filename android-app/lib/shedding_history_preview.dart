import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'core/design_system/design_system.dart';
import 'core/design_system/font_license.dart';
import 'features/auth/presentation/login_screen.dart';
import 'features/pets/presentation/shedding_history_screen.dart';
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
      home: const SheddingHistoryScreenPreviewHost(),
    ),
  );
}

class SheddingHistoryScreenPreviewHost extends StatefulWidget {
  const SheddingHistoryScreenPreviewHost({super.key});
  @override
  State<SheddingHistoryScreenPreviewHost> createState() => _HostState();
}

class _HostState extends State<SheddingHistoryScreenPreviewHost> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && kDebugMode) showSheddingHistoryScreenPreview(context);
    });
  }

  @override
  Widget build(BuildContext context) => const LoginScreen();
}
