import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../core/services.dart';
import '../../design/components.dart';
import '../../design/controls.dart';
import '../../design/glass.dart';
import '../../design/kit_icon.dart';
import '../../design/motion.dart';
import '../../design/theme.dart';
import 'wrapped_components.dart';
import 'wrapped_music.dart';
import 'wrapped_share_sheet.dart';
import 'wrapped_slides.dart';
import 'wrapped_stats.dart';

/// Instagram-style "year in listening" story.
///
/// Tap the right or left side to move between slides, press and hold to pause,
/// swipe sideways to turn the cube, and swipe down (or tap the close button) to dismiss.
class WrappedScreen extends StatelessWidget {
  const WrappedScreen({super.key, this.onClose, this.startAt = 0});

  /// Called to dismiss the story; pops the route when null.
  final VoidCallback? onClose;

  /// Slide to start on.
  final int startAt;

  @override
  Widget build(BuildContext context) {
    // The story palettes are always dark, so keep the status bar and glass in dark style.
    return Theme(
      data: buildTheme(Brightness.dark),
      child: AnnotatedRegion<SystemUiOverlayStyle>(
        value: SystemUiOverlayStyle.light.copyWith(
          statusBarColor: Colors.transparent,
          systemNavigationBarColor: const Color(0xFF0A0A0A),
        ),
        child: _WrappedStory(onClose: onClose, startAt: startAt),
      ),
    );
  }
}

class _WrappedStory extends StatefulWidget {
  const _WrappedStory({required this.onClose, required this.startAt});
  final VoidCallback? onClose;
  final int startAt;

  @override
  State<_WrappedStory> createState() => _WrappedStoryState();
}

class _WrappedStoryState extends State<_WrappedStory> with TickerProviderStateMixin, WidgetsBindingObserver {
  static const _slides = WrappedSlide.values;
  static const _slideDuration = Duration(seconds: 6);
  static const _holdDelay = Duration(milliseconds: 220);

  final _stats = WrappedStats.from(AppServices.repo);
  final _music = WrappedMusic();
  late final PageController _pages = PageController(initialPage: _index);
  late final AnimationController _clock = AnimationController(vsync: this, duration: _slideDuration)
    ..addStatusListener((status) {
      if (status == AnimationStatus.completed) _go(_index + 1);
    });
  late final AnimationController _dragBack = AnimationController(vsync: this, duration: Motion.springDuration)
    ..addListener(() => setState(() => _dragY = _dragFrom * (1 - Motion.spring.transform(_dragBack.value))));

