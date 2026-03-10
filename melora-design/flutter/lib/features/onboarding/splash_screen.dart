import 'dart:async';
import 'dart:ui' show ImageFilter;

import 'package:flutter/material.dart';

import '../../design/components.dart';
import '../../design/glass.dart';
import '../../design/motion.dart';
import '../../design/theme.dart';
import 'spring_in.dart';

/// Launch screen, laid out on a 370 × 353 pt canvas.
///
/// Back to front: soft color glows and emojis, three faint outer glass
/// capsules, book covers, then a frosted inner capsule, the core with the
/// logo, and a bottom fade into the background. Calls [onFinish] after
/// [duration].
class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key, this.onFinish, this.duration = const Duration(milliseconds: 2600)});
  final VoidCallback? onFinish;
  final Duration duration;

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _Cover {
  const _Cover(this.id, this.image, this.x, this.y, this.size, this.rotation);
  final int id;
  final String image;
  final double x, y, size, rotation;
}

class _Emoji {
  const _Emoji(this.id, this.glyph, this.x, this.y, this.size);
  final int id;
  final String glyph;
  final double x, y, size;
}

const _canvas = Size(370, 353);

const _covers = [
  _Cover(0, 'cover-ikigai', 92, 80, 78, -16),
  _Cover(1, 'cover-the-lord-of-the-rings', 237, 56, 84, 12),
  _Cover(2, 'cover-1984', 318, 205, 80, 14),
  _Cover(3, 'cover-the-burning-island', 70, 232, 78, -38),
  _Cover(4, 'cover-dune', 226, 286, 88, 8),
];

const _backEmojis = [_Emoji(0, '📮', 36, 131.5, 34), _Emoji(1, '🧠', 84, 46.5, 30)];
const _midEmojis = [_Emoji(2, '🔖', 339, 111, 30), _Emoji(3, '📕', 280, 47.5, 30)];
const _frontEmojis = [_Emoji(4, '🎧', 137, 288.6, 30)];

class _SplashScreenState extends State<SplashScreen> {
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    if (widget.onFinish != null) _timer = Timer(widget.duration, () => widget.onFinish?.call());
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: context.colors.background,
      child: Center(
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: SizedBox.fromSize(
            size: _canvas,
            child: Stack(
              clipBehavior: Clip.none,
              children: [
                const _Glows(),
                ..._emojis(_backEmojis),
                const _OuterCapsule(
                  width: 434,
                  height: 540,
                  x: -32,
                  y: -93.5,
                  delay: 0.42,
                  strength: 0.35,
                  softness: 10,
                ),
                ..._emojis(_midEmojis),
                const _OuterCapsule(width: 362, height: 460, x: 4, y: -53.5, delay: 0.3, strength: 0.6, softness: 2),
                const _OuterCapsule(width: 304, height: 384, x: 33, y: -15.5, delay: 0.18, strength: 0.85, softness: 0),
                ..._emojis(_frontEmojis),
                for (final c in _covers) _CoverTile(cover: c),
                const _InnerGlass(),
                const _BottomFade(),
              ],
            ),
          ),
        ),
      ),
    );
  }

  List<Widget> _emojis(List<_Emoji> items) => [
    for (final e in items)
      _CanvasItem(
        delay: 0.3 + e.id * 0.05,
        curve: const SpringCurve(response: 0.7, damping: 0.6),
        from: 0.3,
        rect: Rect.fromCenter(center: Offset(e.x, e.y), width: e.size * 1.6, height: e.size * 1.6),
        child: Floating(
          amplitude: 4,
          rotation: 5,
          period: Duration(milliseconds: (4 + e.id % 3) * 1000),
          child: Center(
            child: Text(e.glyph, style: TextStyle(fontSize: e.size, height: 1)),
          ),
        ),
      ),
  ];
}

/// Places [child] at [rect] on the canvas and scales it in around the canvas
/// center (as the whole layer grows out from behind the logo).
class _CanvasItem extends StatelessWidget {
  const _CanvasItem({
    required this.rect,
    required this.child,
    required this.delay,
    required this.curve,
    required this.from,
  });

  final Rect rect;
  final Widget child;
  final double delay;
  final Curve curve;
  final double from;

  @override
  Widget build(BuildContext context) => Positioned.fill(
    child: IgnorePointer(
      child: SpringIn(
        delay: Duration(milliseconds: (delay * 1000).round()),
        curve: curve,
        child: Stack(
          clipBehavior: Clip.none,
          children: [Positioned.fromRect(rect: rect, child: child)],
        ),
        builder: (context, t, fade, child) => Opacity(
          opacity: fade,
          child: Transform.scale(scale: from + (1 - from) * t, child: child),
        ),
      ),
    ),
  );
}

class _Glows extends StatelessWidget {
  const _Glows();

