import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import 'core/design_system/design_system.dart';
import 'core/design_system/font_license.dart';
import 'features/auth/presentation/login_screen.dart';
import 'features/health/presentation/health_photo_check_result_screen.dart';
import 'main.dart' as app;

/// flutter run --target lib/health_photo_check_result_preview.dart
void main() {
  if (!kDebugMode) {
    app.main();
    return;
  }
  registerDesignSystemLicenses();
  runApp(
    MaterialApp(
      title: '사진 건강 체크 결과 미리보기',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.mist,
      home: const HealthPhotoCheckResultPreviewHost(),
    ),
  );
}

class HealthPhotoCheckResultPreviewHost extends StatefulWidget {
  const HealthPhotoCheckResultPreviewHost({super.key});
  @override
  State<HealthPhotoCheckResultPreviewHost> createState() => _HostState();
}

class _HostState extends State<HealthPhotoCheckResultPreviewHost> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && kDebugMode) showHealthPhotoCheckResultPreview(context);
    });
  }

  @override
  Widget build(BuildContext context) => const LoginScreen();
}
