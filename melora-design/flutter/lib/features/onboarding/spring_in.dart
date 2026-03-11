import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/physics.dart';

import '../../design/motion.dart';

/// A spring described by its response (seconds) and damping fraction,
/// usable as a [Curve]. Pair it with [SpringCurve.duration].
class SpringCurve extends Curve {
  const SpringCurve({this.response = 0.55, this.damping = 0.825});

  /// Seconds for one undamped oscillation.
  final double response;

  /// Damping ratio (1 = no overshoot).
  final double damping;

  /// Time the spring needs to settle.
  Duration get duration => Duration(milliseconds: (response * 1000 * (damping < 0.7 ? 1.9 : 1.5)).round());

  @override
  double transformInternal(double t) {
    final k = math.pow(2 * math.pi / response, 2).toDouble();
    final sim = SpringSimulation(SpringDescription.withDampingRatio(mass: 1, stiffness: k, ratio: damping), 0, 1, 0);
    return sim.x(t * duration.inMilliseconds / 1000);
  }
}

/// Builds [builder] with an animation value that runs from 0 to 1 after
/// [delay] while [visible] is true, and back to 0 when it turns false
/// ([onHidden] fires once fully hidden).
///
/// `t` follows [curve] (it may overshoot 1); `fade` is a clamped ease-out
/// value suitable for opacity.
class SpringIn extends StatefulWidget {
  const SpringIn({
    super.key,
    required this.builder,
    this.child,
    this.visible = true,
    this.delay = Duration.zero,
    this.curve = const SpringCurve(),
    this.duration,
    this.onHidden,
  });

  final Widget Function(BuildContext context, double t, double fade, Widget? child) builder;
  final Widget? child;
  final bool visible;
  final Duration delay;
  final Curve curve;
  final Duration? duration;
  final VoidCallback? onHidden;

  @override
  State<SpringIn> createState() => _SpringInState();
}

class _SpringInState extends State<SpringIn> with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: _duration,
    reverseDuration: const Duration(milliseconds: 280),
  );

  Duration get _duration {
    if (widget.duration != null) return widget.duration!;
    final curve = widget.curve;
    if (curve is SpringCurve) return curve.duration;
    return Motion.springDuration;
  }

  @override
  void initState() {
    super.initState();
    _c.addStatusListener((s) {
      if (s == AnimationStatus.dismissed && !widget.visible) widget.onHidden?.call();
    });
    if (widget.visible) _show();
  }

  void _show() {
    if (widget.delay == Duration.zero) {
      _c.forward();
    } else {
      Future.delayed(widget.delay, () {
        if (mounted && widget.visible) _c.forward();
      });
    }
  }

  @override
  void didUpdateWidget(SpringIn old) {
    super.didUpdateWidget(old);
    if (widget.visible != old.visible) {
      if (widget.visible) {
        _show();
      } else {
        _c.reverse();
      }
    }
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final reduce = Motion.reduced(context);
    return AnimatedBuilder(
      animation: _c,
      child: widget.child,
      builder: (context, child) {
        final v = _c.value;
        final t = reduce || _c.status == AnimationStatus.reverse
            ? Curves.easeOut.transform(v)
            : widget.curve.transform(v);
        final fade = Curves.easeOut.transform(v.clamp(0.0, 1.0));
        return widget.builder(context, reduce ? 1 : t, fade, child);
      },
    );
  }
}
