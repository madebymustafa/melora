import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../design/motion.dart';
import '../../design/theme.dart';

/// A laurel branch that draws itself in once when it appears (growing from
/// the stem), followed by a single shine sweeping up the branch. Use a pair
/// (`leading` / trailing) around a title.
class AnimatedLaurel extends StatefulWidget {
  const AnimatedLaurel({super.key, this.leading = true, this.color, this.height = 40, this.delay = Duration.zero});

  final bool leading;

  /// Defaults to the theme's warning (gold) color.
  final Color? color;
  final double height;
  final Duration delay;

  @override
  State<AnimatedLaurel> createState() => _AnimatedLaurelState();
}

class _AnimatedLaurelState extends State<AnimatedLaurel> with TickerProviderStateMixin {
  late final AnimationController _draw = AnimationController(vsync: this, duration: const Duration(milliseconds: 900));
  late final AnimationController _shine = AnimationController(vsync: this, duration: const Duration(milliseconds: 900));
  bool _started = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return;
    _started = true;
    if (Motion.reduced(context)) {
      _draw.value = 1;
      return;
    }
    Future.delayed(widget.delay, () {
      if (mounted) _draw.forward();
    });
    Future.delayed(widget.delay + const Duration(seconds: 1), () {
      if (mounted) _shine.forward();
    });
  }

  @override
  void dispose() {
    _draw.dispose();
    _shine.dispose();
    super.dispose();
  }

  Widget _laurel(Color color) => Transform.flip(
    flipX: !widget.leading,
    child: SvgPicture.asset(
      'assets/icons/wrapped-laurel.svg',
      height: widget.height * 0.85,
      fit: BoxFit.contain,
      colorFilter: ColorFilter.mode(color, BlendMode.srcIn),
    ),
  );

  @override
  Widget build(BuildContext context) {
    final color = widget.color ?? context.colors.warning;
    final h = widget.height;
    return ExcludeSemantics(
      child: SizedBox(
        width: h * 0.6,
        height: h,
        child: Center(
          child: SizedBox(
            width: h * 0.6,
            height: h * 0.85,
            child: AnimatedBuilder(
              animation: Listenable.merge([_draw, _shine]),
              builder: (context, _) {
                final reveal = Curves.easeOut.transform(_draw.value);
                final s = -1 + 2 * Curves.easeInOut.transform(_shine.value);
                return Stack(
                  alignment: Alignment.bottomCenter,
                  children: [
                    ClipRect(
                      child: Align(
                        alignment: Alignment.bottomCenter,
                        heightFactor: reveal,
                        child: Opacity(opacity: reveal, child: _laurel(color)),
                      ),
                    ),
                    if (_shine.isAnimating)
                      ShaderMask(
                        blendMode: BlendMode.dstIn,
                        shaderCallback: (rect) {
                          final center = 0.5 - s;
                          return LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            stops: [
                              (center - 0.2).clamp(0.0, 1.0),
                              center.clamp(0.0, 1.0),
                              (center + 0.2).clamp(0.0, 1.0),
                            ],
                            colors: [
                              Colors.white.withValues(alpha: 0),
                              Colors.white.withValues(alpha: 0.9),
                              Colors.white.withValues(alpha: 0),
                            ],
                          ).createShader(rect);
                        },
                        child: _laurel(Colors.white),
                      ),
                  ],
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}
