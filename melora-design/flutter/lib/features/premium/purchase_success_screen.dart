import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../design/components.dart';
import '../../design/motion.dart';
import '../../design/theme.dart';
import '../onboarding/spring_in.dart';

/// "All Set!" — shown after a successful premium purchase.
///
/// The hero artwork (glass capsule ring, glow and confirmation seal) is laid
/// out on a 370 × 353 pt card with party emoji confetti over it, kept out of
/// the dark core. The screen uses the same fixed dark surface in both
/// appearances. The art fades and scales in, then the title, message and
/// button follow.
class PurchaseSuccessScreen extends StatefulWidget {
  const PurchaseSuccessScreen({super.key, this.onStart});

  /// "Start Listening". Without it the button pops the screen.
  final VoidCallback? onStart;

  @override
  State<PurchaseSuccessScreen> createState() => _PurchaseSuccessScreenState();
}

class _Piece {
  const _Piece(this.emoji, this.x, this.y, this.size, this.rotation);
  final String emoji;
  final double x, y, size, rotation;
}

/// Emoji centers in the 370 × 353 card coordinate space.
const _pieces = [
  _Piece('🚀', 36, 131.5, 36, -30),
  _Piece('🎉', 84, 46.5, 36, -15),
  _Piece('🔖', 86, 112, 36, 15),
  _Piece('🎉', 280, 47.5, 36, -15),
  _Piece('🎉', 287, 288.5, 36, -15),
  _Piece('🎉', 97.5, 222, 72, -60),
  _Piece('🎉', 281, 182, 96, -4.6),
];

const _card = Size(370, 353);

/// The dark core of the artwork the confetti stays out of (168 × 228 at 101, 62.5).
const _core = Rect.fromLTWH(101, 62.5, 168, 228);

class _PurchaseSuccessScreenState extends State<PurchaseSuccessScreen> {
  Timer? _haptic;

  @override
  void initState() {
    super.initState();
    _haptic = Timer(const Duration(milliseconds: 100), HapticFeedback.mediumImpact);
  }

  @override
  void dispose() {
    _haptic?.cancel();
    super.dispose();
  }

  void _start() {
    final f = widget.onStart;
    f != null ? f() : Navigator.of(context).maybePop();
  }

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        backgroundColor: const Color(0xFF0C0C0C),
        body: Stack(
          children: [
            SafeArea(
              bottom: false,
              child: Padding(
                padding: const EdgeInsets.only(top: 56, bottom: Spacing.md),
                child: Center(
                  child: SingleChildScrollView(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        FittedBox(fit: BoxFit.scaleDown, child: _hero()),
                        const SizedBox(height: 28),
                        _texts(),
                      ],
                    ),
                  ),
                ),
              ),
            ),
            Positioned(
              left: Spacing.md,
              right: Spacing.md,
              bottom: Spacing.md,
              child: Appear(
                delay: const Duration(milliseconds: 900),
                child: Pressable(
                  onTap: _start,
                  child: Container(
                    height: 48,
                    alignment: Alignment.center,
                    decoration: const ShapeDecoration(shape: StadiumBorder(), color: Color(0xFFF3F3F3)),
                    child: const Text(
                      'Start Listening',
                      style: TextStyle(fontSize: 14, fontWeight: FontWeight.w500, color: Colors.black),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// 370 × 353 box; the 402 × 698 artwork overflows it as in the design.
  Widget _hero() {
    return SpringIn(
      delay: const Duration(milliseconds: 100),
      curve: const SpringCurve(response: 0.8, damping: 0.8),
      builder: (context, t, fade, child) => Opacity(
        opacity: fade,
        child: Transform.scale(scale: 0.92 + 0.08 * t, child: child),
      ),
      child: SizedBox.fromSize(
        size: _card,
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            const Positioned(
              left: -16,
              top: -53.5,
              width: 402,
              height: 698.33,
              child: IgnorePointer(
                child: KitImage('purchase-success-art', width: 402, height: 698.33, fit: BoxFit.fill),
              ),
            ),
            Positioned.fill(
              child: IgnorePointer(
                child: ClipPath(
                  clipper: _OutsideCore(),
                  clipBehavior: Clip.antiAlias,
                  child: Stack(
                    clipBehavior: Clip.none,
                    children: [
                      for (final p in _pieces)
                        Positioned(
                          left: p.x - p.size,
                          top: p.y - p.size,
                          width: p.size * 2,
                          height: p.size * 2,
                          child: Center(
                            child: Transform.rotate(
                              angle: p.rotation * math.pi / 180,
                              child: Text(p.emoji, style: TextStyle(fontSize: p.size, height: 1)),
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _texts() {
    const text = Color(0xFFFAFAFA);
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: Spacing.md),
      child: SizedBox(
        width: double.infinity,
        child: Column(
          children: [
            Appear(
              delay: const Duration(milliseconds: 550),
              child: SizedBox(
                height: 28,
                child: Center(
                  child: Text(
                    'All Set!',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600, color: text.withValues(alpha: 0.9)),
                  ),
                ),
              ),
            ),
            const SizedBox(height: Spacing.xs),
            Appear(
              delay: const Duration(milliseconds: 650),
              child: Text(
                'Your subscription is confirmed.\nHappy listening! 🎧',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 14, height: 22 / 14, color: text.withValues(alpha: 0.7)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// The card area minus the artwork's core capsule.
class _OutsideCore extends CustomClipper<Path> {
  @override
  Path getClip(Size size) => Path()
    ..fillType = PathFillType.evenOdd
    ..addRect(Offset.zero & size)
    ..addRRect(RRect.fromRectAndRadius(_core, Radius.circular(_core.width / 2)));

  @override
  bool shouldReclip(_OutsideCore oldClipper) => false;
}
