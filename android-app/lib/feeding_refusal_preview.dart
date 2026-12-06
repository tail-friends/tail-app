import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import 'core/design_system/design_system.dart';
import 'core/design_system/font_license.dart';
import 'features/auth/presentation/login_screen.dart';
import 'features/records/presentation/feeding_record_preview_screen.dart';
import 'main.dart' as app;

const feedingRefusalPreviewNotice =
    '이 화면은 Figma 디자인 미리보기입니다. 개체·날짜·먹이·메모는 예시이며, 안 먹음의 수량 0은 화면 표시입니다. 실제 기록 저장이나 다음 급여일 계산은 실행되지 않습니다.';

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
      home: const FeedingRefusalPreviewHost(),
    ),
  );
}

class FeedingRefusalPreviewHost extends StatefulWidget {
  const FeedingRefusalPreviewHost({super.key});

  @override
  State<FeedingRefusalPreviewHost> createState() => _PreviewState();
}

class _PreviewState extends State<FeedingRefusalPreviewHost> {
  @override
  void initState() {
    super.initState();
    if (kDebugMode) {
      WidgetsBinding.instance.addPostFrameCallback((_) async {
        if (!mounted) return;
        final accepted = await showDialog<bool>(
          context: context,
          builder: (c) => AlertDialog(
            title: const Text('디자인 미리보기'),
            scrollable: true,
            content: const Text(feedingRefusalPreviewNotice),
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
            builder: (_) =>
                const FeedingRecordPreviewScreen(initiallyRefused: true),
          ),
        );
      });
    }
  }

  @override
  Widget build(BuildContext context) => const LoginScreen();
}
