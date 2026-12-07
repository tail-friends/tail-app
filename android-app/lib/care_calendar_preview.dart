import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'core/design_system/design_system.dart';
import 'core/design_system/font_license.dart';
import 'features/auth/presentation/login_screen.dart';
import 'features/records/presentation/care_calendar_screen.dart';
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
            'Figma 디자인 미리보기입니다. 2026년 10월·선택 날짜·급여·체중 기록은 정적 예시이며 실제 달력 동기화·기록 조회·저장은 실행되지 않습니다. 오늘 버튼은 예시 10월 20일을 선택합니다.',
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
        MaterialPageRoute(builder: (_) => const CareCalendarScreen.preview()),
      );
    });
  }

  @override
  Widget build(BuildContext context) => const LoginScreen();
}
