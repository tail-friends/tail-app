import 'dart:math' as math;
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_svg/flutter_svg.dart';
import '../../../core/design_system/design_system.dart';
import '../../../core/design_system/widgets/app_glass_surface.dart';
import '../../auth/presentation/login_screen.dart';
import 'pet_species_picker_sheet.dart';
import 'pet_hatching_date_sheet.dart';
import '../../../core/network/app_api_scope.dart';
import '../data/animal_update_request.dart';
import '../domain/animal_detail.dart';
import '../domain/species.dart';
import 'animal_update_controller.dart';
import 'animal_delete_controller.dart';

const petDeleteScreenPreviewNotice =
    '이 화면은 Figma 디자인 미리보기입니다. 욱이·기록 32개·사진·일정과 모든 수정 폼 값은 정적 예시입니다. 삭제 확인 카드는 시안이며 실제 개체·사진·일정·기록 삭제나 정보 저장은 실행되지 않습니다.';
final _openNavigators = Expando<bool>();
Future<void> showPetDeleteScreenPreview(BuildContext context) async {
  if (!kDebugMode || !context.mounted) return;
  final nav = Navigator.of(context);
  if (_openNavigators[nav] == true) return;
  _openNavigators[nav] = true;
  try {
    final accepted = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        title: const Text('디자인 미리보기'),
        scrollable: true,
        content: const Text(petDeleteScreenPreviewNotice),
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
    if (accepted != true || !context.mounted || !nav.mounted) return;
    final route = MaterialPageRoute<void>(
      builder: (_) => const PetDeleteScreen.preview(),
    );
    await nav.push(route);
    await route.completed;
  } finally {
    _openNavigators[nav] = false;
  }
}

class PetDeleteScreen extends StatefulWidget {
  const PetDeleteScreen.preview({super.key})
    : _editable = false,
      controller = null,
      deleteController = null,
      initialDays = null;
  const PetDeleteScreen.infoEditPreview({super.key})
    : _editable = true,
      controller = null,
      deleteController = null,
      initialDays = null;
  const PetDeleteScreen.service({
    required this.controller,
    this.initialDays,
    super.key,
  }) : _editable = true,
       deleteController = null;
  const PetDeleteScreen.deleteService({
    required this.deleteController,
    super.key,
  }) : _editable = false,
       controller = null,
       initialDays = null;
  final AnimalUpdateController? controller;
  final AnimalDeleteController? deleteController;
  final int? initialDays;
  final bool _editable;
  @override
  State<PetDeleteScreen> createState() => _PreviewState();
}

class _PreviewState extends State<PetDeleteScreen> {
  final _messenger = GlobalKey<ScaffoldMessengerState>();
  bool _leaving = false;
  bool _confirmation = true, _busy = false;
  bool _picking = false;
  String _gender = '수컷';
  String _species = '레오파드 게코';
  HatchingDateSelection? _date = const HatchingDateSelection(
    year: 2024,
    month: 7,
    day: 12,
  );
  final _fields = <String, TextEditingController>{};
  SpeciesSelection? _selectedSpecies;
  AnimalSex? _sex;
  bool get _deleting => widget.deleteController != null;
  bool get _service => widget.controller != null || _deleting;
  bool get _operationBusy =>
      widget.controller?.busy == true || widget.deleteController?.busy == true;
  AnimalDetail get _detail =>
      widget.controller?.original ?? widget.deleteController!.detail;
  @override
  void initState() {
    super.initState();
    if (widget._editable) {
      _confirmation = false;
      for (final entry in {
        '이름': '욱이',
        '모프 / 특징': '탠저린 · 꼬리 재생',
        '급여 주기': '4',
        '메모': '온순함, 손에 잘 올라옴',
      }.entries) {
        _fields[entry.key] = TextEditingController(text: entry.value);
      }
      if (_service) {
        _loadOriginal();
        if (widget.initialDays != null) {
          _fields['급여 주기']!.text = '${widget.initialDays}';
        }
      }
    }
    if (_deleting) _loadOriginal();
  }

