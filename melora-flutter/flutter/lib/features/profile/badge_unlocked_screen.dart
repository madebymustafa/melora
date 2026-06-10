import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/services.dart';
import 'package:share_plus/share_plus.dart';

import '../../design/kit_icon.dart';
import '../../design/kit_widgets.dart';
import '../../design/motion.dart';
import '../../design/theme.dart';
import 'profile_shared.dart';

/// Celebration sheet for a newly earned badge: the medal pops in with a
/// confetti burst and a success haptic.
class BadgeUnlockedScreen extends StatefulWidget {
  const BadgeUnlockedScreen({super.key, this.onClose, this.badge = ProfileBadge.sciFiVoyager});
  final VoidCallback? onClose;
  final ProfileBadge badge;

  @override
  State<BadgeUnlockedScreen> createState() => _BadgeUnlockedScreenState();
}

class _BadgeUnlockedScreenState extends State<BadgeUnlockedScreen> with SingleTickerProviderStateMixin {
  late final _reveal = AnimationController(vsync: this, duration: Motion.springDuration);
  bool _burst = false;
  bool _reduced = false;

  @override
  void initState() {
    super.initState();
    Future.delayed(const Duration(milliseconds: 300), () {
      if (!mounted) return;
      _reduced = Motion.reduced(context);
      _reveal.duration = _reduced ? const Duration(milliseconds: 300) : Motion.springDuration;
      _reveal.forward();
      HapticFeedback.heavyImpact();
      setState(() => _burst = !_reduced);
    });
  }

  @override
  void dispose() {
    _reveal.dispose();
    super.dispose();
  }

