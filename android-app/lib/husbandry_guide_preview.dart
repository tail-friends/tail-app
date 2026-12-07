import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'core/design_system/design_system.dart';
import 'core/design_system/font_license.dart';
import 'features/auth/presentation/login_screen.dart';
import 'features/guide/presentation/husbandry_guide_screen.dart';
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
      home: const HusbandryGuideScreenPreviewHost(),
    ),
  );
}

class HusbandryGuideScreenPreviewHost extends StatefulWidget {
  const HusbandryGuideScreenPreviewHost({super.key});
  @override
  State<HusbandryGuideScreenPreviewHost> createState() => _HostState();
}

class _HostState extends State<HusbandryGuideScreenPreviewHost> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && kDebugMode) showHusbandryGuideScreenPreview(context);
    });
  }

  @override
  Widget build(BuildContext context) => const LoginScreen();
}
