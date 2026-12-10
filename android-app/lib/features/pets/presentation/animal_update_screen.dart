import 'package:flutter/material.dart';
import '../../../core/network/app_api_scope.dart';
import '../domain/animal_detail.dart';
import 'animal_update_controller.dart';
import 'pet_delete_screen.dart';

/// Authenticated app route; preview form and its example values remain separate.
class AnimalUpdateScreen extends StatefulWidget {
  const AnimalUpdateScreen({
    required this.detail,
    this.initialDays,
    this.onAttempt,
    super.key,
  });
  final AnimalDetail detail;
  final int? initialDays;
  final VoidCallback? onAttempt;
  @override
  State<AnimalUpdateScreen> createState() => _AnimalUpdateScreenState();
}

class _AnimalUpdateScreenState extends State<AnimalUpdateScreen> {
  AnimalUpdateController? _controller;
  bool _reportedAttempt = false;
  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final repo = AppApiScope.animalsOf(context);
    final list = AppApiScope.animalListOf(context);
    if (_controller?.repository == repo && _controller?.list == list) return;
    _controller?.removeListener(_changed);
    _controller?.dispose();
    _controller = repo == null || list == null
        ? null
        : AnimalUpdateController(repo, list, widget.detail);
    _controller?.addListener(_changed);
  }

  void _changed() {
    if (!mounted) return;
    if (!_reportedAttempt && _controller!.attempted) {
      _reportedAttempt = true;
      widget.onAttempt?.call();
    }
    if (_controller!.phase == AnimalUpdatePhase.saved) {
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
        !c.repository.canUpdate) {
      return Scaffold(
        body: SafeArea(
          child: Column(
            children: [
              TextButton(
                onPressed: () => Navigator.maybePop(context),
                child: const Text('뒤로가기'),
              ),
              const Text('개체 수정은 로그인 연결 후 사용할 수 있습니다.'),
            ],
          ),
        ),
      );
    }
    return PetDeleteScreen.service(
      key: ObjectKey(c),
      controller: c,
      initialDays: widget.initialDays,
    );
  }
}
