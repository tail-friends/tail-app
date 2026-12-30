import 'dart:async';
import 'package:flutter/widgets.dart';
import 'animal_list_controller.dart';

/// Shared request ownership; removing the last consumer cancels its read.
class AnimalListConsumer extends StatefulWidget {
  const AnimalListConsumer({
    required this.controller,
    required this.builder,
    super.key,
  });
  final AnimalListController controller;
  final Widget Function(BuildContext, AnimalListController) builder;
  @override
  State<AnimalListConsumer> createState() => _AnimalListConsumerState();
}

class _AnimalListConsumerState extends State<AnimalListConsumer> {
  bool _scheduled = false;
  @override
  void initState() {
    super.initState();
    widget.controller.retain();
    widget.controller.addListener(_changed);
    _scheduleLoad();
  }

  void _changed() {
    if (!mounted) return;
    setState(() {});
    _scheduleLoad();
  }

  void _scheduleLoad() {
    if (_scheduled) return;
    _scheduled = true;
    scheduleMicrotask(() {
      _scheduled = false;
      if (mounted) unawaited(widget.controller.ensureLoaded());
    });
  }

  @override
  void didUpdateWidget(AnimalListConsumer oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.controller == widget.controller) return;
    oldWidget.controller.removeListener(_changed);
    oldWidget.controller.release();
    widget.controller.retain();
    widget.controller.addListener(_changed);
    _scheduleLoad();
  }

  @override
  void dispose() {
    widget.controller.removeListener(_changed);
    widget.controller.release();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) =>
      widget.builder(context, widget.controller);
}
