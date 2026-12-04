import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import 'core/design_system/design_system.dart';
import 'core/design_system/font_license.dart';
import 'features/auth/presentation/login_screen.dart';
import 'features/health/presentation/health_environment_screen.dart';
import 'main.dart' as app;

/// flutter run --target lib/health_environment_preview.dart
void main() {
  if (!kDebugMode) {
    app.main();
    return;
  }
  registerDesignSystemLicenses();
  runApp(
    MaterialApp(
      title: '건강 관리 온습도 미리보기',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.mist,
      home: const HealthEnvironmentPreviewHost(),
    ),
  );
}

class HealthEnvironmentPreviewHost extends StatefulWidget {
  const HealthEnvironmentPreviewHost({super.key});
  @override
  State<HealthEnvironmentPreviewHost> createState() => _HostState();
}

class _HostState extends State<HealthEnvironmentPreviewHost> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && kDebugMode) showHealthEnvironmentPreview(context);
    });
  }

  @override
  Widget build(BuildContext context) => const LoginScreen();
}