  @override
  Widget build(BuildContext context) {
    final dark = context.colors.isDark;
    final purple = dark ? const Color(0xFFBF5AF2) : const Color(0xFFAF52DE);
    final pink = dark ? const Color(0xFFFF375F) : const Color(0xFFFF2D55);
    final cyan = dark ? const Color(0xFF64D2FF) : const Color(0xFF32ADE6);
    Widget glow(Color color, double x, double y, double w, double h) => Positioned(
      left: x,
      top: y,
      width: w,
      height: h,
      child: DecoratedBox(
        decoration: ShapeDecoration(shape: const OvalBorder(), color: color),
      ),
    );
    return Positioned.fill(
      child: IgnorePointer(
        child: TweenAnimationBuilder<double>(
          tween: Tween(begin: 0, end: 0.75),
          duration: const Duration(seconds: 1),
          curve: Curves.easeOut,
          builder: (context, o, child) => Opacity(opacity: o, child: child),
          child: ImageFiltered(
            imageFilter: ImageFilter.blur(sigmaX: 30, sigmaY: 30, tileMode: TileMode.decal),
            child: Stack(
              clipBehavior: Clip.none,
              children: [
                glow(purple, 10, 103, 146, 122),
                glow(pink, 227, 83, 116, 95),
                glow(const Color.fromRGBO(140, 153, 255, 1), 117, 9, 132, 64),
                glow(cyan, 237, 11, 71, 59),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Clear glass capsule; outer rings are fainter (`strength`) and softer
/// edged (`softness`).
class _OuterCapsule extends StatelessWidget {
  const _OuterCapsule({
    required this.width,
    required this.height,
    required this.x,
    required this.y,
    required this.delay,
    required this.strength,
    required this.softness,
  });

  final double width, height, x, y, delay, strength, softness;

  @override
  Widget build(BuildContext context) {
    Widget capsule = DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(999),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05 * strength),
            blurRadius: 24,
            offset: const Offset(0, 14),
          ),
        ],
      ),
      child: Glass(tint: Colors.white.withValues(alpha: 0.04), blur: 6, child: const SizedBox.expand()),
    );
    if (softness > 0) {
      capsule = ImageFiltered(
        imageFilter: ImageFilter.blur(sigmaX: softness / 2, sigmaY: softness / 2, tileMode: TileMode.decal),
        child: capsule,
      );
    }
    return _CanvasItem(
      delay: delay,
      curve: const SpringCurve(response: 0.65, damping: 0.78),
      from: 0.25,
      rect: Rect.fromLTWH(x, y, width, height),
      child: Opacity(opacity: strength, child: capsule),
    );
  }
}

class _CoverTile extends StatelessWidget {
  const _CoverTile({required this.cover});
  final _Cover cover;

  @override
  Widget build(BuildContext context) {
    final s = cover.size;
    return _CanvasItem(
      delay: 0.15 + cover.id * 0.05,
      curve: const SpringCurve(response: 0.9, damping: 0.75),
      from: 0.6,
      rect: Rect.fromCenter(center: Offset(cover.x, cover.y), width: s, height: s),
      child: Floating(
        amplitude: 3,
        rotation: 1.5,
        period: Duration(milliseconds: (5 + cover.id % 3) * 1000),
        child: Transform.rotate(
          angle: cover.rotation * 3.1415926535 / 180,
          child: Container(
            width: s,
            height: s,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(8),
              boxShadow: [
                BoxShadow(color: Colors.black.withValues(alpha: 0.2), blurRadius: 10, offset: const Offset(0, 6)),
              ],
            ),
            child: ClipRSuperellipse(
              borderRadius: BorderRadius.circular(8),
              child: KitImage(cover.image, width: s, height: s),
            ),
          ),
        ),
      ),
    );
  }
}

/// Inner glass capsule (236 × 298 at 67, 27.5) with the core and logo on top.
class _InnerGlass extends StatelessWidget {
  const _InnerGlass();

  static const _frame = Rect.fromLTWH(67, 27.5, 236, 298);

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return _CanvasItem(
      delay: 0.05,
      curve: const SpringCurve(response: 0.55, damping: 0.72),
      from: 0.3,
      rect: Offset.zero & _canvas,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Positioned.fromRect(
            rect: _frame,
            child: Glass(tint: Colors.white.withValues(alpha: 0.04), blur: 6, child: const SizedBox.expand()),
          ),
          Positioned(
            left: _frame.left + 32,
            top: _frame.top + 45,
            width: 168,
            height: 208,
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: c.background,
                borderRadius: BorderRadius.circular(999),
                boxShadow: [
                  BoxShadow(color: Colors.black.withValues(alpha: 0.08), blurRadius: 20, offset: const Offset(0, 8)),
                ],
              ),
            ),
          ),
          Positioned.fromRect(
            rect: Rect.fromCenter(
              center: Offset(_frame.left + 78.5 + 39.5, _frame.top + 100.5 + 48.5),
              width: 110,
              height: 97,
            ),
            child: SpringIn(
              delay: const Duration(milliseconds: 220),
              curve: Motion.pop,
              duration: Motion.springDuration,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const KitImage('logo-icon', height: 60, fit: BoxFit.contain),
                  const SizedBox(height: 6),
                  Text(
                    'Melora',
                    style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.w800,
                      fontStyle: FontStyle.italic,
                      height: 1.2,
                      color: c.foreground,
                    ),
                  ),
                ],
              ),
              builder: (context, t, fade, child) {
                final blur = 8 * (1 - fade);
                return Opacity(
                  opacity: fade,
                  child: Transform.scale(
                    scale: 0.6 + 0.4 * t,
                    child: blur < 0.1
                        ? child
                        : ImageFiltered(
                            imageFilter: ImageFilter.blur(sigmaX: blur / 2, sigmaY: blur / 2),
                            child: child,
                          ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

/// Fades the lower part into the background (402 × 341 at -16, 163.5).
class _BottomFade extends StatelessWidget {
  const _BottomFade();

  @override
  Widget build(BuildContext context) {
    final bg = context.colors.background;
    return Positioned(
      left: -16,
      top: 163.5,
      width: 402,
      height: 341,
      child: IgnorePointer(
        child: DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [bg.withValues(alpha: 0), bg],
            ),
          ),
        ),
      ),
    );
  }
}
