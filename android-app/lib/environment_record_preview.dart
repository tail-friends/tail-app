import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'core/design_system/design_system.dart';
import 'core/design_system/font_license.dart';
import 'features/auth/presentation/login_screen.dart';
import 'features/pets/presentation/environment_record_screen.dart';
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
      home: const EnvironmentRecordScreenPreviewHost(),
    ),
  );
}

class EnvironmentRecordScreenPreviewHost extends StatefulWidget {
  const EnvironmentRecordScreenPreviewHost({super.key});
  @override
  State<EnvironmentRecordScreenPreviewHost> createState() => _HostState();
}

class _HostState extends State<EnvironmentRecordScreenPreviewHost> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && kDebugMode) showEnvironmentRecordScreenPreview(context);
    });
  }

  @override
  Widget build(BuildContext context) => const LoginScreen();
}