  void _close() => widget.onClose != null ? widget.onClose!() : Navigator.of(context).maybePop();

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final badge = widget.badge;
    return Material(
      color: c.elevated,
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(Spacing.md),
          child: AnimatedBuilder(
            animation: _reveal,
            builder: (context, _) {
              final t = _reduced ? Curves.easeOut.transform(_reveal.value) : Motion.pop.transform(_reveal.value);
              final fade = _reveal.value.clamp(0.0, 1.0);
              return Column(
                children: [
                  GoalSheetHeader(title: 'Badge Unlocked!', onClose: _close),
                  const SizedBox(height: Spacing.lg),
                  const Spacer(),
                  _medal(t, fade),
                  const SizedBox(height: Spacing.lg),
                  Opacity(
                    opacity: fade,
                    child: Transform.translate(
                      offset: Offset(0, 12 * (1 - t)),
                      child: Text(
                        "You've just earned the ${badge.name} badge. ${badge.message}",
                        textAlign: TextAlign.center,
                        style: AppType.base.copyWith(color: c.fg(0.8)),
                      ),
                    ),
                  ),
                  const Spacer(flex: 2),
                  const SizedBox(height: Spacing.lg),
                  Opacity(
                    opacity: fade,
                    child: Transform.translate(offset: Offset(0, 20 * (1 - t)), child: _actions(context)),
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }

  Widget _medal(double t, double fade) {
    final badge = widget.badge;
    return Semantics(
      label: badge.name,
      child: SizedBox(
        height: 280,
        width: double.infinity,
        child: Stack(
          alignment: Alignment.center,
          clipBehavior: Clip.none,
          children: [
            if (_burst) const Positioned.fill(child: IgnorePointer(child: _ConfettiBurst())),
            Opacity(
              opacity: fade,
              child: Transform.rotate(
                angle: _reduced ? 0 : (1 - t) * -25 * math.pi / 180,
                child: Transform.scale(
                  scale: 0.2 + 0.8 * t,
                  child: BadgeArt(badge: badge, size: 220),
                ),
              ),
            ),
            Transform.translate(
              offset: const Offset(0, 92),
              child: Opacity(
                opacity: fade,
                child: Transform.scale(
                  scale: 0.6 + 0.4 * t,
                  child: BadgeLabel(title: badge.name, large: true),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _actions(BuildContext context) {
    final c = context.colors;
    return Column(
      spacing: Spacing.sm,
      children: [
        Pressable(
          onTap: () => SharePlus.instance.share(ShareParams(text: 'I just unlocked the ${widget.badge.name} badge!')),
          child: Container(
            height: 48,
            width: double.infinity,
            decoration: ShapeDecoration(shape: const StadiumBorder(), color: c.primary),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              spacing: Spacing.xs,
              children: [
                KitIcon('lucide-upload', size: 16, color: c.primaryForeground),
                Text('Share', style: AppType.smMedium.copyWith(color: c.primaryForeground)),
              ],
            ),
          ),
        ),
        Pressable(
          onTap: _close,
          child: Container(
            height: 48,
            width: double.infinity,
            alignment: Alignment.center,
            decoration: ShapeDecoration(
              shape: StadiumBorder(side: BorderSide(color: c.border)),
            ),
            child: Text('Continue', style: AppType.smMedium.copyWith(color: c.fg(0.8))),
          ),
        ),
      ],
    );
  }
}

// MARK: - Confetti

class _Piece {
  const _Piece(this.angle, this.speed, this.size, this.spin, this.colorIndex, this.isRound);
  final double angle, speed, size, spin;
  final int colorIndex;
  final bool isRound;
}

/// One-shot confetti burst, fading out after ~3 seconds.
class _ConfettiBurst extends StatefulWidget {
  const _ConfettiBurst();

  @override
  State<_ConfettiBurst> createState() => _ConfettiBurstState();
}

class _ConfettiBurstState extends State<_ConfettiBurst> with SingleTickerProviderStateMixin {
  static final List<_Piece> _pieces = () {
    // Fixed seed: the same burst every time, on every platform (web included).
    final random = math.Random(7);
    double next() => random.nextDouble();

    return [
      for (var i = 0; i < 70; i++)
        _Piece(
          next() * 2 * math.pi,
          140 + next() * 220,
          6 + next() * 7,
          (next() - 0.5) * 14,
          (next() * 5).toInt() % 5,
          next() > 0.7,
        ),
    ];
  }();

  late final Ticker _ticker;
  double _t = 0;

  @override
  void initState() {
    super.initState();
    _ticker = createTicker((elapsed) {
      _t = elapsed.inMicroseconds / 1e6;
      if (_t >= 3.2) _ticker.stop();
      setState(() {});
    })..start();
  }

  @override
  void dispose() {
    _ticker.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return CustomPaint(
      painter: _ConfettiPainter(
        t: _t,
        pieces: _pieces,
        palette: [c.star, c.successBright, c.destructive, c.foreground, c.info],
      ),
    );
  }
}

class _ConfettiPainter extends CustomPainter {
  _ConfettiPainter({required this.t, required this.pieces, required this.palette});
  final double t;
  final List<_Piece> pieces;
  final List<Color> palette;

  @override
  void paint(Canvas canvas, Size size) {
    if (t < 0 || t >= 3.2) return;
    final double fade = (1 - (t - 1.8) / 1.4).clamp(0.0, 1.0);
    final drag = 1 - math.exp(-2.2 * t);
    for (final p in pieces) {
      final x = size.width / 2 + math.cos(p.angle) * p.speed * drag;
      final y = size.height / 2 + math.sin(p.angle) * p.speed * drag + 260 * t * t * 0.5;
      canvas
        ..save()
        ..translate(x, y)
        ..rotate(p.spin * t);
      final rect = Rect.fromLTWH(-p.size / 2, -p.size / 4, p.size, p.size / 2);
      final paint = Paint()..color = palette[p.colorIndex].withValues(alpha: fade);
      p.isRound
          ? canvas.drawOval(rect, paint)
          : canvas.drawRRect(RRect.fromRectAndRadius(rect, const Radius.circular(1.5)), paint);
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(_ConfettiPainter old) => old.t != t;
}