  void _loadOriginal() {
    final d = _detail;
    if (widget._editable) {
      _fields['이름']!.text = d.name;
      _fields['모프 / 특징']!.text = d.morph ?? '';
      _fields['급여 주기']!.text = '${d.feedIntervalDays}';
      _fields['메모']!.text = d.memo ?? '';
    }
    _species = d.species;
    _selectedSpecies = null;
    _sex = d.sex;
    _gender = switch (d.sex) {
      AnimalSex.male => '수컷',
      AnimalSex.female => '암컷',
      AnimalSex.unknown => '미구분',
      null => '',
    };
    _date = d.hatchDate == null
        ? null
        : HatchingDateSelection.fromDate(DateTime.parse(d.hatchDate!));
  }

  Future<void> _saveService() async {
    final c = widget.controller!;
    if (!c.canSubmit) return;
    if (_date != null && _date!.exactDate == null) {
      _notice('서버 저장에는 정확한 해칭일이 필요합니다. 날짜를 선택해 주세요.');
      return;
    }
    try {
      final days = int.tryParse(_fields['급여 주기']!.text);
      if (days == null) throw ArgumentError();
      final request = AnimalUpdateRequest.changes(
        original: c.original,
        name: _fields['이름']!.text,
        morph: _fields['모프 / 특징']!.text,
        memo: _fields['메모']!.text,
        feedIntervalDays: days,
        species: _selectedSpecies,
        sex: _sex,
        hatchDate: _date?.exactDate,
      );
      if (request.isEmpty) {
        _notice('변경된 내용이 없습니다.');
        return;
      }
      await c.save(request);
      if (mounted &&
          c.phase != AnimalUpdatePhase.saved &&
          c.phase != AnimalUpdatePhase.signedOut) {
        _notice(switch (c.phase) {
          AnimalUpdatePhase.invalid => '입력값을 확인해 주세요. 입력 내용은 유지됩니다.',
          AnimalUpdatePhase.forbidden => '이 개체를 수정할 권한이 없습니다.',
          AnimalUpdatePhase.notFound => '삭제되었거나 접근할 수 없는 개체입니다.',
          _ => '서버 반영 여부를 확인하지 못했습니다. 위쪽에서 서버 내용을 다시 확인해 주세요.',
        });
      }
    } on ArgumentError {
      _notice('이름, 글자 수, 급여 주기(1–60일), 해칭일을 확인해 주세요.');
    }
  }

  @override
  void dispose() {
    for (final controller in _fields.values) {
      controller.dispose();
    }
    super.dispose();
  }

  Future<void> _pick(String label) async {
    if (_picking || (_service && widget.controller!.busy)) return;
    _picking = true;
    FocusScope.of(context).unfocus();
    try {
      if (label == '종') {
        if (_service) {
          final repo = AppApiScope.speciesOf(context);
          if (repo == null) {
            _notice('종 목록을 불러올 수 없습니다.');
            return;
          }
          final value = await showServiceSpeciesPicker(
            context: context,
            repository: repo,
            initialSelection: _selectedSpecies,
          );
          if (mounted && value != null && widget.controller!.canSubmit) {
            setState(() {
              _selectedSpecies = value;
              _species = value.name;
            });
          }
          return;
        }
        final value = await showPetSpeciesPicker(
          context: context,
          initialValue: _species,
        );
        if (mounted && value != null) setState(() => _species = value);
      } else {
        final value = await showPetHatchingDateSheet(
          context: context,
          initialValue: _date,
        );
        if (mounted &&
            value != null &&
            (!_service || widget.controller!.canSubmit)) {
          setState(() => _date = value);
        }
      }
    } finally {
      _picking = false;
    }
  }

  TextStyle _text(double size, [Color color = const Color(0xFF2B2A26)]) =>
      AppTypography.bodyRegular.copyWith(
        fontFamily: 'Jua',
        fontSize: size,
        height:
            (size == 11
                ? 14
                : size == 13
                ? 19
                : size == 14
                ? 20
                : size == 16
                ? 22
                : size + 4) /
            size,
        color: color,
        letterSpacing: size == 14 ? -0.2 : 0,
      );
  void _notice([String message = '아직 연결되지 않은 디자인 미리보기 기능입니다.']) {
    _messenger.currentState
      ?..removeCurrentSnackBar()
      ..showSnackBar(
        SnackBar(behavior: SnackBarBehavior.floating, content: Text(message)),
      );
  }

