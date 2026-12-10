import 'package:flutter/material.dart';
import '../../../core/network/app_api_scope.dart';
import '../../profile/presentation/terrarium_theme_screen.dart';
import '../domain/animal_detail.dart';
import 'animal_home_controller.dart';

class AnimalHomeScreen extends StatefulWidget {
  const AnimalHomeScreen({required this.detail, this.onAttempt, super.key});
  final AnimalDetail detail;
  final VoidCallback? onAttempt;
  @override
  State<AnimalHomeScreen> createState() => _AnimalHomeScreenState();
}

class _AnimalHomeScreenState extends State<AnimalHomeScreen> {
  AnimalHomeController? _controller;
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
        : AnimalHomeController(repo, list, widget.detail);
    _controller?.addListener(_changed);
  }

  void _changed() {
    if (!mounted) return;
    if (!_reported && _controller!.phase == AnimalHomePhase.saving) {
      _reported = true;
      widget.onAttempt?.call();
    }
    if (_controller!.phase == AnimalHomePhase.saved) {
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
        !c.repository.canChangeHome) {
      return Scaffold(
        body: SafeArea(
          child: Column(
            children: [
              TextButton(
                onPressed: () => Navigator.maybePop(context),
                child: const Text('뒤로가기'),
              ),
              const Text('사육장 변경은 로그인 연결 후 사용할 수 있습니다.'),
            ],
          ),
        ),
      );
    }
    return TerrariumThemeScreen.service(key: ObjectKey(c), controller: c);
  }
}
