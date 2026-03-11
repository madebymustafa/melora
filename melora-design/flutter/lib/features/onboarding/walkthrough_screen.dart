import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../design/components.dart';
import '../../design/motion.dart';
import '../../design/theme.dart';

/// Three-page introduction shown on first launch.
///
/// The illustration cross-fades and scales between pages, the text slides in
/// the swipe direction and the page indicator stretches to the active page.
/// Swipe left/right or use the buttons.
class WalkthroughScreen extends StatefulWidget {
  const WalkthroughScreen({super.key, this.onFinish});
  final VoidCallback? onFinish;

  @override
  State<WalkthroughScreen> createState() => _WalkthroughScreenState();
}

class _Page {
  const _Page(this.image, this.title, this.message);
  final String image, title, message;
}

const _pages = [
  _Page(
    'walkthrough-1',
    "Discover stories you'll love",
    'Explore books, audiobooks, and genres tailored to your taste, from timeless classics to hidden gems.',
  ),
  _Page(
    'walkthrough-2',
    'Read or listen, anytime',
    'Your stories, always with you, wherever life takes you, in every moment.',
  ),
  _Page(
    'walkthrough-3',
    'Share your journey',
    'Earn badges, post reviews, and see what friends are reading, build your own reading story.',
  ),
];

class _WalkthroughScreenState extends State<WalkthroughScreen> {
  int _index = 0;
  bool _forward = true;
  double _drag = 0;
  bool _dragging = false;

  bool get _isLast => _index == _pages.length - 1;

  void _finish() {
    final f = widget.onFinish;
    if (f != null) {
      f();
    } else {
      Navigator.of(context).maybePop();
    }
  }

  void _advance(int step, {bool finishAtEnd = true}) {
    final next = _index + step;
    if (next < 0 || next >= _pages.length) {
      if (next >= _pages.length && finishAtEnd) _finish();
      return;
    }
    HapticFeedback.selectionClick();
    setState(() {
      _forward = step > 0;
      _index = next;
    });
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Scaffold(
      backgroundColor: c.background,
      body: GestureDetector(
        behavior: HitTestBehavior.translucent,
        onHorizontalDragStart: (_) => setState(() => _dragging = true),
        onHorizontalDragUpdate: (d) => setState(() => _drag += d.delta.dx),
        onHorizontalDragEnd: (_) {
          final dx = _drag;
          setState(() {
            _drag = 0;
            _dragging = false;
          });
          final step = dx < -60 ? 1 : (dx > 60 ? -1 : 0);
          if (step != 0) _advance(step, finishAtEnd: false);
        },
        child: Stack(
          children: [
            _illustration(),
            Positioned(
              left: Spacing.md,
              right: Spacing.md,
              bottom: Spacing.md,
              height: 458,
              child: Appear(delay: const Duration(milliseconds: 100), scale: 0.96, offset: 40, child: _card(c)),
            ),
          ],
        ),
      ),
    );
  }

  /// 603 pt tall picture; the second page sits higher.
  Widget _illustration() {
    return Positioned(
      left: 0,
      right: 0,
      top: 0,
      height: 603,
      child: AnimatedSwitcher(
        duration: Motion.springDuration,
        switchInCurve: Curves.linear,
        switchOutCurve: Curves.linear,
        layoutBuilder: (current, previous) => Stack(children: [...previous, ?current]),
        transitionBuilder: (child, a) {
          final incoming = child.key == ValueKey(_index);
          final scale = incoming
              ? Tween(begin: 1.08, end: 1.0).animate(CurvedAnimation(parent: a, curve: Motion.spring))
              : Tween(begin: 0.94, end: 1.0).animate(a);
          return FadeTransition(
            opacity: CurvedAnimation(parent: a, curve: Curves.easeOut),
            child: ScaleTransition(scale: scale, child: child),
          );
        },
        child: KeyedSubtree(
          key: ValueKey(_index),
          child: TweenAnimationBuilder<double>(
            tween: Tween(end: _drag * 0.4),
            duration: _dragging ? Duration.zero : Motion.springDuration,
            curve: Motion.spring,
            builder: (context, dx, child) =>
                Transform.translate(offset: Offset(dx, _index == 1 ? -35 : 16), child: child),
            child: SizedBox(
              width: double.infinity,
              height: 603,
              child: KitImage(_pages[_index].image, fit: BoxFit.cover),
            ),
          ),
        ),
      ),
    );
  }

