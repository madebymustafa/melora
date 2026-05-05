import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../design/motion.dart';

/// Gives a child a gentle 3D "holo card" feel:
/// - On appear it rises in, sways once while a glossy glare sweeps across it,
///   then settles flat and stays still.
/// - While touched, the touched point lifts toward the viewer and the glare
///   follows the finger; releasing springs it back.
///
/// ```dart
/// TiltEffect(radius: Radii.sm, child: BookCover.book(book, width: 256))
/// ```
class TiltEffect extends StatefulWidget {
  const TiltEffect({super.key, required this.child, this.maxAngle = 12, this.radius = 12, this.shadows});
  final Widget child;

  /// Drop shadows drawn behind the tilting surface (they fade in with it).
  final List<BoxShadow>? shadows;

  /// Maximum tilt in degrees.
  final double maxAngle;
  final double radius;

  @override
  State<TiltEffect> createState() => _TiltEffectState();
}

class _TiltEffectState extends State<TiltEffect> with TickerProviderStateMixin {
  static const _introStart = Offset(0.7, -0.5);
  static const _introMid = Offset(-0.45, 0.3);

  late final AnimationController _appear = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 850),
  );
  late final AnimationController _intro = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 2300),
  );
  late final AnimationController _release = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 650),
  );

  /// Normalized touch point (-1…1), null when not touched.
  Offset? _touch;
  Offset _releaseFrom = Offset.zero;

  @override
  void initState() {
    super.initState();
    Future.delayed(const Duration(milliseconds: 50), () {
      if (mounted) _appear.forward();
    });
    _intro.forward();
  }

  @override
  void dispose() {
    _appear.dispose();
    _intro.dispose();
    _release.dispose();
    super.dispose();
  }

  /// One entrance sway, then come to rest.
  Offset get _introPoint {
    final ms = _intro.value * 2300;
    if (ms < 200) return _introStart;
    if (ms < 1400) {
      final t = Curves.easeInOut.transform((ms - 200) / 1200);
      return Offset.lerp(_introStart, _introMid, t)!;
    }
    final t = Motion.pop.transform(((ms - 1400) / 900).clamp(0, 1));
    return Offset.lerp(_introMid, Offset.zero, t)!;
  }

  Offset get _point {
    if (_touch != null) return _touch!;
    if (_release.isAnimating) {
      return Offset.lerp(_releaseFrom, _introPoint, Motion.pop.transform(_release.value))!;
    }
    return _introPoint;
  }

  void _update(Offset local, Size size) {
    final x = (local.dx / size.width * 2 - 1).clamp(-1.0, 1.0);
    final y = (local.dy / size.height * 2 - 1).clamp(-1.0, 1.0);
    _release.stop();
    setState(() => _touch = Offset(x, y));
  }

  void _end() {
    if (_touch == null) return;
    _releaseFrom = _touch!;
    setState(() => _touch = null);
    _release.forward(from: 0);
  }

  @override
  Widget build(BuildContext context) {
    if (Motion.reduced(context)) return _shadowed(widget.child);
    final deg = math.pi / 180;
    return LayoutBuilder(
      builder: (context, box) {
        final size = box.biggest;
        return GestureDetector(
          onPanDown: (d) => _update(d.localPosition, size),
          onPanUpdate: (d) => _update(d.localPosition, size),
          onPanEnd: (_) => _end(),
          onPanCancel: _end,
          child: AnimatedBuilder(
            animation: Listenable.merge([_appear, _intro, _release]),
            builder: (context, _) {
              final p = _point;
              final a = Motion.spring.transform(_appear.value);
              final tilt = Matrix4.identity()
                ..setEntry(3, 2, 0.0015)
                ..rotateX(-p.dy * widget.maxAngle * deg)
                ..rotateY(p.dx * widget.maxAngle * deg);
              final entrance = Matrix4.identity()
                ..setEntry(3, 2, 0.0015)
                ..rotateX((1 - a) * 18 * deg);
              return Opacity(
                opacity: Curves.easeOut.transform(_appear.value),
                child: Transform(
                  alignment: Alignment.center,
                  transform: entrance,
                  child: Transform.scale(
                    scale: 0.86 + 0.14 * a,
                    child: _shadowed(
                      AnimatedScale(
                        scale: _touch == null ? 1 : 1.04,
                        duration: const Duration(milliseconds: 250),
                        curve: Curves.easeOut,
                        child: Transform(
                          alignment: Alignment.center,
                          transform: tilt,
                          child: ClipRSuperellipse(
                            borderRadius: BorderRadius.circular(widget.radius),
                            child: Stack(
                              fit: StackFit.passthrough,
                              children: [
                                widget.child,
                                Positioned.fill(child: IgnorePointer(child: _glare(p))),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              );
            },
          ),
        );
      },
    );
  }

  Widget _shadowed(Widget child) {
    if (widget.shadows == null) return child;
    return DecoratedBox(
      decoration: ShapeDecoration(
        shape: RoundedSuperellipseBorder(borderRadius: BorderRadius.circular(widget.radius)),
        shadows: widget.shadows,
      ),
      child: child,
    );
  }

  /// Specular highlight that sits opposite the tilt, like light on glass.
  Widget _glare(Offset p) {
    Alignment unit(double x, double y) => Alignment(x * 2 - 1, y * 2 - 1);
    return DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: unit(0.5 - p.dx * 0.6 - 0.4, 0.5 - p.dy * 0.6 - 0.4),
          end: unit(0.5 - p.dx * 0.6 + 0.6, 0.5 - p.dy * 0.6 + 0.6),
          stops: const [0, 0.45, 0.6, 1],
          colors: [
            Colors.white.withValues(alpha: 0),
            Colors.white.withValues(alpha: 0.28),
            Colors.white.withValues(alpha: 0.05),
            Colors.white.withValues(alpha: 0),
          ],
        ),
      ),
    );
  }
}
