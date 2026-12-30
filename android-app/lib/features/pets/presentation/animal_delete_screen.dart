import 'package:flutter/material.dart';
import '../../../core/network/app_api_scope.dart';
import '../domain/animal_detail.dart';
import 'animal_delete_controller.dart';
import 'pet_delete_screen.dart';

class AnimalDeleteScreen extends StatefulWidget {
  const AnimalDeleteScreen({required this.detail, this.onAttempt, super.key});
  final AnimalDetail detail;
  final VoidCallback? onAttempt;
  @override
  State<AnimalDeleteScreen> createState() => _AnimalDeleteScreenState();
}

class _AnimalDeleteScreenState extends State<AnimalDeleteScreen> {
  AnimalDeleteController? _controller;
  bool _reported = false;
  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final repo = AppApiScope.animalsOf(context),
        list = AppApiScope.animalListOf(context);
    if (_controller?.repository == repo && _controller?.list == list) return;
    _controller?.removeListener(_changed);
    _controller?.dispose();
    _controller = repo == null || list == null
        ? null
        : AnimalDeleteController(repo, list, widget.detail);
    _controller?.addListener(_changed);
  }

  void _changed() {
    if (!mounted) return;
    if (!_reported && _controller!.attempted) {
      _reported = true;
      widget.onAttempt?.call();
    }
    if (_controller!.phase == AnimalDeletePhase.deleted) {
      Navigator.of(context).pop(true);
    } else {
      setState(() {});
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
    final c = _controller;
    if (c == null ||
        c.list.sessionIdentity == null ||
        !c.repository.canDelete) {
      return Scaffold(
        body: SafeArea(
          child: Column(
            children: [
              TextButton(
                onPressed: () => Navigator.maybePop(context),
                child: const Text('뒤로가기'),
              ),
              const Text('개체 삭제는 로그인 연결 후 사용할 수 있습니다.'),
            ],
          ),
        ),
      );
    }
    return PetDeleteScreen.deleteService(
      key: ObjectKey(c),
      deleteController: c,
    );
  }
}
