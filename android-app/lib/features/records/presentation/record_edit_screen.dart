import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../../core/design_system/design_system.dart';
import '../../../core/design_system/widgets/app_glass_surface.dart';
import '../../auth/presentation/login_screen.dart';
import 'record_sheet_controls.dart';
import 'package:dio/dio.dart';
import '../data/log_list_response.dart';
import '../data/log_feed_update.dart';
import '../../../core/network/api_exception.dart';
import '../data/log_repository.dart';

TextStyle _text(double size, {Color color = const Color(0xFF2B2A26)}) =>
    AppTypography.bodyRegular.copyWith(
      fontFamily: 'Jua',
      fontSize: size,
      height:
          (size == 11
              ? 14
              : size == 12
              ? 16
              : size == 13
              ? 19
              : size == 16
              ? 22
              : 20) /
          size,
      color: color,
      letterSpacing: size == 16
          ? -.3
          : size == 14
          ? -.2
          : size == 13
          ? -.1
          : 0,
    );

/// Debug-only editor fixture. No record repository, date math or persistence.
class RecordEditScreen extends StatefulWidget {
  const RecordEditScreen.preview({super.key}) : record = null, onSave = null;
  const RecordEditScreen.service({
    required this.record,
    required this.onSave,
    super.key,
  });
  final LogRecord? record;
  final Future<LogRecord> Function(LogFeedUpdate request, CancelToken token)?
  onSave;
  @override
  State<RecordEditScreen> createState() => _RecordEditScreenState();
}

class _RecordEditScreenState extends State<RecordEditScreen> {
  late final List<String> _foods;
  bool _saving = false, _uncertain = false;
  CancelToken? _request;
  @override
  void initState() {
    super.initState();
    final record = widget.record;
    _foods = ['귀뚜라미', '밀웜', '듀비아'];
    if (record != null) {
      final food = record.food ?? '';
      if (!_foods.contains(food)) _foods.add(food);
      _food = _foods.indexOf(food);
      _quantity = record.count ?? 0;
      _refused = record.refused ?? false;
      _memo.text = record.memo ?? '';
    }
  }

