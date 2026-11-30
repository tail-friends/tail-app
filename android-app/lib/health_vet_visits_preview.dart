import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import 'core/design_system/design_system.dart';
import 'core/design_system/font_license.dart';
import 'features/auth/presentation/login_screen.dart';
import 'features/health/presentation/health_vet_visits_screen.dart';
import 'main.dart' as app;

/// flutter run --target lib/health_vet_visits_preview.dart
void main() {
  if (!kDebugMode) {
    app.main();
    return;
  }
  registerDesignSystemLicenses();
  runApp(
    MaterialApp(
      title: '건강 관리 진료 목록 미리보기',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.mist,
      home: const HealthVetVisitsPreviewHost(),
    ),
  );
}

class HealthVetVisitsPreviewHost extends StatefulWidget {
  const HealthVetVisitsPreviewHost({super.key});
  @override
  State<HealthVetVisitsPreviewHost> createState() => _HostState();
}

class _HostState extends State<HealthVetVisitsPreviewHost> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && kDebugMode) showHealthVetVisitsPreview(context);
    });
  }

  @override
  Widget build(BuildContext context) => const LoginScreen();
}
