import 'dart:math' as math;
import 'dart:ui' show ImageFilter;

import 'package:flutter/material.dart';

import '../../design/components.dart';
import '../../design/motion.dart';
import '../../design/theme.dart';

/// Half-arc progress hero: translucent glass rings, fanned book covers, emoji
/// and soft glows behind a dark core that shows the completed percentage,
/// wrapped by a white progress arc. The lower half fades into the card.
///
/// The artwork is laid out on a 370 pt canvas that stays centered while the
/// card fills the available width.
class GoalProgressHero extends StatelessWidget {
  const GoalProgressHero({super.key, required this.progress});
  final double progress;

  static const _canvas = Size(370, 198);
  static const _center = Offset(189, 169.5);
  static const _ringCenter = Offset(189, 176.5);

  static const _covers = [
    ('cover-1984', Size(84, 100), 22.0, Offset(321, 102)),
    ('cover-dune', Size(96, 114), 12.0, Offset(229.5, 82)),
    ('cover-the-two-towers', Size(88, 112), -14.0, Offset(148.5, 97.5)),
    ('cover-ikigai', Size(80, 100), -20.0, Offset(92.5, 138)),
  ];

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final cardFill = c.isDark ? const Color(0xFF1A1B1F) : Colors.white;
    final percent = (progress * 100).round();
    return Semantics(
      label: 'Goal progress',
      value: '$percent%',
      child: ExcludeSemantics(
        child: Container(
          height: _canvas.height,
          width: double.infinity,
          clipBehavior: Clip.antiAlias,
          decoration: ShapeDecoration(
            color: cardFill,
            shape: RoundedSuperellipseBorder(borderRadius: BorderRadius.circular(Radii.lg)),
          ),
          foregroundDecoration: ShapeDecoration(
            shape: RoundedSuperellipseBorder(
              borderRadius: BorderRadius.circular(Radii.lg),
              side: BorderSide(color: c.border, width: 0.5),
            ),
          ),
          child: Stack(
            children: [
              Positioned.fill(
                child: OverflowBox(
                  minWidth: _canvas.width,
                  maxWidth: _canvas.width,
                  minHeight: _canvas.height,
                  maxHeight: _canvas.height,
                  alignment: Alignment.topCenter,
                  child: SizedBox.fromSize(size: _canvas, child: _artwork(percent)),
                ),
              ),
              Positioned(
                left: 0,
                right: 0,
                bottom: 0,
                height: 80,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [cardFill.withValues(alpha: 0), cardFill],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _artwork(int percent) => Stack(
    clipBehavior: Clip.none,
    children: [
      _glow(const Color(0xFFF472B6), const Rect.fromLTWH(10, 103, 146, 122)),
      _glow(const Color(0xFF38BDF8), const Rect.fromLTWH(117, 9, 132, 64)),
      _glow(const Color(0xFFFB923C), const Rect.fromLTWH(227, 83, 116, 95)),
      _ring(435),
      _ring(363),
      _emoji('\u{1F4EE}', 34, const Offset(36, 131)),
      _emoji('\u{1F9E0}', 28, const Offset(84, 46)),
      _emoji('\u{1F516}', 28, const Offset(339, 111)),
      _emoji('\u{1F4D5}', 28, const Offset(280, 47)),
      for (final (name, size, angle, center) in _covers)
        _at(
          center,
          size,
          Transform.rotate(
            angle: angle * math.pi / 180,
            child: ClipRSuperellipse(
              borderRadius: BorderRadius.circular(6),
              child: KitImage(name, width: size.width, height: size.height),
            ),
          ),
        ),
      _ring(305),
      _at(
        _center,
        const Size.square(173),
        DecoratedBox(
          decoration: BoxDecoration(shape: BoxShape.circle, color: Colors.black.withValues(alpha: 0.88)),
        ),
      ),
      _at(
        const Offset(189, 144),
        const Size(160, 60),
        Column(
          mainAxisAlignment: MainAxisAlignment.center,
          spacing: Spacing.xxs,
          children: [
            Text(
              '$percent%',
              style: const TextStyle(fontSize: 28, fontWeight: FontWeight.w600, color: Colors.white),
            ),
            Text('Completed', style: AppType.xs.copyWith(color: Colors.white.withValues(alpha: 0.7))),
          ],
        ),
      ),
      _at(_center, const Size.square(197), _ProgressArc(progress: progress)),
    ],
  );

  static Widget _at(Offset center, Size size, Widget child) => Positioned(
    left: center.dx - size.width / 2,
    top: center.dy - size.height / 2,
    width: size.width,
    height: size.height,
    child: child,
  );

  static Widget _glow(Color color, Rect rect) => Positioned.fromRect(
    rect: rect,
    child: ImageFiltered(
      imageFilter: ImageFilter.blur(sigmaX: 12, sigmaY: 12, tileMode: TileMode.decal),
      child: DecoratedBox(
        decoration: ShapeDecoration(shape: const OvalBorder(), color: color.withValues(alpha: 0.5)),
      ),
    ),
  );

  /// A thin ring of clear glass; covers behind it refract and blur.
  static Widget _ring(double diameter) {
    final width = diameter > 400
        ? 34.0
        : diameter > 340
        ? 28.0
        : 22.0;
    return _at(_ringCenter, Size.square(diameter), _GlassBand(width: width));
  }

  static Widget _emoji(String text, double size, Offset at) => _at(
    at,
    Size.square(size * 1.5),
    Center(
      child: Text(text, style: TextStyle(fontSize: size, height: 1)),
    ),
  );
}

/// Circular band of clear glass.
class _GlassBand extends StatelessWidget {
  const _GlassBand({required this.width});
  final double width;

  @override
  Widget build(BuildContext context) => ClipPath(
    clipper: _BandClipper(width),
    child: BackdropFilter(
      filter: ImageFilter.blur(sigmaX: 3, sigmaY: 3),
      child: CustomPaint(painter: _BandPainter(width), child: const SizedBox.expand()),
    ),
  );
}

Path _bandPath(Size size, double width) {
  final rect = Offset.zero & size;
  return Path()
    ..fillType = PathFillType.evenOdd
    ..addOval(rect)
    ..addOval(rect.deflate(width));
}

class _BandClipper extends CustomClipper<Path> {
  _BandClipper(this.width);
  final double width;
  @override
  Path getClip(Size size) => _bandPath(size, width);
  @override
  bool shouldReclip(_BandClipper old) => old.width != width;
}

class _BandPainter extends CustomPainter {
  _BandPainter(this.width);
  final double width;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    canvas.drawPath(_bandPath(size, width), Paint()..color = Colors.white.withValues(alpha: 0.06));
    final rim = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.8
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [Colors.white.withValues(alpha: 0.35), Colors.white.withValues(alpha: 0.08)],
      ).createShader(rect);
    canvas.drawOval(rect.deflate(0.4), rim);
    canvas.drawOval(rect.deflate(width - 0.4), rim);
  }

  @override
  bool shouldRepaint(_BandPainter old) => old.width != width;
}

/// Half-arc track and animated progress (top half of a 191 pt circle).
class _ProgressArc extends StatefulWidget {
  const _ProgressArc({required this.progress});
  final double progress;

  @override
  State<_ProgressArc> createState() => _ProgressArcState();
}

class _ProgressArcState extends State<_ProgressArc> {
  double _from = 0;
  double _to = 0;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_to != 0 || _from != 0) return;
    if (Motion.reduced(context)) {
      _from = _to = widget.progress;
    } else {
      Future.delayed(const Duration(milliseconds: 200), () {
        if (mounted) setState(() => _to = widget.progress);
      });
    }
  }

  @override
  void didUpdateWidget(_ProgressArc old) {
    super.didUpdateWidget(old);
    if (old.progress != widget.progress) {
      _from = _to;
      _to = widget.progress;
    }
  }

  @override
  Widget build(BuildContext context) => TweenAnimationBuilder<double>(
    tween: Tween(begin: _from, end: _to),
    duration: const Duration(milliseconds: 1000),
    curve: Motion.spring,
    builder: (_, v, _) => CustomPaint(painter: _ArcPainter(v)),
  );
}

class _ArcPainter extends CustomPainter {
  _ArcPainter(this.value);
  final double value;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Rect.fromCenter(center: size.center(Offset.zero), width: 191, height: 191);
    Paint stroke(Color color) => Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 6
      ..strokeCap = StrokeCap.round;
    canvas.drawArc(rect, math.pi, math.pi, false, stroke(Colors.white.withValues(alpha: 0.22)));
    final sweep = math.pi * value.clamp(0.0, 1.0);
    if (sweep > 0) canvas.drawArc(rect, math.pi, sweep, false, stroke(Colors.white));
  }

  @override
  bool shouldRepaint(_ArcPainter old) => old.value != value;
}
