import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:dio/dio.dart';

import '../../../core/design_system/design_system.dart';
import '../../../core/design_system/widgets/app_glass_surface.dart';
import '../../../core/network/app_api_scope.dart';
import 'pet_hatching_date_sheet.dart';
import 'pet_photo_add_sheet.dart';
import 'pet_species_picker_sheet.dart';
import '../data/species_repository.dart';
import '../data/animal_repository.dart';
import '../../../core/network/api_exception.dart';
import '../domain/species.dart';
import 'animal_list_screen.dart';

enum PetGender { male, female, unspecified }

typedef PetDatePicker =
    Future<DateTime?> Function(BuildContext context, DateTime? currentDate);

class PetRegistrationScreen extends StatefulWidget {
  const PetRegistrationScreen({
    this.datePicker,
    this.speciesRepository,
    this.onSpeciesSelected,
    super.key,
  }) : _photoPreview = false,
       _validationPreview = false,
       _hatchingDatePreview = false,
       _designPreview = false;

  /// Keeps the standalone design preview independent of app API configuration.
  const PetRegistrationScreen.preview({super.key})
    : datePicker = null,
      speciesRepository = null,
      onSpeciesSelected = null,
      _photoPreview = false,
      _validationPreview = false,
      _hatchingDatePreview = false,
      _designPreview = true;

  /// Independent Debug target uses Figma examples without saving any pet.
  const PetRegistrationScreen.photoAddPreview({super.key})
    : datePicker = null,
      speciesRepository = null,
      onSpeciesSelected = null,
      _validationPreview = false,
      _photoPreview = true,
      _hatchingDatePreview = false,
      _designPreview = false;

  /// Figma samples are confined to this independent Debug preview.
  const PetRegistrationScreen.hatchingDatePreview({super.key})
    : datePicker = null,
      speciesRepository = null,
      onSpeciesSelected = null,
      _validationPreview = false,
      _photoPreview = false,
      _hatchingDatePreview = true,
      _designPreview = false;

  /// Figma 03-0: local validation only; never submits registration data.
  const PetRegistrationScreen.validationPreview({super.key})
    : datePicker = null,
      speciesRepository = null,
      onSpeciesSelected = null,
      _photoPreview = false,
      _hatchingDatePreview = false,
      _validationPreview = true,
      _designPreview = false;

  final PetDatePicker? datePicker;
  final bool _designPreview;
  final SpeciesRepository? speciesRepository;
  final ValueChanged<SpeciesSelection>? onSpeciesSelected;
  final bool _photoPreview;
  final bool _hatchingDatePreview;
  final bool _validationPreview;

  @override
  State<PetRegistrationScreen> createState() => _PetRegistrationScreenState();
}

class _PetRegistrationScreenState extends State<PetRegistrationScreen> {
  static const _backgroundColor = Color(0xFFFAF7F0);
  static const _primaryTextColor = Color(0xFF2B2A26);
  static const _secondaryTextColor = Color(0xFF6B675E);
  static const _tertiaryTextColor = Color(0xFF736E65);
  static const _dangerColor = Color(0xFFB23B30);
  static const _saveColor = Color(0xFF2F6B57);
  static const _fontFamily = 'Jua';

  static const _titleStyle = TextStyle(
    fontFamily: _fontFamily,
    fontSize: 14,
    height: 20 / 14,
    letterSpacing: -0.2,
    color: _primaryTextColor,
  );
  static const _fieldStyle = TextStyle(
    fontFamily: _fontFamily,
    fontSize: 13,
    height: 19 / 13,
    letterSpacing: -0.1,
    color: _primaryTextColor,
  );
  static const _labelStyle = TextStyle(
    fontFamily: _fontFamily,
    fontSize: 12,
    height: 16 / 12,
    color: _secondaryTextColor,
  );
  static const _requiredStyle = TextStyle(
    fontFamily: _fontFamily,
    fontSize: 11,
    height: 14 / 11,
    letterSpacing: -0.1,
    color: _dangerColor,
  );
  static const _captionStyle = TextStyle(
    fontFamily: _fontFamily,
    fontSize: 11,
    height: 14 / 11,
    color: _tertiaryTextColor,
  );
  static const _saveStyle = TextStyle(
    fontFamily: _fontFamily,
    fontSize: 14,
    height: 20 / 14,
    letterSpacing: -0.2,
  );

  final _nameController = TextEditingController();
  final _morphController = TextEditingController();
  final _feedingCycleController = TextEditingController();
  final _memoController = TextEditingController();

