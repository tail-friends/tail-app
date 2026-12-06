import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'core/design_system/design_system.dart';
import 'core/design_system/font_license.dart';
import 'features/auth/presentation/login_screen.dart';
import 'features/pets/presentation/pet_registration_screen.dart';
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
      home: const RegistrationValidationPreviewHost(),
    ),
  );
}

class RegistrationValidationPreviewHost extends StatefulWidget {
  const RegistrationValidationPreviewHost({super.key});
  @override
  State<RegistrationValidationPreviewHost> createState() => _HostState();
}

class _HostState extends State<RegistrationValidationPreviewHost> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      if (!mounted || !kDebugMode) return;
      final accepted = await showDialog<bool>(
        context: context,
        builder: (c) => AlertDialog(
          title: const Text('디자인 미리보기'),
          scrollable: true,
          content: const Text(
            'Figma 입력 오류 예시입니다. 개체 정보와 나이는 예시이며 1~60일 안내는 시안의 UI 검증 범위입니다. 실제 등록이나 저장은 실행되지 않습니다.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(c, false),
              child: const Text('취소'),
            ),
            TextButton(
              onPressed: () => Navigator.pop(c, true),
              child: const Text('미리보기 열기'),
            ),
          ],
        ),
      );
      if (accepted != true || !mounted) return;
      await Navigator.of(context).push<void>(
        MaterialPageRoute(
          builder: (_) => const PetRegistrationScreen.validationPreview(),
        ),
      );
    });
  }

  @override
  Widget build(BuildContext context) => const LoginScreen();
}
