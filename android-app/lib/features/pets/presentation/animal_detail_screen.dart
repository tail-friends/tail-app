import 'dart:async';
import 'package:flutter/material.dart';
import '../../../core/design_system/design_system.dart';
import '../../../core/network/app_api_scope.dart';
import '../../guide/presentation/husbandry_guide_screen.dart';
import 'animal_detail_controller.dart';
import 'animal_list_screen.dart';
import 'pet_detail_main_screen.dart';
import 'animal_update_screen.dart';
import 'animal_delete_screen.dart';
import 'animal_home_screen.dart';
import 'animal_cooling_controller.dart';
import 'cooling_mode_screen.dart';
import 'feeding_cycle_settings_screen.dart';
import '../domain/animal_detail.dart';

final _openingDetails = Expando<bool>();
Future<void> openAnimalDetailScreen(BuildContext context, int animalId) async {
  final navigator = Navigator.of(context);
  if (_openingDetails[navigator] == true) return;
  _openingDetails[navigator] = true;
  try {
    await navigator.push<void>(
      MaterialPageRoute(builder: (_) => AnimalDetailScreen(animalId: animalId)),
    );
  } finally {
    _openingDetails[navigator] = false;
  }
}

class AnimalDetailScreen extends StatefulWidget {
  const AnimalDetailScreen({required this.animalId, super.key});
  final int animalId;
  @override
  State<AnimalDetailScreen> createState() => _AnimalDetailScreenState();
}

