import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/physics.dart';
import 'package:flutter/services.dart';

// Motion presets
//
// All animation goes through these helpers so timing feels consistent and can
// be tuned in one place. Every helper respects the system "reduce motion"
// setting (`MediaQuery.disableAnimations`): entrances become simple fades and
// looping ambient motion stops.

class Motion {
  /// Default spring curve for entrances and state changes.
  static const spring = _SpringCurve(damping: 0.78);

  /// Bouncier spring for celebratory "pop" moments.
  static const pop = _SpringCurve(damping: 0.55);

  /// Calm ease for step and page changes.
  static const smooth = Curves.easeInOutCubic;
  static const smoothDuration = Duration(milliseconds: 380);
  static const springDuration = Duration(milliseconds: 650);

  /// Delay between staggered elements.
  static const stagger = Duration(milliseconds: 80);

  static bool reduced(BuildContext context) => MediaQuery.maybeDisableAnimationsOf(context) ?? false;
}

/// Critically/under-damped spring as a [Curve] (response ≈ duration).
class _SpringCurve extends Curve {
  const _SpringCurve({required this.damping});
  final double damping;

  @override
  double transformInternal(double t) {
    final sim = SpringSimulation(SpringDescription.withDampingRatio(mass: 1, stiffness: 180, ratio: damping), 0, 1, 0);
    // Map 0…1 onto ~0.65 s of simulated time.
    return sim.x(t * 0.65);
  }
}

/// Entrance animation: the child fades in, scales up slightly and rises into place.
class Appear extends StatefulWidget {
  const Appear({
    super.key,
    required this.child,
    this.delay = Duration.zero,
    this.scale = 0.92,
    this.offset = 12,
    this.duration = Motion.springDuration,
    this.curve = Motion.spring,
  });

  /// Staggered helper: `Appear.index(i, child: ...)`.
  const Appear.index(int index, {super.key, required this.child, this.scale = 0.96, this.offset = 12})
    : delay = const Duration(milliseconds: 80) * index,
      duration = Motion.springDuration,
      curve = Motion.spring;

  final Widget child;
  final Duration delay;
  final double scale;
  final double offset;
  final Duration duration;
  final Curve curve;

  @override
  State<Appear> createState() => _AppearState();
}

class _AppearState extends State<Appear> with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(vsync: this, duration: widget.duration);

  @override
  void initState() {
    super.initState();
    Future.delayed(widget.delay, () {
      if (mounted) _c.forward();
    });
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
        final t = reduce ? _c.value : widget.curve.transform(_c.value);
        final fade = Curves.easeOut.transform(_c.value.clamp(0, 1));
        return Opacity(
          opacity: fade,
          child: reduce
              ? child
              : Transform.translate(
                  offset: Offset(0, (1 - t) * widget.offset),
                  child: Transform.scale(scale: widget.scale + (1 - widget.scale) * t, child: child),
                ),
        );
      },
    );
  }
}

/// Continuous, subtle floating motion for decorative background elements.
class Floating extends StatefulWidget {
  const Floating({
    super.key,
    required this.child,
    this.amplitude = 6,
    this.rotation = 4,
    this.period = const Duration(seconds: 4),
    this.phase = 0,
  });

  final Widget child;
  final double amplitude;

  /// Degrees.
  final double rotation;
  final Duration period;
  final double phase;

  @override
  State<Floating> createState() => _FloatingState();
}

class _FloatingState extends State<Floating> with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(vsync: this, duration: widget.period);

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (Motion.reduced(context)) {
      _c.stop();
    } else if (!_c.isAnimating) {
      _c.repeat();
    }
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: _c,
    child: widget.child,
    builder: (context, child) {
      final a = (_c.value + widget.phase) * 2 * math.pi;
      final s = math.sin(a);
      return Transform.translate(
        offset: Offset(widget.amplitude * 0.4 * math.cos(a), -widget.amplitude * s),
        child: Transform.rotate(angle: widget.rotation * s * math.pi / 180, child: child),
      );
    },
  );
}

/// Slow, barely noticeable scale pulse that keeps a hero element alive.
class Breathing extends StatefulWidget {
  const Breathing({super.key, required this.child, this.amount = 0.02, this.period = const Duration(seconds: 4)});
  final Widget child;
  final double amount;
  final Duration period;

  @override
  State<Breathing> createState() => _BreathingState();
}

class _BreathingState extends State<Breathing> with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(vsync: this, duration: widget.period);

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (Motion.reduced(context)) {
      _c.stop();
    } else if (!_c.isAnimating) {
      _c.repeat();
    }
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: _c,
    child: widget.child,
    builder: (context, child) =>
        Transform.scale(scale: 1 + widget.amount * (0.5 - 0.5 * math.cos(_c.value * 2 * math.pi)), child: child),
  );
}

/// Shrinks and dims slightly while pressed. Use for any tappable card or button.
class Pressable extends StatefulWidget {
  const Pressable({
    super.key,
    required this.child,
    required this.onTap,
    this.onLongPress,
    this.scale = 0.95,
    this.haptic = false,
    this.semanticLabel,
  });

  final Widget child;
  final VoidCallback? onTap;
  final VoidCallback? onLongPress;
  final double scale;
  final bool haptic;
  final String? semanticLabel;

  @override
  State<Pressable> createState() => _PressableState();
}

class _PressableState extends State<Pressable> {
  bool _down = false;

  void _set(bool v) {
    if (_down != v) setState(() => _down = v);
  }

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: widget.semanticLabel,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTapDown: widget.onTap == null ? null : (_) => _set(true),
        onTapCancel: () => _set(false),
        onTapUp: (_) => _set(false),
        onTap: widget.onTap == null
            ? null
            : () {
                if (widget.haptic) HapticFeedback.lightImpact();
                widget.onTap!();
              },
        onLongPress: widget.onLongPress,
        child: AnimatedScale(
          scale: _down ? widget.scale : 1,
          duration: const Duration(milliseconds: 180),
          curve: Curves.easeOutBack,
          child: AnimatedOpacity(
            opacity: _down ? 0.8 : 1,
            duration: const Duration(milliseconds: 150),
            child: widget.child,
          ),
        ),
      ),
    );
  }
}
