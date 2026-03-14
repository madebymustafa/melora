import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../design/motion.dart';
import '../../design/theme.dart';
import 'genre_bubbles.dart';
import 'personalization_draft.dart';
import 'personalization_steps.dart';

/// Four-step personalization flow (genres, habits, goal, appearance) with a
/// shared title, four-segment stepper and primary button, anchored to the
/// bottom edge.
///
/// Answers live in a local [PersonalizationDraft]; hand them to your own
/// persistence layer inside [onFinish]. Swipe from the left edge (or use the
/// system back gesture) to go back.
class PersonalizationFlowScreen extends StatefulWidget {
  const PersonalizationFlowScreen({super.key, required this.onFinish});
  final VoidCallback onFinish;

  @override
  State<PersonalizationFlowScreen> createState() => _PersonalizationFlowScreenState();
}

class _PersonalizationFlowScreenState extends State<PersonalizationFlowScreen> {
  static const _stepCount = 4;
  static const _titles = [
    'Pick your favorite genres',
    'How do you enjoy your books?',
    'Set Your Goal',
    'Make it yours',
  ];
  static const _subtitles = [
    'Tell us what you like so we can recommend the perfect stories for you.',
    "We'll tailor your experience to match your habits.",
    'Select your theme and reading style.',
    'Select your theme and reading style.',
  ];

  final _draft = PersonalizationDraft();
  int _step = 0;
  bool _forward = true;
  bool _themeChosen = false;
  double? _dragStartX;
  double _dragDx = 0;

  void _next() {
    if (_step >= _stepCount - 1) return widget.onFinish();
    HapticFeedback.selectionClick();
    setState(() {
      _forward = true;
      _step++;
    });
  }

  void _back() {
    if (_step == 0) return;
    HapticFeedback.selectionClick();
    setState(() {
      _forward = false;
      _step--;
    });
  }

  void _changed() => setState(() {});