  void _back() {
    if (_operationBusy) {
      _notice('요청 결과를 확인 중입니다. 잠시 기다려 주세요.');
      return;
    }
    if (_leaving) return;
    _leaving = true;
    _messenger.currentState?.removeCurrentSnackBar();
    final nav = Navigator.of(context);
    if (nav.canPop()) {
      nav.pop();
    } else {
      nav.pushReplacement<void, void>(
        MaterialPageRoute(builder: (_) => const LoginScreen()),
      );
    }
  }

  Widget _glass(
    Widget child, {
    EdgeInsetsGeometry padding = EdgeInsets.zero,
    double radius = 22,
    Gradient? gradient,
  }) => AppGlassSurface(
    borderRadius: BorderRadius.circular(radius),
    padding: padding,
    gradient: gradient ?? AppColors.glassSoftGradient,
    child: child,
  );
  Widget _pill(
    String label,
    VoidCallback action, {
    bool selected = false,
    Key? key,
  }) => Semantics(
    button: true,
    selected: selected,
    label: label,
    onTap: action,
    excludeSemantics: true,
    child: Material(
      color: Colors.transparent,
      child: InkWell(
        key: key,
        onTap: action,
        borderRadius: BorderRadius.circular(999),
        child: ConstrainedBox(
          constraints: const BoxConstraints(minWidth: 44, minHeight: 44),
          child: Align(
            alignment: Alignment.topCenter,
            widthFactor: 1,
            heightFactor: 1,
            child: AppGlassSurface(
              borderRadius: BorderRadius.circular(999),
              gradient: selected
                  ? const LinearGradient(colors: [Colors.white, Colors.white])
                  : AppColors.glassStrongGradient,
              borderColor: selected ? const Color(0xE6E6E1D6) : Colors.white,
              boxShadow: selected
                  ? const [
                      BoxShadow(
                        color: Color(0x193D2E1F),
                        offset: Offset(0, 2),
                        blurRadius: 8,
                      ),
                    ]
                  : const [],
              padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 8),
              child: Text(
                label,
                style: _text(
                  12,
                  selected ? const Color(0xFF2B2A26) : const Color(0xFF6B675E),
                ),
              ),
            ),
          ),
        ),
      ),
    ),
  );
  Widget _character() => _glass(
    LayoutBuilder(
      builder: (context, box) {
        final avatar = Container(
          width: 56,
          height: 56,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: const Color(0xFF2F6B57),
            borderRadius: BorderRadius.circular(18),
          ),
          child: Text(
            _service ? _detail.name.characters.first : '욱',
            style: _text(15, Colors.white).copyWith(height: 19 / 15),
          ),
        );
        final info = Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('캐릭터', style: _text(11, const Color(0xFF736E65))),
            const SizedBox(height: 2),
            Text(
              _service ? '캐릭터 변경은 아직 연결되지 않았습니다.' : '게코 · 점박이',
              style: _text(13),
            ),
          ],
        );
        final edit = _pill(
          '캐릭터 수정',
          () => _notice(
            widget._editable || _service
                ? '캐릭터 수정 기능은 아직 연결되지 않았습니다.'
                : '이 화면의 수정 폼은 읽기 전용 디자인 예시입니다.',
          ),
          key: const ValueKey('character_edit'),
        );
        if (box.maxWidth >= 308 &&
            MediaQuery.textScalerOf(context).scale(13) <= 16) {
          return Row(
            children: [
              avatar,
              const SizedBox(width: 14),
              Expanded(child: info),
              edit,
            ],
          );
        }
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                avatar,
                const SizedBox(width: 14),
                Expanded(child: info),
              ],
            ),
            const SizedBox(height: 10),
            Align(alignment: Alignment.centerRight, child: edit),
          ],
        );
      },
    ),
    padding: const EdgeInsets.all(17),
  );

  Widget _header() => ConstrainedBox(
    key: const ValueKey('header'),
    constraints: const BoxConstraints(minHeight: 44),
    child: Row(
      children: [
        Semantics(
          button: true,
          label: '뒤로가기',
          onTap: _back,
          excludeSemantics: true,
          child: GestureDetector(
            key: const ValueKey('back'),
            behavior: HitTestBehavior.opaque,
            onTap: _back,
            child: SizedBox.square(
              dimension: 44,
              child: Align(
                alignment: Alignment.centerLeft,
                child: _glass(
                  SizedBox.square(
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
                  radius: 999,
                ),
              ),
            ),
          ),
        ),
        Expanded(
          child: Semantics(
            header: true,
            child: Text('정보 수정', textAlign: TextAlign.center, style: _text(14)),
          ),
        ),
        const SizedBox(width: 44),
      ],
    ),
  );
  Widget _serviceStatus() {
    if (_deleting) return _deleteStatus();
    final c = widget.controller!;
    final label = switch (c.phase) {
      AnimalUpdatePhase.saving => '수정 내용을 저장하는 중입니다.',
      AnimalUpdatePhase.invalid => '입력값을 확인해 주세요. 기존 입력은 유지됩니다.',
      AnimalUpdatePhase.forbidden => '이 개체를 수정할 권한이 없습니다.',
      AnimalUpdatePhase.notFound => '삭제되었거나 접근할 수 없는 개체입니다.',
      AnimalUpdatePhase.uncertain =>
        '서버 반영 여부를 확인하지 못했습니다. 다시 저장하기 전에 서버 내용을 조회해 주세요.',
      AnimalUpdatePhase.checking => '서버 내용을 다시 확인하는 중입니다.',
      AnimalUpdatePhase.reviewed => '서버 내용을 아래에서 확인한 뒤 다시 편집할 수 있습니다.',
      _ => '',
    };
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (label.isNotEmpty)
          Text(label, key: const ValueKey('update_status'), style: _text(12)),
        if (c.busy) const LinearProgressIndicator(),
        if (c.phase == AnimalUpdatePhase.uncertain)
          TextButton(
            key: const ValueKey('update_recheck'),
            onPressed: c.recheck,
            child: const Text('서버 내용 다시 확인'),
          ),
        if (c.checked case final value?) ...[
          Text(
            '서버 이름: ${value.name}\n종: ${value.species}\n모프: ${value.morph ?? '없음'}\n'
            '성별: ${value.sex?.name ?? '정보 없음'}\n해칭일: ${value.hatchDate ?? '없음'}\n'
            '급여 주기: ${value.feedIntervalDays}일\n메모: ${value.memo ?? '없음'}',
            key: const ValueKey('update_checked'),
            style: _text(12),
          ),
          TextButton(
            key: const ValueKey('update_accept_checked'),
            onPressed: () {
              c.acceptChecked();
              setState(_loadOriginal);
            },
            child: const Text('서버 내용을 폼에 불러오기'),
          ),
        ],
      ],
    );
  }

  Widget _deleteStatus() {
    final c = widget.deleteController!;
    final label = switch (c.phase) {
      AnimalDeletePhase.deleting => '삭제 요청 결과를 확인하는 중입니다.',
      AnimalDeletePhase.uncertain => '삭제 반영 여부를 확인하지 못했습니다. 자동으로 다시 삭제하지 않습니다.',
      AnimalDeletePhase.checking => '내 개체 목록에서 다시 확인하는 중입니다.',
      AnimalDeletePhase.present => '내 개체 목록에 아직 있습니다. 다시 삭제하려면 내용을 확인해 주세요.',
      AnimalDeletePhase.absent =>
        '내 개체 목록에서 더 이상 확인되지 않습니다. 삭제 요청 성공을 확인한 것은 아닙니다.',
      AnimalDeletePhase.forbidden => '이 개체를 삭제할 권한이 없습니다.',
      AnimalDeletePhase.unavailable =>
        '개체가 없거나 접근할 수 없습니다. 삭제 성공을 확인한 것은 아닙니다.',
      AnimalDeletePhase.failed => '삭제 요청이 거절되었습니다. 기존 데이터는 유지됩니다.',
      _ => '',
    };
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (label.isNotEmpty)
          Text(label, key: const ValueKey('delete_status'), style: _text(12)),
        if (c.busy) const LinearProgressIndicator(),
        if (c.canRecheck)
          TextButton(
            key: const ValueKey('delete_recheck'),
            onPressed: c.recheck,
            child: const Text('내 개체 목록으로 결과 확인'),
          ),
        if (c.phase == AnimalDeletePhase.present)
          TextButton(
            key: const ValueKey('delete_review_again'),
            onPressed: c.reviewAgain,
            child: const Text('삭제 확인으로 돌아가기'),
          ),
        if (c.phase == AnimalDeletePhase.absent)
          TextButton(
            key: const ValueKey('delete_leave_absent'),
            onPressed: _back,
            child: const Text('목록으로 돌아가기'),
          ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    if (!kDebugMode && !_service) return const LoginScreen();
    if (widget.controller?.phase == AnimalUpdatePhase.signedOut ||
        widget.deleteController?.phase == AnimalDeletePhase.signedOut) {
      return Scaffold(
        body: SafeArea(
          child: Column(
            children: [
              TextButton(onPressed: _back, child: const Text('뒤로가기')),
              const Text('로그인 세션이 변경되어 이 화면을 종료해 주세요.'),
            ],
          ),
        ),
      );
    }
    return PopScope(
      canPop: Navigator.of(context).canPop() && !_operationBusy,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _back();
      },
      child: AnnotatedRegion<SystemUiOverlayStyle>(
        value: const SystemUiOverlayStyle(
          statusBarColor: Colors.transparent,
          statusBarIconBrightness: Brightness.dark,
          systemNavigationBarColor: Colors.transparent,
          systemNavigationBarIconBrightness: Brightness.dark,
        ),
        child: ScaffoldMessenger(
          key: _messenger,
          child: Scaffold(
            backgroundColor: const Color(0xFFFAF7F0),
            body: Stack(
              fit: StackFit.expand,
              children: [
                Image.asset(
                  widget._editable
                      ? 'assets/images/pet_info_edit_background.png'
                      : 'assets/images/pet_delete_background.png',
                  fit: BoxFit.fitWidth,
                  alignment: Alignment.topCenter,
                  excludeFromSemantics: true,
                ),
                SafeArea(
                  child: Padding(
                    padding: EdgeInsets.fromLTRB(
                      24,
                      math.max(4, 58 - MediaQuery.paddingOf(context).top),
                      24,
                      10,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        _header(),
                        const SizedBox(height: 20),
                        Expanded(
                          child: SingleChildScrollView(
                            key: const ValueKey('content_scroll'),
                            padding: const EdgeInsets.only(bottom: 18),
                            child: IgnorePointer(
                              ignoring: _operationBusy,
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: [
                                  _character(),
                                  if (_service) _serviceStatus(),
                                  const SizedBox(height: 20),
                                  _field(
                                    '이름',
                                    '욱이',
                                    required: true,
                                    counter: '2/30',
                                  ),
                                  const SizedBox(height: 20),
                                  _field(
                                    '종',
                                    '레오파드 게코',
                                    required: true,
                                    arrow: true,
                                  ),
                                  const SizedBox(height: 20),
                                  _field(
                                    '모프 / 특징',
                                    '탠저린 · 꼬리 재생',
                                    counter: '9/40',
                                    smallLabel: true,
                                  ),
                                  const SizedBox(height: 20),
                                  Text(
                                    '성별',
                                    style: _text(11, const Color(0xFF6B675E)),
                                  ),
                                  const SizedBox(height: 6),
                                  _glass(
                                    Padding(
                                      padding: const EdgeInsets.all(4),
                                      child: Row(
                                        children: [
                                          for (final sex in ['수컷', '암컷', '미구분'])
                                            Expanded(
                                              child: Semantics(
                                                selected: sex == _gender,
                                                button: widget._editable,
                                                child: InkWell(
                                                  onTap: widget._editable
                                                      ? () => setState(() {
                                                          _gender = sex;
                                                          _sex = switch (sex) {
                                                            '수컷' =>
                                                              AnimalSex.male,
                                                            '암컷' =>
                                                              AnimalSex.female,
                                                            _ =>
                                                              AnimalSex.unknown,
                                                          };
                                                        })
                                                      : null,
                                                  borderRadius:
                                                      BorderRadius.circular(
                                                        999,
                                                      ),
                                                  child: Container(
                                                    constraints: BoxConstraints(
                                                      minHeight:
                                                          widget._editable
                                                          ? 44
                                                          : 0,
                                                    ),
                                                    alignment: Alignment.center,
                                                    padding:
                                                        const EdgeInsets.symmetric(
                                                          vertical: 8,
                                                        ),
                                                    decoration: BoxDecoration(
                                                      color: sex == _gender
                                                          ? Colors.white
                                                          : Colors.transparent,
                                                      borderRadius:
                                                          BorderRadius.circular(
                                                            999,
                                                          ),
                                                      boxShadow: sex == _gender
                                                          ? const [
                                                              BoxShadow(
                                                                color: Color(
                                                                  0x193D2E1F,
                                                                ),
                                                                offset: Offset(
                                                                  0,
                                                                  2,
                                                                ),
                                                                blurRadius: 8,
                                                              ),
                                                            ]
                                                          : [],
                                                    ),
                                                    child: Text(
                                                      sex,
                                                      style:
                                                          _text(
                                                            12,
                                                            sex == _gender
                                                                ? const Color(
                                                                    0xFF2B2A26,
                                                                  )
                                                                : const Color(
                                                                    0xFF6B675E,
                                                                  ),
                                                          ).copyWith(
                                                            height: 16 / 12,
                                                          ),
                                                    ),
                                                  ),
                                                ),
                                              ),
                                            ),
                                        ],
                                      ),
                                    ),
                                    radius: 999,
                                  ),
                                  const SizedBox(height: 20),
                                  _field(
                                    '해칭일',
                                    '2024.07.12',
                                    arrow: true,
                                    smallLabel: true,
                                    hint: _service ? null : '생후 2년 3개월',
                                  ),
                                  const SizedBox(height: 20),
                                  _field(
                                    '급여 주기',
                                    '4',
                                    required: true,
                                    suffix: '일',
                                    hint: '성체 기준이에요. 해칭 개체나 번식기라면 바꿔 주세요',
                                  ),
                                  const SizedBox(height: 20),
                                  _field(
                                    '메모',
                                    '온순함, 손에 잘 올라옴',
                                    smallLabel: true,
                                    counter: '13/300',
                                    memo: true,
                                  ),
                                  const SizedBox(height: 20),
                                  if (_deleting && _confirmation)
                                    _confirmationCard()
                                  else if (_deleting)
                                    TextButton(
                                      key: const ValueKey('reopen'),
                                      onPressed: () =>
                                          setState(() => _confirmation = true),
                                      child: const Text('삭제 확인 다시 열기'),
                                    )
                                  else if (_service)
                                    const SizedBox.shrink()
                                  else if (_confirmation)
                                    _confirmationCard()
                                  else if (widget._editable)
                                    TextButton(
                                      key: const ValueKey('pet_info_delete'),
                                      style: TextButton.styleFrom(
                                        foregroundColor: const Color(
                                          0xFFB23B30,
                                        ),
                                        minimumSize: const Size(44, 44),
                                      ),
                                      onPressed: () =>
                                          setState(() => _confirmation = true),
                                      child: Text(
                                        '이 친구 삭제',
                                        style: _text(
                                          13,
                                          const Color(0xFFB23B30),
                                        ),
                                      ),
                                    )
                                  else
                                    Align(
                                      alignment: Alignment.centerLeft,
                                      child: TextButton(
                                        key: const ValueKey('reopen'),
                                        onPressed: () => setState(
                                          () => _confirmation = true,
                                        ),
                                        child: const Text('삭제 확인 다시 열기 · 미리보기'),
                                      ),
                                    ),
                                  SizedBox(height: widget._editable ? 64 : 90),
                                  if (!_deleting)
                                    AppButton(
                                      key: const ValueKey('save'),
                                      label: '저장',
                                      backgroundColor: const Color(0xFF2F6B57),
                                      textStyle: _text(14, Colors.white),
                                      onPressed: _service
                                          ? (widget.controller!.canSubmit
                                                ? _saveService
                                                : null)
                                          : () {
                                              if (widget._editable &&
                                                  (_fields['이름']!.text
                                                          .trim()
                                                          .isEmpty ||
                                                      (int.tryParse(
                                                                _fields['급여 주기']!
                                                                    .text,
                                                              ) ??
                                                              0) <
                                                          1)) {
                                                _notice(
                                                  '이름과 올바른 급여 주기를 입력해 주세요.',
                                                );
                                                return;
                                              }
                                              _notice(
                                                'UI 미리보기입니다. 실제 개체 정보는 저장되지 않았습니다.',
                                              );
                                            },
                                    ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _delete() async {
    if (_deleting) {
      final c = widget.deleteController!;
      if (!c.canConfirm) return;
      await c.confirm();
      if (mounted &&
          c.phase != AnimalDeletePhase.deleted &&
          c.phase != AnimalDeletePhase.signedOut) {
        _notice('삭제 성공을 확인하지 못했습니다. 위쪽 안내에서 결과를 확인해 주세요.');
      }
      return;
    }
    if (_busy) return;
    _busy = true;
    try {
      await showDialog<void>(
        context: context,
        builder: (c) => AlertDialog(
          scrollable: true,
          content: const Text(
            '삭제 기능은 아직 연결되지 않았습니다. 실제 개체·사진·일정·기록은 변경되지 않았습니다.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(c),
              child: const Text('확인'),
            ),
          ],
        ),
      );
    } finally {
      _busy = false;
    }
  }

  Widget _field(
    String label,
    String value, {
    bool required = false,
    bool arrow = false,
    bool smallLabel = false,
    bool memo = false,
    String? counter,
    String? hint,
    String? suffix,
  }) {
    if (_deleting) {
      value = switch (label) {
        '이름' => _detail.name,
        '종' => _detail.species,
        '모프 / 특징' => _detail.morph ?? '정보 없음',
        '해칭일' => _date?.label ?? '정보 없음',
        '급여 주기' => '${_detail.feedIntervalDays}',
        '메모' => _detail.memo ?? '정보 없음',
        _ => value,
      };
      counter = null;
      if (label == '해칭일') hint = null;
    }
    final controller = _fields[label];
    if (widget._editable && controller != null) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AppTextField(
            key: ValueKey('edit_$label'),
            enabled: !_service || !widget.controller!.busy,
            label: label,
            controller: controller,
            isRequired: required,
            maxLength: label == '이름'
                ? 30
                : label == '메모'
                ? 300
                : label == '모프 / 특징'
                ? 40
                : null,
            showCounter: counter != null,
            maxLines: memo ? 3 : 1,
            minHeight: memo ? 84 : 44,
            keyboardType: label == '급여 주기'
                ? TextInputType.number
                : memo
                ? TextInputType.multiline
                : TextInputType.text,
            inputFormatters: label == '급여 주기'
                ? [FilteringTextInputFormatter.digitsOnly]
                : null,
            labelSpacing: 6,
            textStyle: _text(13).copyWith(letterSpacing: -.1),
            labelStyle: _text(smallLabel ? 11 : 12, const Color(0xFF6B675E)),
            requiredStyle: _text(11),
            counterStyle: _text(11, const Color(0xFF736E65)),
            suffixText: suffix,
          ),
          if (hint != null) ...[
            const SizedBox(height: 6),
            Text(hint, style: _text(11, const Color(0xFF736E65))),
          ],
        ],
      );
    }
    if (widget._editable && arrow) {
      final display = label == '종' ? _species : (_date?.label ?? '선택 안 함');
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Wrap(
            spacing: 3,
            children: [
              Text(
                label,
                style: _text(smallLabel ? 11 : 12, const Color(0xFF6B675E)),
              ),
              if (required) Text('필수', style: _text(11)),
            ],
          ),
          const SizedBox(height: 6),
          Semantics(
            button: true,
            label: '$label $display',
            child: InkWell(
              key: ValueKey('edit_$label'),
              onTap: () => _pick(label),
              borderRadius: BorderRadius.circular(12),
              child: _glass(
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 12,
                  ),
                  child: Row(
                    children: [
                      Expanded(child: Text(display, style: _text(13))),
                      SvgPicture.asset(
                        'assets/images/pet_delete_chevron.svg',
                        width: 14,
                        height: 14,
                        excludeFromSemantics: true,
                      ),
                    ],
                  ),
                ),
                radius: 12,
                gradient: AppColors.glassStrongGradient,
              ),
            ),
          ),
          if (hint != null && _date?.exactDate == DateTime(2024, 7, 12)) ...[
            const SizedBox(height: 6),
            Text(hint, style: _text(11, const Color(0xFF736E65))),
          ],
        ],
      );
    }
    return Semantics(
      label: _deleting ? '$label 읽기 전용' : '$label 읽기 전용 예시',
      readOnly: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Wrap(
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 3,
            children: [
              Text(
                label,
                style: _text(
                  smallLabel ? 11 : 12,
                  const Color(0xFF6B675E),
                ).copyWith(height: smallLabel ? 14 / 11 : 16 / 12),
              ),
              if (required) Text('필수', style: _text(11)),
            ],
          ),
          const SizedBox(height: 6),
          _glass(
            ConstrainedBox(
              constraints: BoxConstraints(minHeight: memo ? 84 : 44),
              child: Padding(
                padding: EdgeInsets.symmetric(
                  horizontal: 17,
                  vertical: memo ? 15 : 10,
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Text(
                        value,
                        style: _text(
                          13,
                        ).copyWith(height: 19 / 13, letterSpacing: -.1),
                      ),
                    ),
                    if (suffix != null)
                      Text(suffix, style: _text(13, const Color(0xFF6B675E))),
                    if (arrow)
                      Padding(
                        padding: const EdgeInsets.only(left: 6, top: 2.5),
                        child: SvgPicture.asset(
                          'assets/images/pet_delete_chevron.svg',
                          width: 14,
                          height: 14,
                          excludeFromSemantics: true,
                        ),
                      ),
                  ],
                ),
              ),
            ),
            radius: 12,
            gradient: AppColors.glassStrongGradient,
          ),
          if (hint != null) ...[
            const SizedBox(height: 6),
            Text(
              hint,
              style: _text(
                11,
                const Color(0xFF736E65),
              ).copyWith(height: 14 / 11),
            ),
          ],
          if (counter != null) ...[
            const SizedBox(height: 6),
            Text(
              counter,
              textAlign: TextAlign.right,
              style: _text(
                11,
                const Color(0xFF736E65),
              ).copyWith(height: 14 / 11),
            ),
          ],
        ],
      ),
    );
  }

  Widget _action(
    String label,
    VoidCallback? tap, {
    required String key,
    bool danger = false,
  }) => Semantics(
    button: true,
    enabled: tap != null,
    label: label,
    onTap: tap,
    excludeSemantics: true,
    child: GestureDetector(
      key: ValueKey(key),
      behavior: HitTestBehavior.opaque,
      onTap: tap,
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 44),
        child: Center(
          child: Container(
            width: double.infinity,
            alignment: Alignment.center,
            constraints: const BoxConstraints(minHeight: 36),
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
            decoration: BoxDecoration(
              color: danger ? const Color(0xFFC0463A) : null,
              gradient: danger
                  ? null
                  : const LinearGradient(
                      colors: [Color(0xB3FFFFFF), Color(0x59FFFFFF)],
                    ),
              border: Border.all(
                color: danger ? const Color(0xFFE6E1D6) : Colors.white,
              ),
              borderRadius: BorderRadius.circular(999),
            ),
            child: Text(
              label,
              style: _text(
                13,
                danger ? Colors.white : const Color(0xFF2B2A26),
              ).copyWith(height: 20 / 13),
            ),
          ),
        ),
      ),
    ),
  );
  Widget _confirmationCard() => _glass(
    Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          _deleting ? '${_detail.name}와 연결된 데이터를 지울까요?' : '욱이와 기록 32개를 지울까요?',
          key: const ValueKey('confirmation'),
          style: _text(13).copyWith(height: 19 / 13, letterSpacing: -.1),
        ),
        const SizedBox(height: 4),
        Text(
          '사진과 일정도 함께 지워지고 되돌릴 수 없어요',
          style: _text(11, const Color(0xFF6B675E)).copyWith(height: 14 / 11),
        ),
        const SizedBox(height: 10),
        Row(
          children: [
            Expanded(
              child: _action(
                '취소',
                () => setState(() => _confirmation = false),
                key: 'cancel_delete',
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: _action(
                '삭제',
                _deleting && !widget.deleteController!.canConfirm
                    ? null
                    : _delete,
                key: 'delete',
                danger: true,
              ),
            ),
          ],
        ),
      ],
    ),
    padding: const EdgeInsets.all(17),
    gradient: const LinearGradient(
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
      colors: [Color(0xE0FFFFFF), Color(0xBFF3E2C2)],
    ),
  );
}
