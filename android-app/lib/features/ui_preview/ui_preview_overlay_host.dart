import 'package:flutter/material.dart';

class UiPreviewOverlayHost extends StatefulWidget {
  const UiPreviewOverlayHost({
    required this.background,
    required this.show,
    super.key,
  });
  final Widget background;
  final Future<void> Function(BuildContext) show;
  @override
  State<UiPreviewOverlayHost> createState() => _UiPreviewOverlayHostState();
}

class _UiPreviewOverlayHostState extends State<UiPreviewOverlayHost> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) widget.show(context);
    });
  }

  @override
  Widget build(BuildContext context) => widget.background;
}