  @override
  Widget build(BuildContext context) {
    // Mirror the system appearance until the user picks a theme.
    final system = MediaQuery.platformBrightnessOf(context);
    if (!_themeChosen) _draft.theme = system == Brightness.dark ? ThemePreference.dark : ThemePreference.light;
    final brightness = switch (_draft.theme) {
      ThemePreference.dark => Brightness.dark,
      ThemePreference.light => Brightness.light,
      ThemePreference.system => system,
    };
    final theme = _themeChosen ? buildTheme(brightness) : Theme.of(context);

    return AnimatedTheme(
      data: theme,
      duration: Motion.springDuration,
      child: Builder(
        builder: (context) {
          final c = context.colors;
          return AnnotatedRegion<SystemUiOverlayStyle>(
            value: c.isDark ? SystemUiOverlayStyle.light : SystemUiOverlayStyle.dark,
            child: PopScope(
              canPop: _step == 0,
              onPopInvokedWithResult: (didPop, _) {
                if (!didPop) _back();
              },
              child: Scaffold(
                backgroundColor: c.background,
                body: GestureDetector(
                  behavior: HitTestBehavior.translucent,
                  onHorizontalDragStart: (d) {
                    _dragStartX = d.localPosition.dx;
                    _dragDx = 0;
                  },
                  onHorizontalDragUpdate: (d) => _dragDx += d.delta.dx,
                  onHorizontalDragEnd: (_) {
                    if ((_dragStartX ?? 999) < 28 && _dragDx > 80) _back();
                    _dragStartX = null;
                  },
                  child: SafeArea(
                    bottom: false,
                    child: LayoutBuilder(
                      builder: (context, constraints) {
                        return Column(
                          children: [
                            Expanded(child: GenreBubbles(genres: _step == 0 ? _draft.selectedGenres : const [])),
                            ConstrainedBox(
                              constraints: BoxConstraints(maxHeight: constraints.maxHeight),
                              child: SingleChildScrollView(
                                child: Appear(
                                  delay: const Duration(milliseconds: 50),
                                  scale: 1,
                                  offset: 24,
                                  duration: Motion.smoothDuration,
                                  curve: Motion.smooth,
                                  child: _panel(c),
                                ),
                              ),
                            ),
                          ],
                        );
                      },
                    ),
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _panel(AppColors c) {
    final gap = _step == 0 ? 40.0 : 32.0;
    return Padding(
      padding: const EdgeInsets.fromLTRB(Spacing.md, 24, Spacing.md, Spacing.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _header(c),
          SizedBox(height: gap),
          AnimatedSize(
            duration: Motion.smoothDuration,
            curve: Motion.smooth,
            alignment: Alignment.bottomCenter,
            child: AnimatedSwitcher(
              duration: Motion.smoothDuration,
              switchInCurve: Motion.smooth,
              switchOutCurve: Motion.smooth,
              layoutBuilder: (current, previous) =>
                  Stack(alignment: Alignment.topLeft, children: [...previous, ?current]),
              transitionBuilder: (child, a) {
                // A short cross-fade with a small slide in the direction of travel.
                final incoming = child.key == ValueKey(_step);
                final dx = incoming ? (_forward ? 24.0 : -24.0) : 0.0;
                return FadeTransition(
                  opacity: a,
                  child: AnimatedBuilder(
                    animation: a,
                    child: child,
                    builder: (context, child) =>
                        Transform.translate(offset: Offset(dx * (1 - a.value), 0), child: child),
                  ),
                );
              },
              child: KeyedSubtree(key: ValueKey(_step), child: _stepContent()),
            ),
          ),
          SizedBox(height: gap),
          _PrimaryAction(title: _step == 2 ? 'Set Goal' : 'Next', onPressed: _next),
        ],
      ),
    );
  }

  Widget _header(AppColors c) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        AnimatedSwitcher(
          duration: Motion.smoothDuration,
          layoutBuilder: (current, previous) => Stack(alignment: Alignment.topLeft, children: [...previous, ?current]),
          child: SizedBox(
            key: ValueKey(_step),
            width: double.infinity,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  _titles[_step],
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.w500, height: 1.25, color: c.foreground),
                ),
                const SizedBox(height: Spacing.sm),
                Text(
                  _subtitles[_step],
                  style: TextStyle(fontSize: 14, height: 19.5 / 14, color: c.fg(0.7)),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 20),
        Row(
          children: [
            for (var i = 0; i < _stepCount; i++) ...[
              if (i > 0) const SizedBox(width: Spacing.sm),
              Expanded(
                child: AnimatedContainer(
                  duration: Motion.smoothDuration,
                  curve: Motion.smooth,
                  height: 4,
                  decoration: ShapeDecoration(shape: const StadiumBorder(), color: c.fg(i <= _step ? 0.9 : 0.2)),
                ),
              ),
            ],
          ],
        ),
      ],
    );
  }

  Widget _stepContent() => switch (_step) {
    0 => PersonalizationGenresStep(draft: _draft, onChanged: _changed),
    1 => PersonalizationHabitsStep(draft: _draft, onChanged: _changed),
    2 => PersonalizationGoalStep(draft: _draft, onChanged: _changed),
    _ => PersonalizationAppearanceStep(
      draft: _draft,
      onChanged: _changed,
      onTheme: (t) => setState(() {
        _themeChosen = true;
        _draft.theme = t;
      }),
    ),
  };
}

/// 48 pt capsule button used by every step.
class _PrimaryAction extends StatelessWidget {
  const _PrimaryAction({required this.title, required this.onPressed});
  final String title;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Pressable(
      onTap: onPressed,
      child: Container(
        height: 48,
        width: double.infinity,
        alignment: Alignment.center,
        decoration: ShapeDecoration(shape: const StadiumBorder(), color: c.primary),
        child: Text(
          title,
          style: TextStyle(fontSize: 14, fontWeight: FontWeight.w500, color: c.primaryForeground),
        ),
      ),
    );
  }
}
