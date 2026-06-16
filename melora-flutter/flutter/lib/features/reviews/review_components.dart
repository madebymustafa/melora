import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../design/kit_icon.dart';
import '../../design/motion.dart';
import '../../design/theme.dart';

// Shared building blocks for the review screens.

/// Interactive 1–5 star input. Tap or drag across the stars to set a score;
/// each newly selected star bounces and fires a selection haptic.
///
/// The input never takes keyboard focus, so a text field next to it stays
/// focused (and its keyboard stays up) while rating.
class StarRatingInput extends StatefulWidget {
  const StarRatingInput({
    super.key,
    required this.rating,
    required this.onChanged,
    this.size = 40,
    this.spacing = 12,
    this.filledColor,
    this.emptyColor,
  });

  final int rating;
  final ValueChanged<int> onChanged;
  final double size;
  final double spacing;
  final Color? filledColor;
  final Color? emptyColor;

  @override
  State<StarRatingInput> createState() => _StarRatingInputState();
}

class _StarRatingInputState extends State<StarRatingInput> {
  int? _popped;
  Timer? _popTimer;

  @override
  void dispose() {
    _popTimer?.cancel();
    super.dispose();
  }

  void _select(double x) {
    final pitch = widget.size + widget.spacing;
    final index = math.min(5, math.max(1, (x / pitch).floor() + 1));
    if (index == widget.rating) return;
    HapticFeedback.selectionClick();
    setState(() => _popped = index);
    widget.onChanged(index);
    _popTimer?.cancel();
    _popTimer = Timer(const Duration(milliseconds: 180), () {
      if (mounted && _popped == index) setState(() => _popped = null);
    });
  }

  void _set(int value) {
    final v = value.clamp(1, 5);
    if (v != widget.rating) {
      HapticFeedback.selectionClick();
      widget.onChanged(v);
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final filled = widget.filledColor ?? c.warning;
    final empty = widget.emptyColor ?? c.fg(0.25);
    return Semantics(
      label: 'Rating',
      value: '${widget.rating} of 5 stars',
      increasedValue: '${math.min(5, widget.rating + 1)} of 5 stars',
      decreasedValue: '${math.max(1, widget.rating - 1)} of 5 stars',
      onIncrease: () => _set(widget.rating + 1),
      onDecrease: () => _set(widget.rating - 1),
      textDirection: Directionality.of(context),
      child: ExcludeSemantics(
        // A plain gesture recognizer: it never requests focus, so the
        // keyboard of a focused text field is not dismissed.
        child: TextFieldTapRegion(
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onPanDown: (d) => _select(d.localPosition.dx),
            onPanUpdate: (d) => _select(d.localPosition.dx),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                for (var i = 1; i <= 5; i++) ...[
                  if (i > 1) SizedBox(width: widget.spacing),
                  Appear(
                    delay: Duration(milliseconds: 60 * i),
                    scale: 0.4,
                    offset: 0,
                    curve: Motion.pop,
                    child: AnimatedRotation(
                      turns: _popped == i ? -14 / 360 : 0,
                      duration: const Duration(milliseconds: 300),
                      curve: Motion.pop,
                      child: AnimatedScale(
                        scale: _popped == i ? 1.4 : 1,
                        duration: const Duration(milliseconds: 300),
                        curve: Motion.pop,
                        child: SizedBox.square(
                          dimension: widget.size,
                          child: Center(
                            child: KitIcon(
                              i <= widget.rating ? 'icon-star-filled' : 'icon-star',
                              size: widget.size * 0.6,
                              color: i <= widget.rating ? filled : empty,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Read-only row of stars drawn with the kit's star icon. Supports a trailing
/// half star; empty positions are left out, as in the design.
class StarRatingDisplay extends StatelessWidget {
  const StarRatingDisplay({super.key, required this.rating, this.size = 14, this.spacing = 2, this.color});
  final double rating;
  final double size;
  final double spacing;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final tint = color ?? context.colors.foreground;
    final stars = <Widget>[];
    for (var i = 1; i <= 5; i++) {
      final value = rating - (i - 1);
      if (value >= 0.75) {
        stars.add(KitIcon('icon-star-filled', size: size, color: tint));
      } else if (value >= 0.25) {
        stars.add(
          SizedBox.square(
            dimension: size,
            child: Stack(
              children: [
                KitIcon('icon-star', size: size, color: tint),
                ClipRect(
                  child: Align(
                    alignment: Alignment.centerLeft,
                    widthFactor: 0.5,
                    child: KitIcon('icon-star-filled', size: size, color: tint),
                  ),
                ),
              ],
            ),
          ),
        );
      }
    }
    return Semantics(
      label: 'Rated ${rating.toStringAsFixed(1)} out of 5',
      child: ExcludeSemantics(
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (var i = 0; i < stars.length; i++) ...[if (i > 0) SizedBox(width: spacing), stars[i]],
          ],
        ),
      ),
    );
  }
}
