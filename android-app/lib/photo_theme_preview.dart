import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'core/design_system/design_system.dart';
import 'core/design_system/font_license.dart';
import 'features/auth/presentation/login_screen.dart';
import 'features/habitat/presentation/photo_theme_screen.dart';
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
      home: const PhotoThemeScreenPreviewHost(),
    ),
  );
}

class PhotoThemeScreenPreviewHost extends StatefulWidget {
  const PhotoThemeScreenPreviewHost({super.key});
  @override
  State<PhotoThemeScreenPreviewHost> createState() => _HostState();
}

class _HostState extends State<PhotoThemeScreenPreviewHost> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && kDebugMode) showPhotoThemeScreenPreview(context);
    });
  }

  @override
  Widget build(BuildContext context) => const LoginScreen();
}
