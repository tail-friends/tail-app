import 'dart:async';
import 'dart:math' as math;

import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../../core/design_system/design_system.dart';
import '../../../core/design_system/widgets/app_glass_surface.dart';
import '../../../core/network/api_exception.dart';
import '../../../core/network/app_api_scope.dart';
import '../data/log_create_request.dart';
import '../data/log_repository.dart';
import 'record_sheet_controls.dart';
import 'shedding_record_sheet.dart';
import 'weight_record_sheet.dart';

/// Opens the app's existing record sheet, with an optional authenticated
/// repository for the FEED tab. Design previews remain local-only.
final _activeRecordNavigators = Expando<bool>('active record sheet');

Future<void> showFeedingRecordSheet(
  BuildContext context, {
  bool designPreview = false,
  bool initiallyRefused = false,
  int initialRecordType = 0,
  LogRepository? repository,
  int? animalId,
  Future<void> Function()? onRecordSaved,
}) {
  final navigator = Navigator.of(context);
  if (_activeRecordNavigators[navigator] == true) return Future.value();
  _activeRecordNavigators[navigator] = true;
  late final _RecordSheetRoute route;
  route = _RecordSheetRoute(
    initialRecordType: initialRecordType.clamp(0, 2),
    capturedThemes: InheritedTheme.capture(
      from: context,
      to: navigator.context,
    ),
    builder: (_) => FeedingRecordSheet(
      designPreview: designPreview,
      initiallyRefused: initiallyRefused,
      initialRecordType: initialRecordType,
      repository: repository ?? AppApiScope.logsOf(context),
      animalId: animalId,
      onRecordSaved: onRecordSaved,
      onRecordTypeChanged: route.setRecordType,
    ),
  );
  return navigator.push<void>(route).whenComplete(() {
    _activeRecordNavigators[navigator] = false;
  });
}

// One modal and one background throughout tab changes. The feeding reference
// has an 18% scrim; shedding and weight use 20%.
class _RecordSheetRoute extends ModalBottomSheetRoute<void> {
  _RecordSheetRoute({
    required super.builder,
    required super.capturedThemes,
    required int initialRecordType,
  }) : _recordType = initialRecordType,
       super(
         isScrollControlled: true,
         useSafeArea: true,
         backgroundColor: Colors.transparent,
         barrierLabel: '기록 추가 미리보기 닫기',
         constraints: const BoxConstraints(maxWidth: double.infinity),
       );

  int _recordType;

  @override
  Color get barrierColor => Color(_recordType == 0 ? 0x2E2F6B57 : 0x332F6B57);

  void setRecordType(int value) {
    if (_recordType == value) return;
    _recordType = value;
    changedInternalState();
  }
}

class FeedingRecordSheet extends StatefulWidget {
  const FeedingRecordSheet({
    this.designPreview = false,
    this.initiallyRefused = false,
    this.initialRecordType = 0,
    this.repository,
    this.animalId,
    this.onRecordSaved,
    this.onRecordTypeChanged,
    super.key,
  });

  /// Figma sample memo, pet name and date are allowed only in Debug previews.
  final bool designPreview;

  /// Initial local UI state only; does not represent a saved feeding record.
  final bool initiallyRefused;
  final int initialRecordType;
  final LogRepository? repository;
  final int? animalId;
  final Future<void> Function()? onRecordSaved;
  final ValueChanged<int>? onRecordTypeChanged;

  @override
  State<FeedingRecordSheet> createState() => _FeedingRecordSheetState();
}

