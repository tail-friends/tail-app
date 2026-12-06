import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'core/design_system/design_system.dart';
import 'core/design_system/font_license.dart';
import 'features/auth/presentation/login_screen.dart';
import 'features/pets/presentation/pet_list_wheel_screen.dart';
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
            'Figma 디자인 미리보기입니다. 친구 7마리와 급여·탈피·체중은 예시입니다. 휠 선택은 로컬 상태만 변경하며 실제 개체 조회·저장·정렬은 실행되지 않습니다.',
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
        MaterialPageRoute(builder: (_) => const PetListWheelScreen.preview()),
      );
    });
  }

  @override
  Widget build(BuildContext context) => const LoginScreen();
}
