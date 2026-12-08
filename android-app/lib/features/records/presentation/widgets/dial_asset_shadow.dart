import 'dart:ui' as ui;

import 'package:flutter/material.dart';

/// Restores Figma drop shadows that flutter_svg does not render from SVG filters.
/// The original SVG and its exported bounds remain unchanged.
class DialAssetShadow extends StatelessWidget {
  const DialAssetShadow({
    required this.assetName,
    required this.child,
    super.key,
  });

  final String assetName;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final progress = const [
      'layer_3341',
      'layer_3423',
      'layer_6447',
    ].contains(assetName);
    final track = const ['layer_3340', 'layer_3422'].contains(assetName);
    if (progress || track) {
      return Stack(
        clipBehavior: Clip.none,
        children: [
          Transform.translate(
            offset: Offset(0, progress ? 4 : 1),
            child: ImageFiltered(
              imageFilter: ui.ImageFilter.blur(
                sigmaX: progress ? 6 : 1,
                sigmaY: progress ? 6 : 1,
              ),
              child: ColorFiltered(
                colorFilter: ColorFilter.mode(
                  progress ? const Color(0x592F6B57) : const Color(0x1A3C3228),
                  BlendMode.srcIn,
                ),
                child: child,
              ),
            ),
          ),
          child,
        ],
      );
    }
    if (!const ['imgDialGlass', 'imgDialCore', 'imgKnob'].contains(assetName)) {
      return child;
    }
    return CustomPaint(painter: _DialShadowPainter(assetName), child: child);
  }
}

class _DialShadowPainter extends CustomPainter {
  const _DialShadowPainter(this.assetName);
  final String assetName;

  @override
  void paint(Canvas canvas, Size size) {
    // Figma export margins include filter bounds; paint around the surface,
    // rather than around the full exported SVG rectangle.
    final (inset, diameter, shadow) = switch (assetName) {
      'imgDialGlass' => (
        const Offset(44, 20),
        300.0,
        const BoxShadow(
          color: Color(0x1A3C3228),
          offset: Offset(0, 24),
          blurRadius: 48,
          spreadRadius: -4,
        ),
      ),
      'imgDialCore' => (
        const Offset(28, 14),
        size.width - 56,
        const BoxShadow(
          color: Color(0x1F3C3228),
          offset: Offset(0, 14),
          blurRadius: 30,
          spreadRadius: -2,
        ),
      ),
      _ => (
        const Offset(10, 6),
        30.0,
        const BoxShadow(
          color: Color(0x382F2620),
          offset: Offset(0, 4),
          blurRadius: 10,
        ),
      ),
    };
    final surface = inset & Size.square(diameter);
    final outside = Path()
      ..fillType = PathFillType.evenOdd
      ..addRect((Offset.zero & size).inflate(120))
      ..addOval(surface);
    canvas.save();
    canvas.clipPath(outside);
    canvas.drawOval(
      surface.shift(shadow.offset).inflate(shadow.spreadRadius),
      shadow.toPaint(),
    );
    canvas.restore();
  }

  @override
  bool shouldRepaint(_DialShadowPainter oldDelegate) =>
      assetName != oldDelegate.assetName;
}