  Widget _card(AppColors c) {
    final shape = RoundedSuperellipseBorder(
      borderRadius: BorderRadius.circular(28),
      side: BorderSide(color: c.border, width: 0.5),
    );
    return Container(
      decoration: ShapeDecoration(shape: shape, color: c.elevated),
      child: Stack(
        children: [
          Padding(
            padding: const EdgeInsets.all(Spacing.md),
            child: Column(
              children: [
                Expanded(
                  child: ClipRect(
                    child: Padding(
                      padding: const EdgeInsets.only(top: 96),
                      child: AnimatedSwitcher(
                        duration: Motion.springDuration,
                        switchInCurve: Curves.linear,
                        switchOutCurve: Curves.linear,
                        layoutBuilder: (current, previous) =>
                            Stack(alignment: Alignment.topCenter, children: [...previous, ?current]),
                        transitionBuilder: (child, a) {
                          final incoming = child.key == ValueKey(_index);
                          final dir = _forward ? 1.0 : -1.0;
                          final slide = incoming
                              ? Tween(
                                  begin: Offset(dir, 0),
                                  end: Offset.zero,
                                ).animate(CurvedAnimation(parent: a, curve: Motion.spring))
                              : Tween(begin: Offset(-dir, 0), end: Offset.zero).animate(a);
                          return FadeTransition(
                            opacity: CurvedAnimation(parent: a, curve: Curves.easeOut),
                            child: SlideTransition(position: slide, child: child),
                          );
                        },
                        child: _PageText(key: ValueKey(_index), page: _pages[_index]),
                      ),
                    ),
                  ),
                ),
                _PageIndicator(count: _pages.length, index: _index),
                const SizedBox(height: 28),
                Pressable(
                  onTap: () => _advance(1),
                  child: Container(
                    height: 48,
                    width: double.infinity,
                    alignment: Alignment.center,
                    decoration: ShapeDecoration(shape: const StadiumBorder(), color: c.primary),
                    child: Text(
                      _isLast ? 'Get started' : 'Next',
                      style: TextStyle(fontSize: 14, fontWeight: FontWeight.w500, color: c.primaryForeground),
                    ),
                  ),
                ),
              ],
            ),
          ),
          Positioned(
            top: 8,
            right: 7,
            child: AnimatedOpacity(
              opacity: _isLast ? 0 : 1,
              duration: const Duration(milliseconds: 250),
              child: IgnorePointer(
                ignoring: _isLast,
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: _finish,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
                    child: Text(
                      'Skip',
                      style: TextStyle(fontSize: 11, fontWeight: FontWeight.w500, color: c.fg(0.4)),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _PageText extends StatelessWidget {
  const _PageText({super.key, required this.page});
  final _Page page;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return SizedBox(
      width: double.infinity,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            page.title,
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 24, fontWeight: FontWeight.w500, height: 32 / 24, color: c.foreground),
          ),
          const SizedBox(height: Spacing.sm),
          Text(
            page.message,
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 13, height: 19 / 13, color: c.fg(0.7)),
          ),
        ],
      ),
    );
  }
}

/// Capsule dots; the active one stretches.
class _PageIndicator extends StatelessWidget {
  const _PageIndicator({required this.count, required this.index});
  final int count;
  final int index;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        for (var i = 0; i < count; i++) ...[
          if (i > 0) const SizedBox(width: 8),
          AnimatedContainer(
            duration: Motion.springDuration,
            curve: Motion.spring,
            width: i == index ? 36 : 12,
            height: 4,
            decoration: ShapeDecoration(shape: const StadiumBorder(), color: c.fg(i == index ? 0.8 : 0.3)),
          ),
        ],
      ],
    );
  }
}