  late int _index = widget.startAt.clamp(0, _slides.length - 1);
  bool _holding = false;
  bool _showShare = false;
  bool _closing = false;
  double _dragY = 0;
  double _dragFrom = 0;
  Timer? _holdTimer;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    if (AppServices.player.isPlaying) AppServices.player.pause();
    _music.addListener(_rebuild);
    _music.start();
    _clock.forward();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _holdTimer?.cancel();
    _music.removeListener(_rebuild);
    _music.dispose();
    _clock.dispose();
    _dragBack.dispose();
    _pages.dispose();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    switch (state) {
      case AppLifecycleState.resumed:
        _music.setPaused(_holding);
      case AppLifecycleState.paused:
      case AppLifecycleState.hidden:
        _music.setPaused(true);
      default:
        break;
    }
  }

  void _rebuild() => setState(() {});

  void _close() {
    if (_closing) return;
    _closing = true;
    _clock.stop();
    _music.stop();
    final onClose = widget.onClose;
    if (onClose != null) {
      onClose();
    } else {
      Navigator.of(context).maybePop();
    }
  }

  // MARK: Timing

  void _restartClock() {
    _clock.value = 0;
    if (!_holding && !_showShare) _clock.forward();
  }

  void _go(int target) {
    if (!mounted || _closing) return;
    // Past the last slide: the story is over, offer to share it.
    if (target >= _slides.length) {
      _presentShare();
      return;
    }
    final clamped = target.clamp(0, _slides.length - 1);
    if (clamped == _index) {
      _restartClock();
      return;
    }
    if ((clamped - _index).abs() > 1) {
      _pages.jumpToPage(clamped);
    } else {
      _pages.animateToPage(
        clamped,
        duration: Duration(milliseconds: Motion.reduced(context) ? 250 : 500),
        curve: Curves.easeInOutCubic,
      );
    }
  }

  void _onPageChanged(int page) {
    setState(() => _index = page);
    HapticFeedback.lightImpact();
    _restartClock();
  }

  void _setHolding(bool holding) {
    if (holding == _holding) return;
    setState(() => _holding = holding);
    if (holding) {
      _clock.stop();
    } else if (!_showShare) {
      _clock.forward();
    }
    _music.setPaused(holding);
  }

  Future<void> _presentShare() async {
    if (_showShare) return;
    _showShare = true;
    _clock.stop();
    var replay = false;
    await showAppSheet<void>(
      context,
      builder: (sheet) => Theme(
        data: buildTheme(Brightness.dark),
        child: WrappedShareSheet(
          stats: _stats,
          onReplay: () {
            replay = true;
            Navigator.of(sheet).pop();
          },
          onClose: () {
            Navigator.of(sheet).pop();
            _close();
          },
        ),
      ),
    );
    if (!mounted || _closing) return;
    _showShare = false;
    if (replay) {
      if (_index == 0) {
        _restartClock();
      } else {
        _pages.jumpToPage(0);
      }
    }
  }

  // MARK: Gestures

  void _onTapDown(TapDownDetails details) {
    _holdTimer?.cancel();
    _holdTimer = Timer(_holdDelay, () => _setHolding(true));
  }

  void _onTapUp(TapUpDetails details, double width) {
    _holdTimer?.cancel();
    final wasHolding = _holding;
    _setHolding(false);
    if (!wasHolding) _go(details.localPosition.dx < width * 0.33 ? _index - 1 : _index + 1);
  }

  void _onTapCancel() {
    _holdTimer?.cancel();
    _setHolding(false);
  }

  void _onDragUpdate(DragUpdateDetails details) {
    _dragBack.stop();
    setState(() => _dragY = math.max(0, _dragY + details.delta.dy));
  }

  void _onDragEnd(DragEndDetails details) {
    if (_dragY > 120) {
      _close();
      return;
    }
    _dragFrom = _dragY;
    _dragBack.forward(from: 0);
  }

  bool _onScroll(ScrollNotification n) {
    if (n is ScrollStartNotification && n.dragDetails != null) {
      _clock.stop();
    } else if (n is ScrollEndNotification && !_holding && !_showShare && !_clock.isAnimating) {
      _clock.forward();
    }
    return false;
  }

  // MARK: Build

  @override
  Widget build(BuildContext context) {
    final reduce = Motion.reduced(context);
    return Material(
      color: const Color(0xFF0A0A0A),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final width = constraints.maxWidth;
          return GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTapDown: _onTapDown,
            onTapUp: (d) => _onTapUp(d, width),
            onTapCancel: _onTapCancel,
            onVerticalDragUpdate: _onDragUpdate,
            onVerticalDragEnd: _onDragEnd,
            child: Transform.translate(
              offset: Offset(0, _dragY),
              child: Transform.scale(
                scale: 1 - math.min(_dragY, 300) / 300 * 0.12,
                child: Stack(
                  children: [
                    NotificationListener<ScrollNotification>(
                      onNotification: _onScroll,
                      child: PageView.builder(
                        controller: _pages,
                        itemCount: _slides.length,
                        onPageChanged: _onPageChanged,
                        itemBuilder: (context, i) => _CubeFace(
                          controller: _pages,
                          index: i,
                          rotate: !reduce,
                          child: WrappedSlideView(slide: _slides[i], stats: _stats),
                        ),
                      ),
                    ),
                    _chrome(context),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _chrome(BuildContext context) {
    final user = AppServices.repo.user;
    final ink = _slides[_index].palette.ink;
    return Positioned(
      left: Spacing.md,
      right: Spacing.md,
      top: MediaQuery.paddingOf(context).top + Spacing.lg + Spacing.xs,
      child: AnimatedOpacity(
        opacity: _holding ? 0.3 : 1,
        duration: const Duration(milliseconds: 200),
        curve: Curves.easeOut,
        child: TweenAnimationBuilder<Color?>(
          tween: ColorTween(end: ink),
          duration: const Duration(milliseconds: 300),
          builder: (context, color, _) {
            final tint = color ?? ink;
            return Column(
              children: [
                // One story segment per slide, so the bars always match the slide on screen.
                ExcludeSemantics(
                  child: AnimatedBuilder(
                    animation: _clock,
                    builder: (context, _) => Row(
                      children: [
                        for (var s = 0; s < _slides.length; s++) ...[
                          if (s > 0) const SizedBox(width: Spacing.xs),
                          Expanded(
                            child: AppProgressBar(
                              value: s < _index ? 1 : (s > _index ? 0 : _clock.value),
                              color: tint,
                              trackColor: tint.withValues(alpha: 0.3),
                              height: 2,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: Spacing.xs),
                Row(
                  children: [
                    Glass.circle(
                      padding: const EdgeInsets.all(2),
                      child: Avatar(
                        image: user?.avatarImage ?? 'avatar-person-06',
                        symbol: _stats.userSymbol,
                        size: 24,
                      ),
                    ),
                    const Spacer(),
                    _ChromeButton(
                      label: _music.isMuted ? 'Unmute music' : 'Mute music',
                      onTap: _music.toggleMute,
                      child: AnimatedSwitcher(
                        duration: const Duration(milliseconds: 200),
                        child: Icon(
                          _muteIcon(context, _music.isMuted),
                          key: ValueKey(_music.isMuted),
                          size: 20,
                          color: tint,
                        ),
                      ),
                    ),
                    const SizedBox(width: Spacing.lg - Spacing.xxs),
                    _ChromeButton(
                      label: 'Close',
                      onTap: _close,
                      child: KitIcon('xmark', size: 20, color: tint),
                    ),
                  ],
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  static IconData _muteIcon(BuildContext context, bool muted) => context.isCupertino
      ? (muted ? CupertinoIcons.speaker_slash : CupertinoIcons.speaker_2)
      : (muted ? Icons.volume_off_outlined : Icons.volume_up_outlined);
}

/// 24pt chrome control with a larger hit area.
class _ChromeButton extends StatelessWidget {
  const _ChromeButton({required this.label, required this.onTap, required this.child});
  final String label;
  final VoidCallback onTap;
  final Widget child;

  @override
  Widget build(BuildContext context) => Pressable(
    onTap: onTap,
    semanticLabel: label,
    child: Padding(
      padding: const EdgeInsets.all(6),
      child: SizedBox(width: 24, height: 24, child: Center(child: child)),
    ),
  );
}

/// One face of a cube turn. Each face hinges on the edge it shares with its
/// neighbor, so going forward turns to the face on the right.
class _CubeFace extends StatelessWidget {
  const _CubeFace({required this.controller, required this.index, required this.rotate, required this.child});
  final PageController controller;
  final int index;
  final bool rotate;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: controller,
      child: child,
      builder: (context, child) {
        final page = controller.hasClients && controller.position.haveDimensions
            ? controller.page ?? index.toDouble()
            : controller.initialPage.toDouble();
        final p = (index - page).clamp(-1.0, 1.0);
        if (!rotate) return Opacity(opacity: 1 - p.abs(), child: child);
        return Transform(
          alignment: p < 0 ? Alignment.centerRight : Alignment.centerLeft,
          transform: Matrix4.identity()
            ..setEntry(3, 2, 0.001)
            ..rotateY(-p * math.pi / 2),
          child: Stack(
            fit: StackFit.expand,
            children: [
              child!,
              // Faces turning away darken slightly.
              if (p != 0)
                IgnorePointer(
                  child: ColoredBox(color: Colors.black.withValues(alpha: 0.3 * p.abs())),
                ),
            ],
          ),
        );
      },
    );
  }
}
