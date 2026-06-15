import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../design/kit_widgets.dart';
import '../../design/motion.dart';
import '../../design/theme.dart';
import 'review_components.dart';

/// "Enjoying your listening journey?" prompt asking for a store rating,
/// shown as a centered dialog over a dimmed screen.
class AppRatingScreen extends StatefulWidget {
  const AppRatingScreen({super.key, this.onClose});

  /// Dismisses the prompt; defaults to popping the current route.
  final VoidCallback? onClose;

  /// Presents the prompt over the current screen with a transparent backdrop.
  static Future<void> show(BuildContext context) => Navigator.of(context, rootNavigator: true).push(
    PageRouteBuilder<void>(
      opaque: false,
      barrierDismissible: false,
      transitionDuration: Motion.smoothDuration,
      pageBuilder: (ctx, _, _) => AppRatingScreen(onClose: () => Navigator.of(ctx).pop()),
      transitionsBuilder: (_, a, _, child) => FadeTransition(opacity: a, child: child),
    ),
  );

  @override
  State<AppRatingScreen> createState() => _AppRatingScreenState();
}

class _AppRatingScreenState extends State<AppRatingScreen> {
  int _rating = 5;
  bool _thanked = false;
  Timer? _closeTimer;

  @override
  void dispose() {
    _closeTimer?.cancel();
    super.dispose();
  }

  void _close() {
    if (widget.onClose != null) {
      widget.onClose!();
    } else {
      Navigator.of(context).maybePop();
    }
  }

  void _rateNow() {
    HapticFeedback.mediumImpact();
    setState(() => _thanked = true);
    _closeTimer = Timer(const Duration(milliseconds: 1100), () {
      if (mounted) _close();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.black.withValues(alpha: 0.6),
      child: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: Spacing.xl),
            child: _card(context),
          ),
        ),
      ),
    );
  }

  Widget _card(BuildContext context) {
    final c = context.colors;
    Widget fade(Widget child) => AnimatedSwitcher(duration: Motion.smoothDuration, child: child);
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(Spacing.lg),
      decoration: ShapeDecoration(
        color: c.elevated,
        shape: RoundedSuperellipseBorder(
          borderRadius: BorderRadius.circular(Radii.xl),
          side: BorderSide(color: c.border, width: 0.5),
        ),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          fade(
            Text(
              _thanked ? 'Thank you!' : 'Enjoying your\nlistening journey?',
              key: ValueKey(_thanked),
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 28, fontWeight: FontWeight.w500, color: c.foreground),
            ),
          ),
          const SizedBox(height: Spacing.lg),
          StarRatingInput(
            rating: _rating,
            onChanged: (v) => setState(() => _rating = v),
            size: 34,
            spacing: 4,
            filledColor: const Color(0xFFF48B3E),
          ),
          const SizedBox(height: Spacing.lg),
          fade(
            Text(
              _thanked ? 'Your feedback means a lot to us.' : "If you're having a good experience, would you mind rating us in the App Store? It only takes a few seconds and helps us a lot.",
              key: ValueKey(_thanked),
              textAlign: TextAlign.center,
              style: AppType.base.copyWith(color: c.fg(0.8)),
            ),
          ),
          const SizedBox(height: Spacing.lg),
          IgnorePointer(
            ignoring: _thanked,
            child: AnimatedOpacity(
              opacity: _thanked ? 0.4 : 1,
              duration: Motion.smoothDuration,
              child: Column(
                children: [
                  ExplorePillButton('Rate Now', height: 48, fillsWidth: true, onPressed: _rateNow),
                  const SizedBox(height: Spacing.sm),
                  Pressable(
                    onTap: _close,
                    child: Container(
                      height: 48,
                      width: double.infinity,
                      alignment: Alignment.center,
                      decoration: ShapeDecoration(
                        shape: StadiumBorder(side: BorderSide(color: c.border)),
                      ),
                      child: Text('Maybe later', style: AppType.baseMedium.copyWith(color: c.fg(0.7))),
                    ),
                  ),
                  const SizedBox(height: Spacing.sm),
                  Pressable(
                    onTap: _close,
                    child: SizedBox(
                      height: 40,
                      child: Center(
                        child: Text('No, Thanks', style: AppType.baseMedium.copyWith(color: c.foreground)),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
