import 'dart:ui';

import 'package:flutter/material.dart';

import 'theme.dart';

// Glass
//
// Frosted translucent surfaces, the Flutter counterpart of iOS Liquid Glass:
// a backdrop blur of whatever is behind the surface, a light tint and a soft
// specular rim. Use it only where the design uses glass (floating controls,
// the mini player, badges over art) — never on app bars or toolbars.
//
// ```dart
// Glass(radius: 20, child: MiniPlayer())
// Glass.circle(child: Icon(...))
// ```

class Glass extends StatelessWidget {
  const Glass({
    super.key,
    required this.child,
    this.radius,
    this.tint,
    this.strong = false,
    this.blur = 24,
    this.padding,
  }) : circle = false;

  /// Circle glass (icon buttons, avatars).
  const Glass.circle({super.key, required this.child, this.tint, this.strong = false, this.blur = 24, this.padding})
    : circle = true,
      radius = null;

  final Widget child;

  /// Corner radius; null makes a capsule.
  final double? radius;
  final bool circle;

  /// Optional color mixed into the glass. A tint with its own alpha is used as is.
  final Color? tint;

  /// More opaque variant for small controls over busy art.
  final bool strong;
  final double blur;
  final EdgeInsetsGeometry? padding;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final fill = tint != null
        ? (tint!.a < 1 ? tint! : tint!.withValues(alpha: c.isDark ? 0.28 : 0.22))
        : c.isDark
        ? Colors.white.withValues(alpha: strong ? 0.16 : 0.10)
        : Colors.white.withValues(alpha: strong ? 0.78 : 0.6);
    final shape = circle
        ? const CircleBorder()
        : RoundedSuperellipseBorder(borderRadius: BorderRadius.circular(radius ?? 999));

    return ClipPath(
      clipper: ShapeBorderClipper(shape: shape),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: blur / 2, sigmaY: blur / 2),
        child: CustomPaint(
          foregroundPainter: _RimPainter(shape: shape, dark: c.isDark),
          child: DecoratedBox(
            decoration: ShapeDecoration(shape: shape, color: fill),
            child: padding == null ? child : Padding(padding: padding!, child: child),
          ),
        ),
      ),
    );
  }
}

class _RimPainter extends CustomPainter {
  _RimPainter({required this.shape, required this.dark});
  final ShapeBorder shape;
  final bool dark;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    final colors = dark
        ? [
            Colors.white.withValues(alpha: 0.30),
            Colors.white.withValues(alpha: 0.06),
            Colors.white.withValues(alpha: 0.16),
          ]
        : [
            Colors.white.withValues(alpha: 0.95),
            Colors.black.withValues(alpha: 0.05),
            Colors.black.withValues(alpha: 0.10),
          ];
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.8
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: colors,
      ).createShader(rect);
    canvas.drawPath(shape.getOuterPath(rect.deflate(0.4)), paint);
  }

  @override
  bool shouldRepaint(_RimPainter old) => old.dark != dark || old.shape != shape;
}
