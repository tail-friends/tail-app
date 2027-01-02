import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../../core/design_system/design_system.dart';
import '../../../core/design_system/widgets/app_glass_surface.dart';
import '../../../core/network/app_api_scope.dart';
import '../../auth/presentation/login_screen.dart';
import '../../pets/domain/animal_summary.dart';
import '../../pets/presentation/animal_list_consumer.dart';
import '../../pets/presentation/animal_list_controller.dart';
import '../data/log_list_response.dart';
import '../data/log_repository.dart';
import 'log_list_controller.dart';
import 'record_edit_screen.dart';
import 'record_delete_controller.dart';
import 'record_pet_picker_sheet.dart';
import 'record_sheet_controls.dart';

enum _RecordKind {
  all('전체'),
  feeding('급여'),
  shedding('탈피'),
  weight('체중'),
  memo('메모');

  const _RecordKind(this.label);
  final String label;
}

// Figma fixtures only: these labels are not API IDs or stored records.
const _examples = [
  (
    day: '오늘 · 10월 20일',
    kind: _RecordKind.weight,
    meta: '53.4g · +1.4g',
    time: '09:12',
  ),
  (
    day: '오늘 · 10월 20일',
    kind: _RecordKind.feeding,
    meta: '귀뚜라미 5마리 · 칼슘',
    time: '09:05',
  ),
  (
    day: '10월 17일',
    kind: _RecordKind.feeding,
    meta: '귀뚜라미 5마리 · 잘 받아먹음',
    time: '20:30',
  ),
  (
    day: '10월 13일',
    kind: _RecordKind.weight,
    meta: '52.0g · +1g',
    time: '10:00',
  ),
  (
    day: '10월 8일',
    kind: _RecordKind.shedding,
    meta: '완전 탈피 · 발가락 확인',
    time: '07:40',
  ),
  (day: '10월 8일', kind: _RecordKind.feeding, meta: '밀웜 4마리', time: '19:10'),
];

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
              : 20) /
          size,
      color: color,
      letterSpacing: size == 13
          ? -0.1
          : size == 14
          ? -0.2
          : 0,
    );

class RecordsListScreen extends StatefulWidget {
  const RecordsListScreen({super.key}) : designPreview = false, service = false;
  const RecordsListScreen.preview({super.key})
    : designPreview = true,
      service = false;
  const RecordsListScreen.service({super.key})
    : designPreview = false,
      service = true;
  final bool designPreview;
  final bool service;
  @override
  State<RecordsListScreen> createState() => _RecordsListScreenState();
}

class _RecordsListScreenState extends State<RecordsListScreen> {
  _RecordKind _kind = _RecordKind.all;
  late RecordPetPickerChoice _pet;
  bool _picking = false;
  bool get _fixture => kDebugMode && widget.designPreview;
  @override
  void initState() {
    super.initState();
    _pet = _fixture
        ? RecordPetPickerChoice.ukki
        : RecordPetPickerChoice.allFriends;
  }

