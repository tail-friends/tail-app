import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'core/design_system/design_system.dart';
import 'core/design_system/font_license.dart';
import 'features/auth/presentation/login_screen.dart';
import 'features/planning/presentation/schedule_inventory_screen.dart';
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
      home: const ScheduleInventoryScreenPreviewHost(),
    ),
  );
}

class ScheduleInventoryScreenPreviewHost extends StatefulWidget {
  const ScheduleInventoryScreenPreviewHost({super.key});
  @override
  State<ScheduleInventoryScreenPreviewHost> createState() => _HostState();
}

class _HostState extends State<ScheduleInventoryScreenPreviewHost> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && kDebugMode) showScheduleInventoryScreenPreview(context);
    });
  }

  @override
  Widget build(BuildContext context) => const LoginScreen();
}
