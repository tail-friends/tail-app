import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import 'core/design_system/design_system.dart';
import 'core/design_system/font_license.dart';
import 'features/auth/presentation/login_screen.dart';
import 'features/health/presentation/vet_visit_record_screen.dart';
import 'main.dart' as app;

/// flutter run --target lib/vet_visit_record_preview.dart
void main() {
  if (!kDebugMode) {
    app.main();
    return;
  }
  registerDesignSystemLicenses();
  runApp(
    MaterialApp(
      title: '진료 기록 입력 미리보기',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.mist,
      home: const VetVisitRecordPreviewHost(),
    ),
  );
}

class VetVisitRecordPreviewHost extends StatefulWidget {
  const VetVisitRecordPreviewHost({super.key});
  @override
  State<VetVisitRecordPreviewHost> createState() => _HostState();
}

class _HostState extends State<VetVisitRecordPreviewHost> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && kDebugMode) showVetVisitRecordPreview(context);
    });
  }

  @override
  Widget build(BuildContext context) => const LoginScreen();
}