class _FeedingRecordSheetState extends State<FeedingRecordSheet> {
  static const _ink = Color(0xFF2B2A26);
  static const _secondary = Color(0xFF6B675E);
  static const _muted = Color(0xFF736E65);
  static const _green = Color(0xFF2F6B57);
  static const _border = Color(0xFFE6E1D6);
  static const _selectedBorder = Color(0xE6E6E1D6);
  static const _selectedShadow = [
    BoxShadow(color: Color(0x0F3D2E1F), offset: Offset(0, 1), blurRadius: 2),
    BoxShadow(color: Color(0x1A3D2E1F), offset: Offset(0, 2), blurRadius: 8),
  ];
  static final _title = AppTypography.titleLarge.copyWith(
    fontFamily: 'Jua',
    color: _ink,
  );
  static final _body = AppTypography.bodyRegular.copyWith(
    fontFamily: 'Jua',
    color: _ink,
  );
  static final _label = AppTypography.labelMedium.copyWith(
    fontFamily: 'Jua',
    color: _secondary,
  );
  static final _caption = AppTypography.captionRegular.copyWith(
    fontFamily: 'Jua',
    color: _muted,
  );

  // Local UI choices only, not server-approved food IDs or API enum values.
  static const _foods = ['귀뚜라미', '밀웜', '듀비아', '슈퍼웜'];
  late final TextEditingController _memo;
  final _memoRegion = GlobalKey();
  bool _memoFocused = false;
  double _keyboardInset = 0;
  int _food = 0;
  int _quantity = 5;
  late bool _didNotEat;
  int _recordType = 0;
  bool _saving = false;
  LogCreateRequest? _pendingRequest;
  CancelToken? _activeRequest;

  bool get _isDesignPreview => kDebugMode && widget.designPreview;

