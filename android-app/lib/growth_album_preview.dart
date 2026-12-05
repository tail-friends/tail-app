import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'core/design_system/design_system.dart';
import 'core/design_system/font_license.dart';
import 'features/auth/presentation/login_screen.dart';
import 'features/growth/presentation/growth_album_screen.dart';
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
      home: const GrowthAlbumScreenPreviewHost(),
    ),
  );
}

class GrowthAlbumScreenPreviewHost extends StatefulWidget {
  const GrowthAlbumScreenPreviewHost({super.key});
  @override
  State<GrowthAlbumScreenPreviewHost> createState() => _HostState();
}

class _HostState extends State<GrowthAlbumScreenPreviewHost> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && kDebugMode) showGrowthAlbumScreenPreview(context);
    });
  }

  @override
  Widget build(BuildContext context) => const LoginScreen();
}