  Future<void> _pickPet() async {
    if (_picking || !mounted) return;
    if (!_fixture) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          const SnackBar(content: Text('친구 선택 기능은 아직 연결되지 않았습니다.')),
        );
      return;
    }
    _picking = true;
    try {
      final choice = await showRecordPetPickerPreviewSheet(
        context,
        initialSelection: _pet,
      );
      if (!mounted || choice == null) return;
      setState(() => _pet = choice);
    } finally {
      _picking = false;
    }
  }

  Widget _glass(Widget child, {EdgeInsets padding = EdgeInsets.zero}) =>
      AppGlassSurface(
        borderRadius: BorderRadius.circular(22),
        gradient: AppColors.glassSoftGradient,
        padding: padding,
        boxShadow: const [
          BoxShadow(
            color: Color(0x143D3329),
            offset: Offset(0, 12),
            blurRadius: 32,
          ),
        ],
        child: child,
      );

  Widget _back() => RecordTouchTarget(
    key: const ValueKey('records_back'),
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
  );

  Widget _petFilter() => RecordTouchTarget(
    key: const ValueKey('records_pet_filter'),
    label: '친구 선택, ${_pet.label}',
    onTap: _pickPet,
    child: AppGlassSurface(
      borderRadius: BorderRadius.circular(999),
      padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 8),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(_pet.label, style: _text(13)),
          const SizedBox(width: 4),
          SvgPicture.asset(
            'assets/icons/records_list_chevron_down.svg',
            width: 12,
            height: 12,
            excludeFromSemantics: true,
          ),
        ],
      ),
    ),
  );

  Widget _header() => LayoutBuilder(
    builder: (c, b) {
      final title = Text(
        '기록 전체',
        style: _text(14),
        textAlign: TextAlign.center,
      );
      if (MediaQuery.textScalerOf(c).scale(14) > 21) {
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                _back(),
                Expanded(child: title),
                const SizedBox(width: 44),
              ],
            ),
            Align(alignment: Alignment.centerRight, child: _petFilter()),
          ],
        );
      }
      return Row(
        children: [
          _back(),
          Expanded(child: title),
          _petFilter(),
        ],
      );
    },
  );

  Widget _filters() => Wrap(
    spacing: 8,
    runSpacing: 4,
    children: [
      for (final kind in const [
        _RecordKind.all,
        _RecordKind.feeding,
        _RecordKind.shedding,
        _RecordKind.weight,
        _RecordKind.memo,
      ])
        RecordTouchTarget(
          key: ValueKey('records_filter_${kind.name}'),
          label: kind.label,
          selected: _kind == kind,
          onTap: () => setState(() => _kind = kind),
          child: AppGlassSurface(
            borderRadius: BorderRadius.circular(999),
            gradient: _kind == kind
                ? const LinearGradient(colors: [Colors.white, Colors.white])
                : AppColors.glassStrongGradient,
            borderColor: _kind == kind ? const Color(0xE6E6E1D6) : Colors.white,
            boxShadow: _kind == kind ? RecordTypeTabs.selectedShadow : const [],
            padding: EdgeInsets.symmetric(
              horizontal: _kind == kind ? 13 : 15,
              vertical: 8,
            ),
            child: Text(
              kind.label,
              style: _text(
                12,
                color: _kind == kind
                    ? const Color(0xFF2B2A26)
                    : const Color(0xFF6B675E),
              ),
            ),
          ),
        ),
    ],
  );

  String _icon(_RecordKind kind) => switch (kind) {
    _RecordKind.weight => 'record_weight',
    _RecordKind.shedding => 'records_list_shed',
    _ => 'pet_detail_record_delete_feed',
  };

  Widget _record({
    required String title,
    required String meta,
    required String time,
    required _RecordKind kind,
  }) {
    void notice() => ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        const SnackBar(content: Text('기록 수정 기능은 이 미리보기에서 연결되지 않았습니다.')),
      );
    final icon = SvgPicture.asset(
      'assets/icons/${_icon(kind)}.svg',
      width: 16,
      height: 16,
      excludeFromSemantics: true,
    );
    // Preserve full copy at large text sizes instead of a one-line ellipsis.
    if (MediaQuery.textScalerOf(context).scale(13) > 18) {
      return Semantics(
        button: true,
        label: '$title, $meta, $time',
        child: InkWell(
          onTap: notice,
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 14),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                AppGlassSurface(
                  borderRadius: BorderRadius.circular(12),
                  child: SizedBox.square(
                    dimension: 34,
                    child: Center(child: icon),
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(title, style: _text(13)),
                      Text(
                        meta,
                        style: _text(11, color: const Color(0xFF6B675E)),
                      ),
                      Text(
                        time,
                        style: _text(12, color: const Color(0xFF736E65)),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    }
    return AppRecordRow(
      title: title,
      meta: meta,
      trailing: time,
      icon: icon,
      onTap: notice,
      titleStyle: _text(13),
      metaStyle: _text(11),
      trailingStyle: _text(12),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (widget.service) return _service(context);
    if (!kDebugMode) return const LoginScreen();
    final records = _examples
        .where(
          (r) =>
              _fixture &&
              (_pet == RecordPetPickerChoice.ukki ||
                  _pet == RecordPetPickerChoice.allFriends) &&
              (_kind == _RecordKind.all || r.kind == _kind),
        )
        .toList();
    final days = records.map((r) => r.day).toSet();
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: const SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.dark,
      ),
      child: Scaffold(
        backgroundColor: const Color(0xFFFAF7F0),
        body: Stack(
          fit: StackFit.expand,
          children: [
            Image.asset(
              'assets/images/records_list_background.png',
              fit: BoxFit.cover,
              excludeFromSemantics: true,
            ),
            SafeArea(
              child: SingleChildScrollView(
                key: const ValueKey('records_scroll'),
                padding: EdgeInsets.fromLTRB(
                  24,
                  math.max(4, 58 - MediaQuery.paddingOf(context).top),
                  24,
                  34,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _header(),
                    const SizedBox(height: 11),
                    _filters(),
                    const SizedBox(height: 13),
                    if (records.isEmpty)
                      _glass(
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('아직 기록이 없어요', style: _text(14)),
                            const SizedBox(height: 8),
                            Text(
                              '선택한 조건에 맞는 기록이 없어요.',
                              style: _text(12, color: const Color(0xFF6B675E)),
                            ),
                          ],
                        ),
                        padding: const EdgeInsets.all(18),
                      ),
                    for (final day in days) ...[
                      Text(
                        day,
                        style: _text(
                          day == '오늘 · 10월 20일' ? 12 : 11,
                          color: const Color(0xFF6B675E),
                        ),
                      ),
                      const SizedBox(height: 18),
                      _glass(
                        Column(
                          children: [
                            for (final (index, record)
                                in records
                                    .where((r) => r.day == day)
                                    .indexed) ...[
                              if (index > 0)
                                const Divider(
                                  height: 1,
                                  color: Color(0xFFE6E1D6),
                                ),
                              _record(
                                title: record.kind.label,
                                meta: record.meta,
                                time: record.time,
                                kind: record.kind,
                              ),
                            ],
                          ],
                        ),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 17,
                          vertical: 5,
                        ),
                      ),
                      const SizedBox(height: 18),
                    ],
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _service(BuildContext context) {
    final auth = AppApiScope.authOf(context);
    final animals = AppApiScope.animalListOf(context);
    final logs = AppApiScope.logsOf(context);
    if (auth?.canUseApis != true || animals == null || logs == null) {
      return const LoginScreen();
    }
    return AnimalListConsumer(
      controller: animals,
      builder: (context, state) {
        if (state.phase == AnimalListPhase.signedOut) {
          return const LoginScreen();
        }
        if (state.phase == AnimalListPhase.idle ||
            state.phase == AnimalListPhase.loading) {
          return const _RecordsServiceStatus(message: '개체 목록을 불러오는 중이에요.');
        }
        if (state.phase == AnimalListPhase.error) {
          return _RecordsServiceStatus(
            message: '개체 목록을 불러오지 못했어요.',
            onRetry: () => state.load(refresh: true),
          );
        }
        if (state.animals.isEmpty) {
          return const _RecordsServiceStatus(message: '등록된 개체가 없어요.');
        }
        final selected =
            state.animals
                .where((animal) => animal.id == _serviceAnimalId)
                .firstOrNull ??
            state.selected ??
            state.animals.first;
        return _AuthenticatedRecordsList(
          animal: selected,
          animals: state.animals,
          repository: logs,
          sessionIdentity: auth!.sessionIdentity!,
          onAnimalSelected: (id) => setState(() => _serviceAnimalId = id),
        );
      },
    );
  }

  int? _serviceAnimalId;
}

class _RecordsServiceStatus extends StatelessWidget {
  const _RecordsServiceStatus({required this.message, this.onRetry});
  final String message;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: const Color(0xFFFAF7F0),
    body: SafeArea(
      child: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(message, style: _text(14), textAlign: TextAlign.center),
              if (onRetry != null) ...[
                const SizedBox(height: 12),
                TextButton(onPressed: onRetry, child: const Text('다시 시도')),
              ],
            ],
          ),
        ),
      ),
    ),
  );
}

class _AuthenticatedRecordsList extends StatefulWidget {
  const _AuthenticatedRecordsList({
    required this.animal,
    required this.animals,
    required this.repository,
    required this.sessionIdentity,
    required this.onAnimalSelected,
  });

  final AnimalSummary animal;
  final List<AnimalSummary> animals;
  final LogRepository repository;
  final Object sessionIdentity;
  final ValueChanged<int> onAnimalSelected;

  @override
  State<_AuthenticatedRecordsList> createState() =>
      _AuthenticatedRecordsListState();
}

class _AuthenticatedRecordsListState extends State<_AuthenticatedRecordsList> {
  late final LogListController _controller;
  _RecordKind _kind = _RecordKind.all;
  bool _selectingAnimal = false;
  bool _editing = false;
  bool _confirmingDelete = false, _showingActions = false;
  late final RecordDeleteController _deletion;

  LogRecordType? get _queryType => switch (_kind) {
    _RecordKind.feeding => LogRecordType.feed,
    _RecordKind.shedding => LogRecordType.shed,
    _RecordKind.weight => LogRecordType.weight,
    _RecordKind.memo => LogRecordType.note,
    _ => null,
  };

  @override
  void initState() {
    super.initState();
    _deletion = RecordDeleteController(widget.repository)
      ..setSession(widget.sessionIdentity);
    _controller = LogListController(widget.repository)
      ..addListener(_changed)
      ..setSession(widget.sessionIdentity);
    _load();
  }

  void _load() =>
      _controller.setQuery(animalId: widget.animal.id, type: _queryType);

  void _changed() {
    if (mounted) setState(() {});
  }

  @override
  void didUpdateWidget(covariant _AuthenticatedRecordsList oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!identical(oldWidget.sessionIdentity, widget.sessionIdentity)) {
      _deletion.setSession(widget.sessionIdentity);
      _controller.setSession(widget.sessionIdentity);
      _load();
    } else if (oldWidget.animal.id != widget.animal.id) {
      _load();
    }
  }

  @override
  void dispose() {
    _controller.removeListener(_changed);
    _deletion.dispose();
    _controller.dispose();
    super.dispose();
  }

  Future<void> _changeKind(_RecordKind kind) async {
    if (_kind == kind) return;
    setState(() => _kind = kind);
    await _controller.setQuery(animalId: widget.animal.id, type: _queryType);
  }

  Future<void> _chooseAnimal() async {
    if (_selectingAnimal || widget.animals.length < 2) return;
    _selectingAnimal = true;
    try {
      final selectedId = await showModalBottomSheet<int>(
        context: context,
        useSafeArea: true,
        isScrollControlled: true,
        backgroundColor: Colors.transparent,
        builder: (context) => AppGlassSurface(
          borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
          gradient: AppColors.glassSoftGradient,
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 24),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text('기록을 볼 친구', style: _text(16)),
                const SizedBox(height: 6),
                Text(
                  '서버는 개체별 기록 조회를 지원해요.',
                  style: _text(11, color: const Color(0xFF6B675E)),
                ),
                const SizedBox(height: 12),
                for (final animal in widget.animals)
                  Semantics(
                    button: true,
                    selected: animal.id == widget.animal.id,
                    label: '${animal.name}, ${animal.description}',
                    child: ListTile(
                      key: ValueKey('records_animal_option_${animal.id}'),
                      title: Text(animal.name, style: _text(13)),
                      subtitle: Text(animal.description, style: _text(11)),
                      trailing: animal.id == widget.animal.id
                          ? const Icon(Icons.check, color: Color(0xFF2F6B57))
                          : null,
                      onTap: () => Navigator.of(context).pop(animal.id),
                    ),
                  ),
              ],
            ),
          ),
        ),
      );
      if (!mounted || selectedId == null || selectedId == widget.animal.id) {
        return;
      }
      widget.onAnimalSelected(selectedId);
    } finally {
      _selectingAnimal = false;
    }
  }

  Widget _petFilter() => RecordTouchTarget(
    key: const ValueKey('records_pet_filter'),
    label: '친구 선택, ${widget.animal.name}',
    onTap: widget.animals.length > 1 ? _chooseAnimal : () {},
    child: AppGlassSurface(
      borderRadius: BorderRadius.circular(999),
      padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 8),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(widget.animal.name, style: _text(13)),
          const SizedBox(width: 4),
          SvgPicture.asset(
            'assets/icons/records_list_chevron_down.svg',
            width: 12,
            height: 12,
            excludeFromSemantics: true,
          ),
        ],
      ),
    ),
  );

  Widget _filters() => Wrap(
    spacing: 8,
    runSpacing: 4,
    children: [
      for (final kind in const [
        _RecordKind.all,
        _RecordKind.feeding,
        _RecordKind.shedding,
        _RecordKind.weight,
        _RecordKind.memo,
      ])
        RecordTouchTarget(
          key: ValueKey('records_filter_${kind.name}'),
          label: kind.label,
          selected: _kind == kind,
          onTap: () => _changeKind(kind),
          child: AppGlassSurface(
            borderRadius: BorderRadius.circular(999),
            gradient: _kind == kind
                ? const LinearGradient(colors: [Colors.white, Colors.white])
                : AppColors.glassStrongGradient,
            borderColor: _kind == kind ? const Color(0xE6E6E1D6) : Colors.white,
            boxShadow: _kind == kind ? RecordTypeTabs.selectedShadow : const [],
            padding: EdgeInsets.symmetric(
              horizontal: _kind == kind ? 13 : 15,
              vertical: 8,
            ),
            child: Text(
              kind.label,
              style: _text(
                12,
                color: _kind == kind
                    ? const Color(0xFF2B2A26)
                    : const Color(0xFF6B675E),
              ),
            ),
          ),
        ),
    ],
  );

  String _dateLabel(String date) {
    final today = DateTime.now().toUtc().add(const Duration(hours: 9));
    final todayKey =
        '${today.year.toString().padLeft(4, '0')}-'
        '${today.month.toString().padLeft(2, '0')}-'
        '${today.day.toString().padLeft(2, '0')}';
    if (date == todayKey) return '오늘';
    return date.replaceAll('-', '.');
  }

  Future<void> _deleteRecord(LogRecord log) async {
    if (_confirmingDelete || _deletion.busy) return;
    _confirmingDelete = true;
    final session = widget.sessionIdentity;
    final animalId = widget.animal.id;
    try {
      if (_deletion.uncertainIds.contains(log.id)) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('삭제 결과를 확인 중이에요. 목록을 다시 확인해 주세요.')),
        );
        await _controller.load(refresh: true);
        return;
      }
      final accepted = await showDialog<bool>(
        context: context,
        builder: (context) => AlertDialog(
          title: const Text('기록을 삭제할까요?'),
          content: Text(
            '${log.date} · ${_recordTitle(log)}\n삭제한 기록은 되돌릴 수 없어요.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('취소'),
            ),
            TextButton(
              onPressed: () => Navigator.pop(context, true),
              child: const Text('삭제'),
            ),
          ],
        ),
      );
      if (!mounted ||
          accepted != true ||
          !identical(session, widget.sessionIdentity) ||
          animalId != widget.animal.id) {
        return;
      }
      final outcome = await _deletion.delete(log.id);
      if (!mounted || !identical(session, widget.sessionIdentity)) return;
      if (outcome == RecordDeleteOutcome.success) {
        await _controller.load(refresh: true);
        if (!mounted) return;
        AppApiScope.animalListOf(context)?.load(refresh: true);
      }
      if (!mounted) return;
      final message = switch (outcome) {
        RecordDeleteOutcome.success => '기록을 삭제했어요.',
        RecordDeleteOutcome.uncertain => '삭제 결과를 확인하지 못했어요. 목록을 다시 확인해 주세요.',
        RecordDeleteOutcome.expired => '로그인 상태를 다시 확인해 주세요.',
        RecordDeleteOutcome.failed => '기록을 삭제하지 못했어요.',
        RecordDeleteOutcome.ignored => null,
      };
      if (message != null) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(message)));
      }
    } finally {
      _confirmingDelete = false;
    }
  }

  Future<void> _recordActions(LogRecord log) async {
    if (_showingActions || _editing || _deletion.busy) return;
    _showingActions = true;
    final session = widget.sessionIdentity;
    final animalId = widget.animal.id;
    try {
      final action = await showModalBottomSheet<String>(
        context: context,
        builder: (context) => SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (log.type == LogRecordType.feed)
                ListTile(
                  title: const Text('수정'),
                  onTap: () => Navigator.pop(context, 'edit'),
                ),
              ListTile(
                title: const Text('삭제'),
                onTap: () => Navigator.pop(context, 'delete'),
              ),
            ],
          ),
        ),
      );
      if (!mounted ||
          !identical(session, widget.sessionIdentity) ||
          animalId != widget.animal.id) {
        return;
      }
      if (action == 'edit') await _editRecord(log);
      if (action == 'delete') await _deleteRecord(log);
    } finally {
      _showingActions = false;
    }
  }

  Future<void> _editRecord(LogRecord log) async {
    if (_editing || log.type != LogRecordType.feed) return;
    _editing = true;
    final session = widget.sessionIdentity;
    var attempted = false;
    try {
      await Navigator.of(context).push<bool>(
        MaterialPageRoute(
          builder: (_) => RecordEditScreen.service(
            record: log,
            onSave: (request, token) {
              if (!mounted || !identical(session, widget.sessionIdentity)) {
                throw const LogAuthenticationRequired();
              }
              attempted = true;
              return widget.repository.updateFeed(
                log.id,
                request,
                cancelToken: token,
              );
            },
          ),
        ),
      );
      if (!mounted ||
          !identical(session, widget.sessionIdentity) ||
          !attempted) {
        return;
      }
      await _controller.load(refresh: true);
      if (mounted) AppApiScope.animalListOf(context)?.load(refresh: true);
    } finally {
      _editing = false;
    }
  }

  String _recordTitle(LogRecord log) => switch (log.type) {
    LogRecordType.feed => '급여',
    LogRecordType.shed => '탈피',
    LogRecordType.weight => '체중',
    LogRecordType.clean => '청소·배변',
    LogRecordType.environment => '온습도',
    LogRecordType.note => '메모',
  };

  String _recordMeta(LogRecord log) {
    final detail = switch (log.type) {
      LogRecordType.feed =>
        log.refused == true
            ? '안 먹음'
            : '${log.food} ${log.count}마리${log.dusted == true ? ' · 칼슘' : ''}',
      LogRecordType.shed =>
        log.stage == 'BLUE'
            ? '탈피 전'
            : log.complete == true
            ? '완전 탈피'
            : '부분 탈피',
      LogRecordType.weight => '${_num(log.value!)}g',
      LogRecordType.clean =>
        '${log.full == true ? '전체 청소' : '부분 청소'} · ${switch (log.stool!) {
          'NORMAL' => '정상 배변',
          'LOOSE' => '묽은 변',
          _ => '배변 없음',
        }}',
      LogRecordType.environment =>
        '고온 ${_num(log.hot!)}° · 저온 ${_num(log.cool!)}° · 습도 ${log.humidity}%',
      LogRecordType.note => log.memo ?? '',
    };
    final memo = log.type == LogRecordType.note ? '' : log.memo?.trim() ?? '';
    return memo.isEmpty ? detail : '$detail · $memo';
  }

  String _num(num value) =>
      value % 1 == 0 ? value.toStringAsFixed(0) : value.toString();

  Widget _icon(LogRecordType type) => switch (type) {
    LogRecordType.feed => SvgPicture.asset(
      'assets/icons/record_feed.svg',
      width: 16,
      height: 16,
      excludeFromSemantics: true,
    ),
    LogRecordType.shed => SvgPicture.asset(
      'assets/icons/records_list_shed.svg',
      width: 16,
      height: 16,
      excludeFromSemantics: true,
    ),
    LogRecordType.weight => SvgPicture.asset(
      'assets/icons/record_weight.svg',
      width: 16,
      height: 16,
      excludeFromSemantics: true,
    ),
    LogRecordType.clean => const Icon(Icons.cleaning_services, size: 16),
    LogRecordType.environment => const Icon(Icons.thermostat, size: 16),
    LogRecordType.note => const Icon(Icons.sticky_note_2_outlined, size: 16),
  };

  Map<String, List<LogRecord>> _groupByDate(List<LogRecord> logs) {
    final groups = <String, List<LogRecord>>{};
    for (final log in logs) {
      groups.putIfAbsent(log.date, () => []).add(log);
    }
    return groups;
  }

  Widget _statusCard(String title, String detail, {VoidCallback? retry}) =>
      AppGlassSurface(
        borderRadius: BorderRadius.circular(22),
        gradient: AppColors.glassSoftGradient,
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: _text(14)),
            const SizedBox(height: 8),
            Text(detail, style: _text(12, color: const Color(0xFF6B675E))),
            if (retry != null) ...[
              const SizedBox(height: 10),
              TextButton(
                key: const ValueKey('records_retry'),
                onPressed: retry,
                child: const Text('다시 시도'),
              ),
            ],
          ],
        ),
      );

  @override
  Widget build(BuildContext context) {
    final groups = _groupByDate(_controller.logs);
    return Scaffold(
      backgroundColor: const Color(0xFFFAF7F0),
      body: Stack(
        fit: StackFit.expand,
        children: [
          Image.asset(
            'assets/images/records_list_background.png',
            fit: BoxFit.cover,
            excludeFromSemantics: true,
          ),
          SafeArea(
            child: NotificationListener<ScrollNotification>(
              onNotification: (notification) {
                if (notification.metrics.extentAfter < 180 &&
                    _controller.hasMore &&
                    _controller.phase == LogListPhase.ready) {
                  _controller.loadMore();
                }
                return false;
              },
              child: SingleChildScrollView(
                key: const ValueKey('records_scroll'),
                padding: EdgeInsets.fromLTRB(
                  24,
                  math.max(4, 58 - MediaQuery.paddingOf(context).top),
                  24,
                  34,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      children: [
                        RecordTouchTarget(
                          key: const ValueKey('records_back'),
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
                          child: Text(
                            '기록 전체',
                            style: _text(14),
                            textAlign: TextAlign.center,
                          ),
                        ),
                        _petFilter(),
                      ],
                    ),
                    const SizedBox(height: 11),
                    _filters(),
                    const SizedBox(height: 13),
                    if (_controller.phase == LogListPhase.loading ||
                        _controller.phase == LogListPhase.idle)
                      const Center(
                        child: Padding(
                          padding: EdgeInsets.all(24),
                          child: CircularProgressIndicator(),
                        ),
                      )
                    else if (_controller.phase == LogListPhase.error)
                      _statusCard(
                        '기록을 불러오지 못했어요.',
                        _controller.error?.isUnauthorized == true
                            ? '로그인이 만료됐어요. 다시 로그인해 주세요.'
                            : '연결을 확인하고 다시 시도해 주세요.',
                        retry: () => _controller.load(refresh: true),
                      )
                    else if (_controller.logs.isEmpty)
                      _statusCard('아직 기록이 없어요', '선택한 조건에 맞는 기록이 없어요.')
                    else ...[
                      for (final entry in groups.entries) ...[
                        Text(
                          _dateLabel(entry.key),
                          style: _text(12, color: const Color(0xFF6B675E)),
                        ),
                        const SizedBox(height: 12),
                        AppGlassSurface(
                          borderRadius: BorderRadius.circular(22),
                          gradient: AppColors.glassSoftGradient,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 17,
                            vertical: 5,
                          ),
                          child: Column(
                            children: [
                              for (final (index, log)
                                  in entry.value.indexed) ...[
                                if (index > 0)
                                  const Divider(
                                    height: 1,
                                    color: Color(0xFFE6E1D6),
                                  ),
                                AppRecordRow(
                                  onTap: () => _recordActions(log),
                                  title: _recordTitle(log),
                                  meta: _recordMeta(log),
                                  trailing: '',
                                  icon: _icon(log.type),
                                  titleStyle: _text(13),
                                  metaStyle: _text(
                                    11,
                                    color: const Color(0xFF6B675E),
                                  ),
                                  trailingStyle: _text(12),
                                ),
                              ],
                            ],
                          ),
                        ),
                        const SizedBox(height: 16),
                      ],
                      if (_controller.phase == LogListPhase.loadingMore)
                        const Center(child: CircularProgressIndicator())
                      else if (_controller.phase == LogListPhase.moreError)
                        _statusCard(
                          '다음 기록을 불러오지 못했어요.',
                          '연결을 확인하고 다시 시도해 주세요.',
                          retry: _controller.loadMore,
                        )
                      else if (_controller.hasMore)
                        Center(
                          child: TextButton(
                            key: const ValueKey('records_load_more'),
                            onPressed: _controller.loadMore,
                            child: const Text('더 보기'),
                          ),
                        ),
                    ],
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