  final _memo = TextEditingController(text: kDebugMode ? '첫 마리부터 바로 사냥' : '');
  final _memoRegion = GlobalKey();
  int _food = 0, _quantity = 5;
  bool _refused = false;
  @override
  void dispose() {
    _request?.cancel();
    _memo.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (widget.record != null) {
      if (_saving || _uncertain) return;
      final LogFeedUpdate request;
      try {
        request = LogFeedUpdate(
          original: widget.record!,
          food: _foods[_food],
          count: _refused ? 0 : _quantity,
          refused: _refused,
          memo: _memo.text,
        );
      } on ArgumentError {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: Text('먹이와 메모 입력 길이를 확인해 주세요.')));
        return;
      }
      if (request.isEmpty) {
        Navigator.pop(context, false);
        return;
      }
      setState(() => _saving = true);
      final token = CancelToken();
      _request = token;
      try {
        await widget.onSave!(request, token);
        if (mounted && !token.isCancelled) Navigator.pop(context, true);
      } catch (error) {
        if (!mounted || token.isCancelled) return;
        _uncertain =
            error is! LogAuthenticationRequired &&
            !(error is ApiException &&
                error.statusCode != null &&
                error.statusCode! < 500);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              _uncertain
                  ? '저장 결과를 확인하지 못했어요. 돌아가서 기록을 다시 확인해 주세요.'
                  : '기록을 수정하지 못했어요. 로그인 상태와 입력을 확인해 주세요.',
            ),
          ),
        );
      } finally {
        if (mounted) setState(() => _saving = false);
      }
      return;
    }

    FocusScope.of(context).unfocus();
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        const SnackBar(
          content: Text(
            'UI 미리보기입니다. 실제 기록은 저장되지 않았으며 다음 급여일과 경고도 다시 계산하지 않았습니다.',
          ),
        ),
      );
  }

  Widget _header() => Row(
    children: [
      RecordTouchTarget(
        key: const ValueKey('record_edit_back'),
        label: '뒤로가기',
        alignment: Alignment.centerLeft,
        onTap: () => Navigator.maybePop(context),
        child: AppGlassSurface(
          borderRadius: BorderRadius.circular(999),
          child: SizedBox.square(
            dimension: 36,
            child: Center(
              child: SvgPicture.asset(
                'assets/icons/terms_chevron_left.svg',
                width: 16,
                height: 16,
                excludeFromSemantics: true,
              ),
            ),
          ),
        ),
      ),
      Expanded(
        child: Text('기록 수정', style: _text(14), textAlign: TextAlign.center),
      ),
      const SizedBox(width: 44),
    ],
  );
  Widget _type() => Align(
    alignment: Alignment.centerLeft,
    child: AppGlassSurface(
      key: const ValueKey('record_edit_locked_type'),
      borderRadius: BorderRadius.circular(999),
      gradient: AppColors.glassSoftGradient,
      padding: const EdgeInsets.symmetric(horizontal: 17, vertical: 13),
      child: Wrap(
        spacing: 8,
        runSpacing: 4,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          SvgPicture.asset(
            'assets/icons/notification_feed.svg',
            width: 16,
            height: 16,
            excludeFromSemantics: true,
          ),
          Text('급여', style: _text(13)),
          Text(
            '· 기록 종류는 바꿀 수 없어요',
            style: _text(11, color: const Color(0xFF736E65)),
          ),
        ],
      ),
    ),
  );

  Widget _foodChoices() => Opacity(
    opacity: _refused ? 0.4 : 1,
    child: Wrap(
      spacing: 8,
      runSpacing: 4,
      children: [
        for (final (index, food) in _foods.indexed)
          RecordTouchTarget(
            key: ValueKey('record_edit_food_$index'),
            label: food,
            selected: _food == index,
            enabled: !_refused,
            onTap: () => setState(() => _food = index),
            child: AppGlassSurface(
              borderRadius: BorderRadius.circular(999),
              gradient: _food == index
                  ? const LinearGradient(colors: [Colors.white, Colors.white])
                  : AppColors.glassStrongGradient,
              borderColor: _food == index
                  ? const Color(0xE6E6E1D6)
                  : Colors.white,
              boxShadow: _food == index
                  ? RecordTypeTabs.selectedShadow
                  : const [],
              padding: EdgeInsets.symmetric(
                horizontal: _food == index ? 13 : 15,
                vertical: 8,
              ),
              child: Text(
                food,
                style: _text(
                  12,
                  color: _food == index
                      ? const Color(0xFF2B2A26)
                      : const Color(0xFF6B675E),
                ),
              ),
            ),
          ),
      ],
    ),
  );
  Widget _step(String key, String label, String asset, VoidCallback change) =>
      RecordTouchTarget(
        key: ValueKey('record_edit_$key'),
        label: label,
        enabled: !_refused,
        alignment: key == 'minus'
            ? Alignment.centerLeft
            : Alignment.centerRight,
        onTap: change,
        child: Container(
          width: 30,
          height: 30,
          decoration: const BoxDecoration(
            color: Colors.white,
            shape: BoxShape.circle,
          ),
          child: Center(
            child: SvgPicture.asset(
              'assets/icons/$asset.svg',
              width: 12,
              height: 12,
              excludeFromSemantics: true,
            ),
          ),
        ),
      );
  Widget _stepper() => Opacity(
    opacity: _refused ? 0.4 : 1,
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        _step(
          'minus',
          '급여량 감소',
          'feeding_minus',
          () => setState(() => _quantity = math.max(0, _quantity - 1)),
        ),
        Semantics(
          liveRegion: true,
          label: '급여량 ${_refused ? 0 : _quantity}마리',
          excludeSemantics: true,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: [
              Text('${_refused ? 0 : _quantity}', style: _text(16)),
              const SizedBox(width: 2),
              Text('마리', style: _text(12, color: const Color(0xFF6B675E))),
            ],
          ),
        ),
        _step(
          'plus',
          '급여량 증가',
          'record_edit_plus',
          () => setState(() => _quantity++),
        ),
      ],
    ),
  );
  Widget _refusal() => RecordTouchTarget(
    key: const ValueKey('record_edit_refused'),
    label: '안 먹음',
    toggled: _refused,
    alignment: Alignment.centerLeft,
    onTap: () => setState(() => _refused = !_refused),
    child: Row(
      children: [
        SvgPicture.asset(
          _refused
              ? 'assets/icons/pet_detail_refusal_check.svg'
              : 'assets/icons/record_edit_unchecked.svg',
          width: 20,
          height: 20,
          excludeFromSemantics: true,
        ),
        const SizedBox(width: 8),
        Text('안 먹음', style: _text(13)),
      ],
    ),
  );

  Widget _form() => AppGlassSurface(
    key: const ValueKey('record_edit_form'),
    borderRadius: BorderRadius.circular(22),
    gradient: AppColors.glassSoftGradient,
    padding: const EdgeInsets.all(19),
    boxShadow: const [
      BoxShadow(
        color: Color(0x143D3329),
        offset: Offset(0, 12),
        blurRadius: 32,
      ),
    ],
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Wrap(
          alignment: WrapAlignment.spaceBetween,
          spacing: 12,
          runSpacing: 4,
          children: [
            Text('날짜', style: _text(13, color: const Color(0xFF6B675E))),
            Text(widget.record?.date ?? '10월 16일 (금)', style: _text(13)),
          ],
        ),
        const SizedBox(height: 14),
        Text('먹이 종류', style: _text(11, color: const Color(0xFF6B675E))),
        const SizedBox(height: 1),
        _foodChoices(),
        const SizedBox(height: 7),
        Wrap(
          alignment: WrapAlignment.spaceBetween,
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: 8,
          runSpacing: 4,
          children: [
            Text('개수', style: _text(13, color: const Color(0xFF6B675E))),
            _stepper(),
          ],
        ),
        _refusal(),
        const SizedBox(height: 7),
        AppGlassSurface(
          borderRadius: BorderRadius.circular(12),
          child: TextField(
            key: _memoRegion,
            controller: _memo,
            style: _text(13),
            maxLines: null,
            onTap: () {
              WidgetsBinding.instance.addPostFrameCallback((_) {
                if (mounted && _memoRegion.currentContext != null) {
                  Scrollable.ensureVisible(
                    _memoRegion.currentContext!,
                    alignment: 1,
                  );
                }
              });
            },
            decoration: const InputDecoration(
              contentPadding: EdgeInsets.symmetric(
                horizontal: 15,
                vertical: 14,
              ),
              border: InputBorder.none,
              hintText: '메모 (선택)',
            ),
          ),
        ),
      ],
    ),
  );
  @override
  Widget build(BuildContext context) {
    if (!kDebugMode && widget.record == null) return const LoginScreen();
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: const SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.dark,
      ),
      child: Scaffold(
        backgroundColor: const Color(0xFFFAF7F0),
        resizeToAvoidBottomInset: true,
        body: Stack(
          fit: StackFit.expand,
          children: [
            Image.asset(
              'assets/images/record_edit_background.png',
              fit: BoxFit.cover,
              excludeFromSemantics: true,
            ),
            SafeArea(
              child: Column(
                children: [
                  Expanded(
                    child: SingleChildScrollView(
                      key: const ValueKey('record_edit_scroll'),
                      padding: EdgeInsets.fromLTRB(
                        24,
                        math.max(4, 58 - MediaQuery.paddingOf(context).top),
                        24,
                        24,
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          _header(),
                          const SizedBox(height: 20),
                          _type(),
                          const SizedBox(height: 20),
                          _form(),
                          const SizedBox(height: 20),
                          Text(
                            '저장하면 다음 급여일과 경고를 다시 계산해요',
                            style: _text(11, color: const Color(0xFF736E65)),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            '디자인 미리보기 · 실제 저장과 재계산은 실행되지 않아요.',
                            key: const ValueKey('record_edit_preview_note'),
                            style: _text(11, color: const Color(0xFF736E65)),
                          ),
                        ],
                      ),
                    ),
                  ),
                  Padding(
                    padding: EdgeInsets.fromLTRB(
                      24,
                      0,
                      24,
                      math.max(
                        10,
                        34 - MediaQuery.viewPaddingOf(context).bottom,
                      ),
                    ),
                    child: AppButton(
                      key: const ValueKey('record_edit_save'),
                      label: '저장',
                      backgroundColor: const Color(0xFF2F6B57),
                      textStyle: _text(14),
                      onPressed: _saving || _uncertain ? null : _save,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