  PetGender _gender = PetGender.unspecified;
  HatchingDateSelection? _hatchingDate;
  String? _species;
  SpeciesSelection? _speciesSelection;
  String? _nameError;
  String? _speciesError;
  String? _feedingCycleError;
  bool _submitting = false;
  int? _createdAnimalId;
  bool _registrationOutcomeUnknown = false;
  CancelToken? _registrationCancel;
  bool get _isDesignPreview =>
      widget._designPreview ||
      widget._photoPreview ||
      widget._validationPreview ||
      widget._hatchingDatePreview;
  bool get _validationPreview => kDebugMode && widget._validationPreview;
  bool get _previewValid {
    final cycle = int.tryParse(_feedingCycleController.text);
    return _nameController.text.trim().isNotEmpty &&
        _species != null &&
        cycle != null &&
        cycle >= 1 &&
        cycle <= 60;
  }

  @override
  void initState() {
    super.initState();
    if (_validationPreview) {
      _species = '레오파드 게코';
      _morphController.text = '탠저린 · 꼬리 재생';
      _gender = PetGender.male;
      _hatchingDate = const HatchingDateSelection(
        year: 2024,
        month: 7,
        day: 12,
      );
      _feedingCycleController.text = '75';
      _memoController.text = '온순함, 손에 잘 올라옴';
      _feedingCycleError = '1~60일 사이로 입력해 주세요';
    }
    if (kDebugMode && (widget._photoPreview || widget._hatchingDatePreview)) {
      _nameController.text = '욱이';
      _species = '레오파드 게코';
      _morphController.text = '탠저린 · 꼬리 재생';
      _gender = PetGender.male;
      _hatchingDate = const HatchingDateSelection(
        year: 2024,
        month: 7,
        day: 12,
      );
      _feedingCycleController.text = '4';
      _memoController.text = '온순함, 손에 잘 올라옴';
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        if (widget._photoPreview) {
          showPetPhotoAddSheet(context);
        } else {
          _pickHatchingDate();
        }
      });
    }
  }

  @override
  void dispose() {
    _registrationCancel?.cancel('Registration screen disposed.');
    _nameController.dispose();
    _morphController.dispose();
    _feedingCycleController.dispose();
    _memoController.dispose();
    super.dispose();
  }

  void _showMessage(String message) {
    final messenger = ScaffoldMessenger.of(context);
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  Future<HatchingDateSelection?> _showDatePicker(
    BuildContext context,
    HatchingDateSelection? currentDate,
  ) => showPetHatchingDateSheet(context: context, initialValue: currentDate);

  Future<void> _pickHatchingDate() async {
    FocusScope.of(context).unfocus();
    final legacyPicker = widget.datePicker;
    final HatchingDateSelection? selected;
    if (legacyPicker != null) {
      final date = await legacyPicker(context, _hatchingDate?.exactDate);
      selected = date == null ? null : HatchingDateSelection.fromDate(date);
    } else {
      selected = await _showDatePicker(context, _hatchingDate);
    }
    if (!mounted || selected == null) return;
    setState(() => _hatchingDate = selected);
  }

  Future<void> _pickSpecies() async {
    final repository =
        widget.speciesRepository ??
        (widget._designPreview ||
                widget._photoPreview ||
                widget._validationPreview ||
                widget._hatchingDatePreview
            ? null
            : AppApiScope.speciesOf(context));
    if (repository != null) {
      final selected = await showServiceSpeciesPicker(
        context: context,
        repository: repository,
        initialSelection: _speciesSelection,
      );
      if (!mounted || selected == null) return;
      setState(() {
        _speciesSelection = selected;
        _species = selected.name;
        _speciesError = null;
      });
      widget.onSpeciesSelected?.call(selected);
      return;
    }
    final selected = await showPetSpeciesPicker(
      context: context,
      initialValue: _species,
    );
    if (!mounted || selected == null) return;
    setState(() {
      _species = selected;
      _speciesError = null;
    });
  }

  Future<void> _handleSave() async {
    if (_submitting ||
        _createdAnimalId != null ||
        _registrationOutcomeUnknown) {
      return;
    }
    if (_validationPreview) {
      _showMessage('UI 미리보기입니다. 실제 개체는 등록되지 않았습니다.');
      return;
    }
    final cycle = int.tryParse(_feedingCycleController.text);
    setState(() {
      _nameError = _nameController.text.trim().isEmpty ? '이름을 입력해 주세요.' : null;
      _speciesError = _species == null ? '종을 선택해 주세요.' : null;
      _feedingCycleError = _feedingCycleController.text.isEmpty
          ? '급여 주기를 입력해 주세요.'
          : cycle == null || cycle <= 0
          ? '1 이상의 숫자를 입력해 주세요.'
          : null;
    });
    if (_nameError != null ||
        _speciesError != null ||
        _feedingCycleError != null) {
      _showMessage('저장 기능은 준비 중입니다.');
      return;
    }
    final repository = _isDesignPreview ? null : AppApiScope.animalsOf(context);
    if (repository != null) {
      if (cycle! > 60) {
        setState(() => _feedingCycleError = '1~60일 사이로 입력해 주세요');
        return;
      }
      if (!repository.canCreate) {
        _showMessage('개체 등록은 로그인 연결 후 사용할 수 있습니다. 입력 내용은 유지됩니다.');
        return;
      }
      final selected = _speciesSelection;
      if (selected == null) {
        _showMessage('종을 다시 선택해 주세요.');
        return;
      }
      if (_hatchingDate != null && _hatchingDate!.exactDate == null) {
        _showMessage('서버 등록에는 정확한 해칭일이 필요합니다. 일자를 선택하거나 해칭일을 비워 주세요.');
        return;
      }
      final AnimalCreateRequest request;
      try {
        request = AnimalCreateRequest(
          name: _nameController.text,
          species: selected,
          feedIntervalDays: cycle,
          sex: switch (_gender) {
            PetGender.male => AnimalSex.male,
            PetGender.female => AnimalSex.female,
            PetGender.unspecified => AnimalSex.unknown,
          },
          hatchDate: _hatchingDate?.exactDate,
          morph: _morphController.text,
          memo: _memoController.text,
        );
      } on ArgumentError {
        _showMessage('입력값과 해칭일을 확인해 주세요.');
        return;
      }
      FocusScope.of(context).unfocus();
      final token = CancelToken();
      _registrationCancel = token;
      final listController = AppApiScope.animalListOf(context);
      final session = listController?.sessionIdentity;
      setState(() => _submitting = true);
      try {
        final created = await repository.create(request, cancelToken: token);
        if (!mounted || token.isCancelled) return;
        if (listController != null &&
            !identical(session, listController.sessionIdentity)) {
          return;
        }
        setState(() => _createdAnimalId = created.id);
        if (listController != null) {
          unawaited(
            listController.registrationCreated(created.id, session: session),
          );
        }
        _showMessage('개체가 등록되었습니다. 사진 연결은 아직 준비 중입니다.');
      } on AnimalAuthenticationRequired {
        if (mounted) _showMessage('로그인이 필요합니다. 입력 내용은 유지됩니다.');
      } catch (error) {
        if (!mounted || token.isCancelled) return;
        // No idempotency key exists in this API. A lost response may hide a
        // successful POST; do not invite a second registration in this form.
        final rejected =
            error is ApiException &&
            error.statusCode != null &&
            error.statusCode! >= 400 &&
            error.statusCode! < 500 &&
            error.statusCode != 408;
        if (!rejected) _registrationOutcomeUnknown = true;
        _showMessage(
          error is ApiException && error.isUnauthorized
              ? '로그인이 필요합니다. 입력 내용은 유지됩니다.'
              : rejected
              ? '등록하지 못했습니다. 입력 내용을 확인한 뒤 다시 시도해 주세요.'
              : '등록 결과를 확인하지 못했습니다. 입력 내용은 유지됩니다. 다시 시도하기 전 등록 여부를 확인해 주세요.',
        );
      } finally {
        if (mounted) setState(() => _submitting = false);
      }
      return;
    }
    FocusScope.of(context).unfocus();
    ScaffoldMessenger.of(context).hideCurrentSnackBar();
    await showPetPhotoAddSheet(context);
  }

  String? get _formattedDate => _hatchingDate?.label;

  @override
  Widget build(BuildContext context) {
    const overlayStyle = SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.dark,
      statusBarBrightness: Brightness.light,
      systemNavigationBarColor: _backgroundColor,
      systemNavigationBarDividerColor: _backgroundColor,
      systemNavigationBarIconBrightness: Brightness.dark,
    );
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: overlayStyle,
      child: Scaffold(
        key: const ValueKey('pet_registration_screen'),
        backgroundColor: _backgroundColor,
        body: Stack(
          fit: StackFit.expand,
          children: [
            Positioned(
              top: 0,
              left: 0,
              right: 0,
              height: _validationPreview ? 1014 : 844,
              child: IgnorePointer(
                child: ExcludeSemantics(
                  child: Image.asset(
                    _validationPreview
                        ? 'assets/images/registration_validation_background.png'
                        : 'assets/images/pet_registration_background.png',
                    key: const ValueKey('pet_registration_background'),
                    fit: BoxFit.fill,
                    filterQuality: FilterQuality.high,
                  ),
                ),
              ),
            ),
            SafeArea(
              child: Stack(
                children: [
                  Positioned.fill(
                    child: SingleChildScrollView(
                      key: const ValueKey('pet_registration_scroll_view'),
                      keyboardDismissBehavior:
                          ScrollViewKeyboardDismissBehavior.onDrag,
                      padding: EdgeInsets.fromLTRB(
                        AppSpacing.x6,
                        _validationPreview
                            ? (58 - MediaQuery.paddingOf(context).top).clamp(
                                4.0,
                                58.0,
                              )
                            : AppSpacing.x1,
                        AppSpacing.x6,
                        128,
                      ),
                      child: Center(
                        child: ConstrainedBox(
                          constraints: const BoxConstraints(maxWidth: 342),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              _buildNavigationBar(),
                              SizedBox(height: _validationPreview ? 20 : 14),
                              AppTextField(
                                key: const ValueKey('pet_name_field'),
                                label: '이름',
                                controller: _nameController,
                                labelSpacing: _validationPreview ? 6 : 8,
                                hintText: '이름을 입력해 주세요',
                                errorText: _nameError,
                                isRequired: true,
                                maxLength: 30,
                                showCounter: true,
                                minHeight: 44,
                                textInputAction: TextInputAction.next,
                                textStyle: _fieldStyle,
                                labelStyle: _labelStyle,
                                requiredStyle: _validationPreview
                                    ? _requiredStyle.copyWith(
                                        color: _primaryTextColor,
                                      )
                                    : _requiredStyle,
                                counterStyle: _captionStyle,
                                onChanged: (_) {
                                  if (_validationPreview) {
                                    setState(() {});
                                    return;
                                  }
                                  if (_nameError != null) {
                                    setState(() => _nameError = null);
                                  }
                                },
                              ),
                              SizedBox(height: _validationPreview ? 20 : 14),
                              _LabeledSelectionField(
                                key: const ValueKey('pet_species_field'),
                                requiredStyle: _validationPreview
                                    ? _requiredStyle.copyWith(
                                        color: _primaryTextColor,
                                      )
                                    : null,
                                label: '종',
                                value: _species,
                                hintText: '종을 선택해 주세요',
                                isRequired: true,
                                errorText: _speciesError,
                                onTap: _pickSpecies,
                              ),
                              SizedBox(height: _validationPreview ? 20 : 16),
                              AppTextField(
                                key: const ValueKey('pet_morph_field'),
                                label: '모프 / 특징',
                                controller: _morphController,
                                labelSpacing: _validationPreview ? 6 : 8,
                                hintText: '모프나 특징을 입력해 주세요',
                                maxLength: 40,
                                showCounter: true,
                                minHeight: 44,
                                textInputAction: TextInputAction.next,
                                textStyle: _fieldStyle,
                                labelStyle: _labelStyle,
                                counterStyle: _captionStyle,
                              ),
                              SizedBox(height: _validationPreview ? 20 : 16),
                              _GenderSelector(
                                selected: _gender,
                                onSelected: (gender) =>
                                    setState(() => _gender = gender),
                              ),
                              SizedBox(height: _validationPreview ? 20 : 16),
                              _LabeledSelectionField(
                                key: const ValueKey('pet_hatching_date_field'),
                                label: '해칭일',
                                value: _formattedDate,
                                hintText: '날짜를 선택해 주세요',
                                onTap: _pickHatchingDate,
                              ),
                              if (_validationPreview) ...[
                                const SizedBox(height: 6),
                                const Text('생후 2년 3개월', style: _captionStyle),
                              ],
                              SizedBox(height: _validationPreview ? 20 : 16),
                              AppTextField(
                                key: const ValueKey('pet_feeding_cycle_field'),
                                label: '급여 주기',
                                controller: _feedingCycleController,
                                labelSpacing: _validationPreview ? 6 : 8,
                                hintText: '숫자를 입력해 주세요',
                                errorText: _validationPreview
                                    ? null
                                    : _feedingCycleError,
                                isRequired: true,
                                minHeight: 44,
                                keyboardType: TextInputType.number,
                                textInputAction: TextInputAction.next,
                                inputFormatters: [
                                  FilteringTextInputFormatter.digitsOnly,
                                ],
                                textStyle: _fieldStyle,
                                labelStyle: _labelStyle,
                                requiredStyle: _validationPreview
                                    ? _requiredStyle.copyWith(
                                        color: _primaryTextColor,
                                      )
                                    : _requiredStyle,
                                suffixText: '일',
                                suffixStyle: _fieldStyle.copyWith(
                                  color: _secondaryTextColor,
                                ),
                                onChanged: (_) {
                                  if (_validationPreview) {
                                    final cycle = int.tryParse(
                                      _feedingCycleController.text,
                                    );
                                    setState(
                                      () => _feedingCycleError =
                                          cycle == null ||
                                              cycle < 1 ||
                                              cycle > 60
                                          ? '1~60일 사이로 입력해 주세요'
                                          : null,
                                    );
                                    return;
                                  }
                                  if (_feedingCycleError != null) {
                                    setState(() => _feedingCycleError = null);
                                  }
                                },
                              ),
                              const SizedBox(height: AppSpacing.x1),
                              Text(
                                _validationPreview
                                    ? (_feedingCycleError ??
                                          '1~60일 사이로 입력해 주세요')
                                    : '성체 기준이에요. 해칭 개체나 번식기라면 바꿔 주세요',
                                style:
                                    _validationPreview &&
                                        _feedingCycleError != null
                                    ? _captionStyle.copyWith(
                                        color: _dangerColor,
                                      )
                                    : _captionStyle,
                              ),
                              SizedBox(height: _validationPreview ? 20 : 16),
                              AppTextField(
                                key: const ValueKey('pet_memo_field'),
                                label: '메모',
                                controller: _memoController,
                                labelSpacing: _validationPreview ? 6 : 8,
                                hintText: '함께 기억할 내용을 적어 주세요',
                                maxLength: 300,
                                showCounter: true,
                                maxLines: 3,
                                minHeight: 84,
                                keyboardType: TextInputType.multiline,
                                textInputAction: TextInputAction.newline,
                                textStyle: _fieldStyle,
                                labelStyle: _labelStyle,
                                counterStyle: _captionStyle,
                              ),
                              SizedBox(height: _validationPreview ? 20 : 16),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                  Positioned(
                    left: AppSpacing.x6,
                    right: AppSpacing.x6,
                    bottom: _validationPreview ? 24 : AppSpacing.x1,
                    child: _buildFooter(),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFooter() {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (_registrationOutcomeUnknown &&
            AppApiScope.animalListOf(context) != null)
          TextButton(
            key: const ValueKey('registration_check_list'),
            onPressed: () async {
              final controller = AppApiScope.animalListOf(context)!;
              await controller.load(refresh: true);
              if (mounted) await openAnimalListScreen(context);
            },
            child: const Text('목록에서 등록 결과 확인'),
          ),
        Text(
          _validationPreview
              ? '이름·종·급여 주기를 채우면 저장할 수 있어요'
              : '저장하면 사진으로 캐릭터를 만들 수 있어요',
          key: const ValueKey('pet_registration_footer_message'),
          textAlign: TextAlign.center,
          style: _captionStyle,
        ),
        const SizedBox(height: AppSpacing.x2),
        Opacity(
          opacity: _validationPreview && !_previewValid ? 0.75 : 1,
          child: AppButton(
            key: const ValueKey('pet_registration_save_button'),
            label: '저장',
            isLoading: _submitting,
            backgroundColor: _saveColor,
            textStyle: _saveStyle,
            onPressed:
                (_validationPreview && !_previewValid) ||
                    _createdAnimalId != null ||
                    _registrationOutcomeUnknown
                ? null
                : _handleSave,
          ),
        ),
      ],
    );
  }

  Widget _buildNavigationBar() {
    return SizedBox(
      key: const ValueKey('pet_registration_navigation_bar'),
      height: 44,
      child: Stack(
        alignment: Alignment.center,
        children: [
          Align(
            alignment: Alignment.centerLeft,
            child: Semantics(
              button: true,
              label: '뒤로가기',
              child: SizedBox.square(
                key: const ValueKey('pet_registration_back_button'),
                dimension: 44,
                child: Material(
                  color: Colors.transparent,
                  borderRadius: BorderRadius.circular(AppRadius.full),
                  child: InkWell(
                    borderRadius: BorderRadius.circular(AppRadius.full),
                    onTap: () => Navigator.maybePop(context),
                    child: Center(
                      child: IgnorePointer(
                        child: AppGlassSurface(
                          borderRadius: BorderRadius.circular(AppRadius.full),
                          child: SizedBox.square(
                            dimension: 36,
                            child: Center(
                              child: SvgPicture.asset(
                                'assets/icons/chevron_left.svg',
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
          const Text('새 친구 등록', style: _titleStyle),
        ],
      ),
    );
  }
}

class _LabeledSelectionField extends StatelessWidget {
  const _LabeledSelectionField({
    required this.label,
    required this.value,
    required this.hintText,
    required this.onTap,
    this.isRequired = false,
    this.requiredStyle,
    this.errorText,
    super.key,
  });

  final String label;
  final String? value;
  final String hintText;
  final VoidCallback onTap;
  final bool isRequired;
  final TextStyle? requiredStyle;
  final String? errorText;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            const SizedBox.shrink(),
            Text(label, style: _PetRegistrationScreenState._labelStyle),
            if (isRequired) ...[
              const SizedBox(width: 3),
              Text(
                '필수',
                style:
                    requiredStyle ?? _PetRegistrationScreenState._requiredStyle,
              ),
            ],
          ],
        ),
        const SizedBox(height: 6),
        Semantics(
          button: true,
          label: label,
          value: value ?? hintText,
          child: AppGlassSurface(
            borderRadius: BorderRadius.circular(AppRadius.md),
            borderColor: errorText == null
                ? Colors.white
                : _PetRegistrationScreenState._dangerColor,
            child: Material(
              color: Colors.transparent,
              child: InkWell(
                borderRadius: BorderRadius.circular(AppRadius.md),
                onTap: onTap,
                child: ConstrainedBox(
                  constraints: const BoxConstraints(minHeight: 44),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: Row(
                      children: [
                        Expanded(
                          child: Text(
                            value ?? hintText,
                            style: _PetRegistrationScreenState._fieldStyle
                                .copyWith(
                                  color: value == null
                                      ? _PetRegistrationScreenState
                                            ._tertiaryTextColor
                                      : _PetRegistrationScreenState
                                            ._primaryTextColor,
                                ),
                          ),
                        ),
                        const SizedBox(width: 6),
                        SvgPicture.asset(
                          'assets/icons/pet_registration_chevron_right_a.svg',
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
        if (errorText != null) ...[
          const SizedBox(height: AppSpacing.x1),
          Text(
            errorText!,
            style: _PetRegistrationScreenState._captionStyle.copyWith(
              color: _PetRegistrationScreenState._dangerColor,
            ),
          ),
        ],
      ],
    );
  }
}

class _GenderSelector extends StatelessWidget {
  const _GenderSelector({required this.selected, required this.onSelected});

  final PetGender selected;
  final ValueChanged<PetGender> onSelected;

  static const _labels = {
    PetGender.male: '수컷',
    PetGender.female: '암컷',
    PetGender.unspecified: '미구분',
  };

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        const Text('성별', style: _PetRegistrationScreenState._labelStyle),
        const SizedBox(height: 6),
        AppGlassSurface(
          borderRadius: BorderRadius.circular(AppRadius.full),
          gradient: AppColors.glassSoftGradient,
          padding: const EdgeInsets.all(3),
          child: Row(
            children: PetGender.values
                .map((gender) {
                  final isSelected = gender == selected;
                  return Expanded(
                    child: Semantics(
                      selected: isSelected,
                      button: true,
                      child: Material(
                        color: isSelected ? Colors.white : Colors.transparent,
                        borderRadius: BorderRadius.circular(AppRadius.full),
                        elevation: isSelected ? 2 : 0,
                        shadowColor: const Color(0x1A3D2E1F),
                        child: InkWell(
                          key: ValueKey('pet_gender_${gender.name}'),
                          borderRadius: BorderRadius.circular(AppRadius.full),
                          onTap: () => onSelected(gender),
                          child: Padding(
                            padding: const EdgeInsets.symmetric(vertical: 8),
                            child: Text(
                              _labels[gender]!,
                              textAlign: TextAlign.center,
                              style: _PetRegistrationScreenState._labelStyle
                                  .copyWith(
                                    color: isSelected
                                        ? _PetRegistrationScreenState
                                              ._primaryTextColor
                                        : _PetRegistrationScreenState
                                              ._tertiaryTextColor,
                                  ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  );
                })
                .toList(growable: false),
          ),
        ),
      ],
    );
  }
}
