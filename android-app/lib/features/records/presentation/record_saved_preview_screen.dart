import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../../core/design_system/design_system.dart';
import '../../auth/presentation/login_screen.dart';
import '../../home/presentation/home_screen.dart';

const recordSavedPreviewNotice =
    '이 화면은 Figma 디자인 미리보기입니다. 저장 완료 문구, 개체 상태, 날짜와 기록은 정적 예시입니다. 실제 기록 저장·되돌리기·다음 급여일 계산은 실행되지 않습니다.';

class RecordSavedPreviewScreen extends StatefulWidget {
  const RecordSavedPreviewScreen({super.key});

  @override
  State<RecordSavedPreviewScreen> createState() => _PreviewState();
}

class _PreviewState extends State<RecordSavedPreviewScreen> {
  bool _noticeOpen = false;
  bool _leaving = false;

  Future<void> _undoNotice() async {
    if (_noticeOpen) return;
    _noticeOpen = true;
    try {
      await showDialog<void>(
        context: context,
        builder: (c) => AlertDialog(
          title: const Text('저장 완료 미리보기'),
          scrollable: true,
          content: const Text('디자인 미리보기입니다. 실제 저장된 기록이 없어 되돌리기는 실행되지 않습니다.'),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(c),
              child: const Text('확인'),
            ),
          ],
        ),
      );
    } finally {
      _noticeOpen = false;
    }
  }

  @override
  Widget build(BuildContext context) {
    if (!kDebugMode) return const LoginScreen();
    return PopScope(
      canPop: Navigator.of(context).canPop(),
      onPopInvokedWithResult: (didPop, _) {
        if (didPop || _leaving) return;
        _leaving = true;
        Navigator.of(context).pushReplacement<void, void>(
          MaterialPageRoute(builder: (_) => const LoginScreen()),
        );
      },
      child: HomeScreen.recordSavedPreview(
        feedback: _SavedToast(onUndo: _undoNotice),
      ),
    );
  }
}

class _SavedToast extends StatelessWidget {
  const _SavedToast({required this.onUndo});
  final VoidCallback onUndo;

  @override
  Widget build(BuildContext context) => Semantics(
    container: true,
    liveRegion: true,
    explicitChildNodes: true,
    label: '정적 디자인 예시입니다. 실제 급여 기록을 저장하지 않았습니다.',
    child: Container(
      key: const ValueKey('record_saved_toast'),
      padding: const EdgeInsets.only(left: 16, right: 8),
      decoration: BoxDecoration(
        color: const Color(0xFF2B2A26),
        borderRadius: BorderRadius.circular(999),
        boxShadow: const [
          BoxShadow(
            color: Color(0x3314120F),
            offset: Offset(0, 10),
            blurRadius: 24,
          ),
        ],
      ),
      child: Wrap(
        alignment: WrapAlignment.center,
        crossAxisAlignment: WrapCrossAlignment.center,
        spacing: 10,
        runSpacing: 4,
        children: [
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              SvgPicture.asset(
                'assets/icons/record_saved_check.svg',
                width: 18,
                height: 18,
                excludeFromSemantics: true,
              ),
              const SizedBox(width: 10),
              Flexible(
                child: Text(
                  '급여 기록을 저장했어요',
                  style: AppTypography.bodyRegular.copyWith(
                    fontFamily: 'Jua',
                    color: Colors.white,
                  ),
                ),
              ),
            ],
          ),
          Semantics(
            button: true,
            label: '되돌리기 미연결 안내',
            excludeSemantics: true,
            onTap: onUndo,
            child: GestureDetector(
              key: const ValueKey('record_saved_undo'),
              behavior: HitTestBehavior.opaque,
              onTap: onUndo,
              child: ConstrainedBox(
                constraints: const BoxConstraints(minHeight: 44, minWidth: 44),
                child: Center(
                  widthFactor: 1,
                  heightFactor: 1,
                  child: Container(
                    decoration: BoxDecoration(
                      color: const Color(0x24FFFFFF),
                      borderRadius: BorderRadius.circular(999),
                    ),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 6,
                    ),
                    child: Text(
                      '되돌리기',
                      style: AppTypography.labelMedium.copyWith(
                        fontFamily: 'Jua',
                        color: Colors.white,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    ),
  );
}
