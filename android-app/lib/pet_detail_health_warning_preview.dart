import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'core/design_system/design_system.dart';
import 'core/design_system/font_license.dart';
import 'features/auth/presentation/login_screen.dart';
import 'features/pets/presentation/pet_detail_health_warning_screen.dart';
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
      home: const PreviewHost(),
    ),
  );
}

class PreviewHost extends StatefulWidget {
  const PreviewHost({super.key});
  @override
  State<PreviewHost> createState() => _HostState();
}

class _HostState extends State<PreviewHost> {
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
            'Figma 디자인 미리보기입니다. 욱이·사육장·체중·최근 기록·급여 예정은 정적 예시입니다. 건강 경고는 Figma 예시이며 진단이 아닙니다. 실제 개체 조회·기록 저장/삭제·건강 판단·사진·일정은 실행하거나 변경하지 않습니다.',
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
          builder: (_) => const PetDetailHealthWarningScreen.preview(),
        ),
      );
    });
  }

  @override
  Widget build(BuildContext context) => const LoginScreen();
}
