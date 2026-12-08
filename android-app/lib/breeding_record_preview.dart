import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'core/design_system/design_system.dart';
import 'core/design_system/font_license.dart';
import 'features/auth/presentation/login_screen.dart';
import 'features/breeding/presentation/breeding_record_screen.dart';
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
      home: const BreedingRecordScreenPreviewHost(),
    ),
  );
}

class BreedingRecordScreenPreviewHost extends StatefulWidget {
  const BreedingRecordScreenPreviewHost({super.key});
  @override
  State<BreedingRecordScreenPreviewHost> createState() => _HostState();
}

class _HostState extends State<BreedingRecordScreenPreviewHost> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && kDebugMode) showBreedingRecordScreenPreview(context);
    });
  }

  @override
  Widget build(BuildContext context) => const LoginScreen();
}
