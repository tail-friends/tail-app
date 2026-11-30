import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import 'core/design_system/design_system.dart';
import 'core/design_system/font_license.dart';
import 'features/auth/presentation/login_screen.dart';
import 'features/health/presentation/health_photo_check_screen.dart';
import 'main.dart' as app;

/// flutter run --target lib/health_photo_check_preview.dart
void main() {
  if (!kDebugMode) {
    app.main();
    return;
  }
  registerDesignSystemLicenses();
  runApp(
    MaterialApp(
      title: '건강 사진 체크 미리보기',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.mist,
      home: const HealthPhotoCheckPreviewHost(),
    ),
  );
}

class HealthPhotoCheckPreviewHost extends StatefulWidget {
  const HealthPhotoCheckPreviewHost({super.key});
  @override
  State<HealthPhotoCheckPreviewHost> createState() => _HostState();
}

class _HostState extends State<HealthPhotoCheckPreviewHost> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && kDebugMode) showHealthPhotoCheckPreview(context);
    });
  }

  @override
  Widget build(BuildContext context) => const LoginScreen();
}
