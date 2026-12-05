import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'core/design_system/design_system.dart';
import 'core/design_system/font_license.dart';
import 'features/auth/presentation/login_screen.dart';
import 'features/records/presentation/care_fed_screen.dart';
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
      home: const CareFedScreenPreviewHost(),
    ),
  );
}

class CareFedScreenPreviewHost extends StatefulWidget {
  const CareFedScreenPreviewHost({super.key});
  @override
  State<CareFedScreenPreviewHost> createState() => _HostState();
}

class _HostState extends State<CareFedScreenPreviewHost> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && kDebugMode) showCareFedScreenPreview(context);
    });
  }

  @override
  Widget build(BuildContext context) => const LoginScreen();
}