class _AnimalDetailScreenState extends State<AnimalDetailScreen> {
  AnimalDetailController? _controller;
  bool _choosing = false, _openingGuide = false, _editing = false;
  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final repo = AppApiScope.animalsOf(context),
        list = AppApiScope.animalListOf(context);
    if (repo == null || list == null) {
      _controller?.removeListener(_changed);
      _controller?.dispose();
      _controller = null;
      return;
    }
    if (_controller?.repository == repo && _controller?.list == list) return;
    _controller?.removeListener(_changed);
    _controller?.dispose();
    final controller = AnimalDetailController(repo, list);
    _controller = controller;
    controller.addListener(_changed);
    scheduleMicrotask(() {
      if (mounted && identical(_controller, controller)) {
        unawaited(controller.load(widget.animalId));
      }
    });
  }

  void _changed() {
    if (mounted) setState(() {});
  }

  @override
  void didUpdateWidget(AnimalDetailScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.animalId != widget.animalId) {
      scheduleMicrotask(() {
        if (mounted) {
          unawaited(_controller?.load(widget.animalId) ?? Future.value());
        }
      });
    }
  }

  Future<void> _choose() async {
    if (_choosing || _controller == null) return;
    _choosing = true;
    final controller = _controller!;
    final session = controller.list.sessionIdentity;
    try {
      await openAnimalListScreen(context);
      if (!mounted || !identical(session, controller.list.sessionIdentity)) {
        return;
      }
      final id = controller.list.selectedId;
      if (id != null) await controller.load(id);
    } finally {
      _choosing = false;
    }
  }

  Future<void> _guide() async {
    if (_openingGuide) return;
    _openingGuide = true;
    try {
      // No speciesId in AnimalResponse; explicit selection uses the existing
      // public guide/species repositories, without guessing by display name.
      await Navigator.of(context).push<void>(
        MaterialPageRoute(builder: (_) => const HusbandryGuideScreen.service()),
      );
    } finally {
      _openingGuide = false;
    }
  }

  Future<void> _edit() async {
    final controller = _controller;
    final detail = controller?.data;
    if (_editing || controller == null || detail == null) return;
    _editing = true;
    try {
      await _openEditor(detail);
    } finally {
      _editing = false;
    }
  }

  Future<void> _home() async {
    final controller = _controller, detail = _controller?.data;
    if (_editing || controller == null || detail == null) return;
    _editing = true;
    final session = controller.list.sessionIdentity;
    var attempted = false;
    try {
      final saved = await Navigator.of(context).push<bool>(
        MaterialPageRoute(
          builder: (_) => AnimalHomeScreen(
            detail: detail,
            onAttempt: () => attempted = true,
          ),
        ),
      );
      if (!mounted || !identical(session, controller.list.sessionIdentity)) {
        return;
      }
      if (attempted && saved != true) {
        unawaited(controller.list.load(refresh: true));
        await controller.load(detail.id, refresh: true);
      }
    } finally {
      _editing = false;
    }
  }

  Future<void> _cooling() async {
    final owner = _controller, detail = _controller?.data;
    if (_editing || owner == null || detail == null) return;
    _editing = true;
    final session = owner.list.sessionIdentity;
    final state = AnimalCoolingController(owner.repository, owner.list, detail);
    var attempted = false;
    void changed() {
      if (state.phase == AnimalCoolingPhase.saving) attempted = true;
    }

    state.addListener(changed);
    try {
      final saved = await showAnimalCoolingSheet(context, state);
      if (mounted &&
          identical(session, owner.list.sessionIdentity) &&
          attempted &&
          saved != true) {
        unawaited(owner.list.load(refresh: true));
        await owner.load(detail.id, refresh: true);
      }
    } finally {
      state.removeListener(changed);
      state.dispose();
      _editing = false;
    }
  }

  Future<void> _delete() async {
    final controller = _controller;
    final detail = controller?.data;
    if (_editing || controller == null || detail == null) return;
    _editing = true;
    final session = controller.list.sessionIdentity;
    var attempted = false;
    try {
      await Navigator.of(context).push<bool>(
        MaterialPageRoute(
          builder: (_) => AnimalDeleteScreen(
            detail: detail,
            onAttempt: () => attempted = true,
          ),
        ),
      );
      if (!mounted || !identical(session, controller.list.sessionIdentity)) {
        return;
      }
      if (controller.list.isRemoved(detail.id)) {
        final navigator = Navigator.of(context);
        if (navigator.canPop()) {
          navigator.pop();
        } else {
          await navigator.pushReplacement<void, void>(
            MaterialPageRoute(builder: (_) => const AnimalListScreen()),
          );
        }
      } else if (attempted) {
        // An unknown result is not success. A normal read may discover a 404.
        unawaited(controller.list.load(refresh: true));
        await controller.load(detail.id, refresh: true);
      }
    } finally {
      _editing = false;
    }
  }

  Future<void> _openEditor(AnimalDetail detail, {int? initialDays}) async {
    final controller = _controller!;
    final session = controller.list.sessionIdentity;
    var attempted = false;
    final saved = await Navigator.of(context).push<bool>(
      MaterialPageRoute(
        builder: (_) => AnimalUpdateScreen(
          detail: detail,
          initialDays: initialDays,
          onAttempt: () => attempted = true,
        ),
      ),
    );
    if (!mounted || !identical(session, controller.list.sessionIdentity)) {
      return;
    }
    if (attempted && saved != true) {
      // A cancelled edit with an uncertain write must not reveal stale data.
      unawaited(controller.list.load(refresh: true));
      await controller.load(detail.id, refresh: true);
    }
  }

  Future<void> _feedingCycle() async {
    final controller = _controller;
    final detail = controller?.data;
    if (_editing || controller == null || detail == null) return;
    _editing = true;
    final session = controller.list.sessionIdentity;
    try {
      final value = await showFeedingCycleSettingsSheet(
        context,
        initialDays: detail.feedIntervalDays,
        service: true,
      );
      if (!mounted ||
          value == null ||
          value.days == detail.feedIntervalDays ||
          !identical(session, controller.list.sessionIdentity)) {
        return;
      }
      // Same edit flow handles uncertain responses and rechecks; no second writer.
      await _openEditor(detail, initialDays: value.days);
    } finally {
      _editing = false;
    }
  }

  @override
  void dispose() {
    _controller?.removeListener(_changed);
    _controller?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final controller = _controller;
    if (controller?.data case final detail?) {
      return PetDetailMainScreen.service(
        detail: detail,
        onChooseAnimal: _choose,
        onGuide: _guide,
        onEdit: _edit,
        onDelete: _delete,
        onHome: _home,
        onCooling: _cooling,
        homeSelection: controller!.list.homeOf(detail.id),
        onFeedInterval: _feedingCycle,
      );
    }
    final phase = controller?.phase ?? AnimalDetailPhase.signedOut;
    final label = switch (phase) {
      AnimalDetailPhase.signedOut => '개체 상세는 로그인 연결 후 확인할 수 있습니다.',
      AnimalDetailPhase.notFound => '개체를 찾을 수 없습니다. 삭제되었거나 접근할 수 없는 개체입니다.',
      AnimalDetailPhase.forbidden => '이 개체에 접근할 권한이 없습니다.',
      AnimalDetailPhase.error => '개체 상세를 불러오지 못했습니다.',
      AnimalDetailPhase.idle => '목록에서 개체를 다시 선택해 주세요.',
      _ => '개체 상세를 불러오는 중입니다.',
    };
    return Scaffold(
      backgroundColor: const Color(0xFFFAF7F0),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Align(
                alignment: Alignment.centerLeft,
                child: IconButton(
                  tooltip: '뒤로가기',
                  onPressed: () => Navigator.maybePop(context),
                  icon: const Icon(Icons.arrow_back),
                ),
              ),
              AppCard(
                child: Column(
                  children: [
                    Text(label, key: ValueKey('animal_detail_${phase.name}')),
                    if (phase == AnimalDetailPhase.loading)
                      const Padding(
                        padding: EdgeInsets.all(16),
                        child: CircularProgressIndicator(),
                      ),
                    if (phase == AnimalDetailPhase.error &&
                        controller?.animalId != null)
                      TextButton(
                        onPressed: () => controller!.load(
                          controller.animalId!,
                          refresh: true,
                        ),
                        child: const Text('다시 시도'),
                      ),
                    if (phase == AnimalDetailPhase.idle)
                      TextButton(
                        onPressed: _choose,
                        child: const Text('개체 선택'),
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
}