  void _revealMemo() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final memoContext = _memoRegion.currentContext;
      if (!mounted ||
          !_memoFocused ||
          _recordType != 0 ||
          memoContext == null) {
        return;
      }
      Scrollable.ensureVisible(memoContext, alignment: 1);
    });
  }

  @override
  void initState() {
    super.initState();
    _didNotEat = widget.initiallyRefused;
    _recordType = widget.initialRecordType.clamp(0, 2);
    _memo = TextEditingController(text: _isDesignPreview ? '잘 받아먹음' : '');
    _memo.addListener(_memoChanged);
  }

  void _memoChanged() => _pendingRequest = null;

  @override
  void dispose() {
    _activeRequest?.cancel('Feeding record sheet closed.');
    _memo.removeListener(_memoChanged);
    _memo.dispose();
    super.dispose();
  }

  Future<void> _notice(String message) {
    FocusScope.of(context).unfocus();
    return showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        scrollable: true,
        title: const Text('기록 추가 안내'),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: const Text('확인'),
          ),
        ],
      ),
    );
  }

  Future<void> _saveErrorNotice(String message) {
    if (mounted && _saving) setState(() => _saving = false);
    return _notice(message);
  }

  void _inputChanged(VoidCallback change) {
    setState(() {
      _pendingRequest = null;
      change();
    });
  }

  Future<void> _save() async {
    if (_saving) return;
    if (_isDesignPreview) {
      await _notice('UI 미리보기입니다. 실제 기록은 저장되지 않았습니다.');
      return;
    }
    final repository = widget.repository;
    final animalId = widget.animalId;
    if (repository == null || animalId == null || !repository.canCreate) {
      await _notice('로그인 후 급여 기록을 저장할 수 있습니다.');
      return;
    }
    final kst = DateTime.now().toUtc().add(const Duration(hours: 9));
    final date =
        '${kst.year.toString().padLeft(4, '0')}-'
        '${kst.month.toString().padLeft(2, '0')}-'
        '${kst.day.toString().padLeft(2, '0')}';
    final request = _pendingRequest ??= LogCreateRequest(
      animalId: animalId,
      date: date,
      food: _foods[_food],
      count: _didNotEat ? 0 : _quantity,
      refused: _didNotEat,
      dusted: false,
      memo: _memo.text.trim(),
    );
    setState(() => _saving = true);
    final cancelToken = CancelToken();
    _activeRequest = cancelToken;
    try {
      await repository.createFeed(request, cancelToken: cancelToken);
      final onSaved = widget.onRecordSaved;
      if (onSaved != null) unawaited(onSaved().catchError((Object _) {}));
      if (!mounted) return;
      Navigator.of(context).pop();
    } on ApiException catch (error) {
      if (!mounted) return;
      final message = error.isUnauthorized
          ? '로그인이 만료됐어요. 다시 로그인해 주세요.'
          : error.kind == ApiFailureKind.timeout ||
                error.kind == ApiFailureKind.connection
          ? '저장 결과를 확인하지 못했어요. 같은 요청으로 다시 시도할 수 있습니다.'
          : '급여 기록을 저장하지 못했어요. 다시 시도해 주세요.';
      await _saveErrorNotice(message);
    } on LogAuthenticationRequired {
      if (mounted) {
        await _saveErrorNotice('로그인 후 급여 기록을 저장할 수 있습니다.');
      }
    } catch (_) {
      if (mounted) {
        await _saveErrorNotice('급여 기록을 저장하지 못했어요. 다시 시도해 주세요.');
      }
    } finally {
      if (identical(_activeRequest, cancelToken)) _activeRequest = null;
      if (mounted) setState(() => _saving = false);
    }
  }

  void _selectRecordType(int selected) {
    FocusScope.of(context).unfocus();
    widget.onRecordTypeChanged?.call(selected);
    setState(() => _recordType = selected);
  }

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      final media = MediaQuery.of(context);
      final available = math.max(
        0.0,
        constraints.maxHeight - media.viewInsets.bottom,
      );
      final height = math.min(
        media.size.height * const [551, 560, 671][_recordType] / 844,
        available,
      );
      // Constrain the stack to the active sheet, not its tallest hidden sibling.
      // This leaves the entire visible area above the sheet dismissible.
      return SizedBox(
        height: height + media.viewInsets.bottom,
        child: IndexedStack(
          index: _recordType,
          alignment: Alignment.bottomCenter,
          children: [
            _feedingBody(context),
            SheddingRecordSheet(
              designPreview: widget.designPreview,
              onFeedingSelected: () => _selectRecordType(0),
              onWeightSelected: () => _selectRecordType(2),
            ),
            WeightRecordSheet(
              designPreview: widget.designPreview,
              onRecordTypeSelected: _selectRecordType,
            ),
          ],
        ),
      );
    },
  );

  Widget _feedingBody(BuildContext context) {
    final media = MediaQuery.of(context);
    if (_keyboardInset != media.viewInsets.bottom) {
      _keyboardInset = media.viewInsets.bottom;
      if (_memoFocused) _revealMemo();
    }
    return LayoutBuilder(
      builder: (context, constraints) {
        final available = math.max(
          0.0,
          constraints.maxHeight - media.viewInsets.bottom,
        );
        // Figma is 390×844 with a 551px sheet beginning at y=293. Smaller
        // screens and keyboards constrain the viewport, not the form fields.
        final height = math.min(media.size.height * 551 / 844, available);
        final bottom = media.viewInsets.bottom > 0
            ? 12.0
            : math.max(35.0, media.padding.bottom);
        // A tall IME can leave less room than the fixed header and footer.
        // Keep save reachable and let the header join the scrollable form.
        final compact = height < 280;
        return Padding(
          padding: EdgeInsets.only(bottom: media.viewInsets.bottom),
          child: SizedBox(
            height: height,
            child: Semantics(
              label: _isDesignPreview ? '급여 기록 UI 미리보기' : '급여 기록 추가',
              onDismiss: () => Navigator.of(context).pop(),
              child: AppGlassSurface(
                key: const ValueKey('feeding_record_sheet'),
                borderRadius: const BorderRadius.vertical(
                  top: Radius.circular(32),
                ),
                boxShadow: const [
                  BoxShadow(
                    color: Color(0x143D3329),
                    offset: Offset(0, 12),
                    blurRadius: 32,
                  ),
                ],
                child: Material(
                  type: MaterialType.transparency,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      if (!compact) _heading(horizontalPadding: 25),
                      Expanded(
                        child: SingleChildScrollView(
                          key: const ValueKey('feeding_scroll'),
                          keyboardDismissBehavior:
                              ScrollViewKeyboardDismissBehavior.onDrag,
                          padding: const EdgeInsets.symmetric(horizontal: 25),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              if (compact) _heading(horizontalPadding: 0),
                              _recordTypes(),
                              const SizedBox(height: 20),
                              _foodChoices(),
                              const SizedBox(height: 13),
                              _quantityControl(),
                              const SizedBox(height: 20),
                              _refusedControl(),
                              const SizedBox(height: 20),
                              Focus(
                                key: _memoRegion,
                                onFocusChange: (focused) {
                                  _memoFocused = focused;
                                  if (focused) _revealMemo();
                                },
                                child: AppTextField(
                                  key: const ValueKey('feeding_memo'),
                                  label: '메모',
                                  controller: _memo,
                                  hintText: '메모를 입력해 주세요',
                                  maxLength: 200,
                                  labelStyle: _label,
                                  textStyle: _body,
                                  textInputAction: TextInputAction.done,
                                  contentPadding: const EdgeInsets.symmetric(
                                    horizontal: 16,
                                    vertical: 14.5,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      Padding(
                        padding: EdgeInsets.fromLTRB(25, 20, 25, bottom),
                        child: AppButton(
                          key: const ValueKey('feeding_save'),
                          label: '저장',
                          backgroundColor: _green,
                          foregroundColor: Colors.white,
                          minHeight: 48,
                          textStyle: AppTypography.titleMedium.copyWith(
                            fontFamily: 'Jua',
                          ),
                          isLoading: _saving,
                          onPressed: _save,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _heading({required double horizontalPadding}) => Column(
    children: [
      const SizedBox(height: 13),
      Center(
        child: Container(
          key: const ValueKey('feeding_grabber'),
          width: 32,
          height: 4,
          decoration: BoxDecoration(
            color: _border,
            borderRadius: BorderRadius.circular(2),
          ),
        ),
      ),
      const SizedBox(height: 16),
      Padding(
        padding: EdgeInsets.symmetric(horizontal: horizontalPadding),
        child: _header(),
      ),
      const SizedBox(height: 16),
    ],
  );

  Widget _header() => Row(
    key: const ValueKey('feeding_header'),
    children: [
      Expanded(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Semantics(header: true, child: Text('기록 추가', style: _title)),
            Text(_isDesignPreview ? '욱이 · 10월 20일' : '급여 기록', style: _caption),
          ],
        ),
      ),
      RecordTouchTarget(
        key: const ValueKey('feeding_close'),
        label: '닫기',
        alignment: Alignment.centerRight,
        onTap: () => Navigator.of(context).pop(),
        child: AppGlassSurface(
          borderRadius: BorderRadius.circular(AppRadius.full),
          child: SizedBox.square(
            dimension: 36,
            child: Center(
              child: SizedBox.square(
                dimension: 16,
                child: SvgPicture.asset(
                  'assets/icons/species_picker_close.svg',
                ),
              ),
            ),
          ),
        ),
      ),
    ],
  );

  Widget _recordTypes() => RecordTypeTabs(
    prefix: 'feeding',
    selectedIndex: 0,
    onSelected: _selectRecordType,
  );

  Widget _foodChoices() => Opacity(
    key: const ValueKey('feeding_food_opacity'),
    opacity: _didNotEat ? .4 : 1,
    child: Column(
      key: const ValueKey('feeding_food_choices'),
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('먹이', style: _caption.copyWith(color: _secondary)),
        const SizedBox(height: 1),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final (index, food) in _foods.indexed)
              RecordTouchTarget(
                key: ValueKey('feeding_food_$index'),
                label: food,
                selected: _food == index,
                enabled: !_didNotEat,
                onTap: () => _inputChanged(() => _food = index),
                child: AppGlassSurface(
                  key: ValueKey('feeding_food_${index}_surface'),
                  borderRadius: BorderRadius.circular(AppRadius.full),
                  gradient: _food == index
                      ? const LinearGradient(
                          colors: [Colors.white, Colors.white],
                        )
                      : AppColors.glassSoftGradient,
                  borderColor: _food == index ? _selectedBorder : Colors.white,
                  boxShadow: _food == index ? _selectedShadow : const [],
                  padding: EdgeInsets.symmetric(
                    horizontal: _food == index ? 13 : 15,
                    vertical: 7,
                  ),
                  child: Text(
                    food,
                    style: _label.copyWith(
                      color: _food == index ? _ink : _secondary,
                    ),
                  ),
                ),
              ),
          ],
        ),
      ],
    ),
  );

  Widget _quantityControl() => Opacity(
    key: const ValueKey('feeding_quantity_opacity'),
    opacity: _didNotEat ? .4 : 1,
    child: AppGlassSurface(
      key: const ValueKey('feeding_quantity'),
      borderRadius: BorderRadius.circular(22),
      gradient: AppColors.glassSoftGradient,
      padding: const EdgeInsets.fromLTRB(19, 2, 4, 2),
      child: Wrap(
        alignment: WrapAlignment.spaceBetween,
        crossAxisAlignment: WrapCrossAlignment.center,
        spacing: 12,
        runSpacing: 8,
        children: [
          Text('수량', style: _body),
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              _stepperButton(
                'decrease',
                '수량 줄이기',
                'feeding_minus.svg',
                () =>
                    _inputChanged(() => _quantity = math.max(0, _quantity - 1)),
              ),
              const SizedBox(width: 7),
              Semantics(
                label: '수량 ${_didNotEat ? 0 : _quantity}마리',
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.baseline,
                  textBaseline: TextBaseline.alphabetic,
                  children: [
                    Text(
                      '${_didNotEat ? 0 : _quantity}',
                      key: const ValueKey('feeding_quantity_value'),
                      style: _title,
                    ),
                    const SizedBox(width: 2),
                    Text('마리', style: _label),
                  ],
                ),
              ),
              const SizedBox(width: 7),
              _stepperButton(
                'increase',
                '수량 늘리기',
                'feeding_plus.svg',
                () => _inputChanged(() => _quantity++),
              ),
            ],
          ),
        ],
      ),
    ),
  );

  Widget _stepperButton(
    String id,
    String label,
    String asset,
    VoidCallback onTap,
  ) => RecordTouchTarget(
    key: ValueKey('feeding_$id'),
    label: label,
    enabled: !_didNotEat,
    onTap: onTap,
    child: Container(
      width: 30,
      height: 30,
      alignment: Alignment.center,
      decoration: const BoxDecoration(
        color: Colors.white,
        shape: BoxShape.circle,
      ),
      child: SvgPicture.asset('assets/icons/$asset'),
    ),
  );

  Widget _refusedControl() => RecordTouchTarget(
    key: const ValueKey('feeding_not_eaten'),
    label: _didNotEat
        ? '안 먹음, 수량 0 표시. 실제 기록은 저장되지 않습니다.'
        : '안 먹음, 체크하면 다음 급여일 계산에서 빠져요',
    toggled: _didNotEat,
    onTap: () => _inputChanged(() => _didNotEat = !_didNotEat),
    child: AppGlassSurface(
      key: const ValueKey('feeding_not_eaten_surface'),
      borderRadius: BorderRadius.circular(22),
      gradient: AppColors.glassSoftGradient,
      padding: const EdgeInsets.fromLTRB(19, 13, 13, 13),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('안 먹음', style: _body),
                Text(
                  _didNotEat
                      ? '안 먹음으로 기록하면 수량은 0으로 저장돼요'
                      : '체크하면 다음 급여일 계산에서 빠져요',
                  style: _caption,
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          if (_didNotEat)
            // Original 3x Figma export preserves the SVG's unsupported filter.
            Image.asset(
              'assets/images/feeding_switch_on.png',
              width: 40,
              height: 24,
              filterQuality: FilterQuality.high,
              excludeFromSemantics: true,
            )
          else
            SvgPicture.asset('assets/icons/feeding_switch_off.svg'),
        ],
      ),
    ),
  );
}
