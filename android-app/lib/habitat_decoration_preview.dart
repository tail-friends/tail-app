import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import 'core/design_system/design_system.dart';
import 'core/design_system/font_license.dart';
import 'features/auth/presentation/login_screen.dart';
import 'features/habitat/presentation/habitat_decoration_screen.dart';
import 'main.dart' as app;

/// flutter run --target lib/habitat_decoration_preview.dart
void main() {
  if (!kDebugMode) {
    app.main();
    return;
  }
  registerDesignSystemLicenses();
  runApp(
    MaterialApp(
      title: 'Tail Friends 사육장 꾸미기 디자인 미리보기',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.mist,
      home: const HabitatDecorationPreviewHost(),
    ),
  );
}

class HabitatDecorationPreviewHost extends StatefulWidget {
  const HabitatDecorationPreviewHost({super.key});
  @override
  State<HabitatDecorationPreviewHost> createState() => _PreviewHostState();
}

class _PreviewHostState extends State<HabitatDecorationPreviewHost> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && kDebugMode) showHabitatDecorationPreview(context);
    });
  }

  @override
  Widget build(BuildContext context) => const LoginScreen();
}
