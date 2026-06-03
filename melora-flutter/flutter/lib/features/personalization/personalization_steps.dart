import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../design/controls.dart';
import '../../design/glass.dart';
import '../../design/kit_icon.dart';
import '../../design/motion.dart';
import '../../design/theme.dart';
import 'personalization_draft.dart';

/// Small section label ("Choose Duration", "Theme"...).
class _SectionLabel extends StatelessWidget {
  const _SectionLabel(this.text);
  final String text;

  @override
  Widget build(BuildContext context) => Text(
    text,
    style: TextStyle(fontSize: 13, fontWeight: FontWeight.w500, height: 17 / 13, color: context.colors.fg(0.7)),
  );
}

class _Divider extends StatelessWidget {
  const _Divider();

  @override
  Widget build(BuildContext context) => Container(height: 0.5, color: context.colors.border);
}

/// Segmented control that plays a selection haptic.
class PersonalizationSegmented<T extends Object> extends StatelessWidget {
  const PersonalizationSegmented({super.key, required this.options, required this.value, required this.onChanged});
  final Map<T, String> options;
  final T value;
  final ValueChanged<T> onChanged;

  @override
  Widget build(BuildContext context) => AppSegmented<T>(
    segments: options,
    value: value,
    onChanged: (v) {
      if (v != value) HapticFeedback.selectionClick();
      onChanged(v);
    },
  );
}

/// Elevated container used by steps two to four.
class PersonalizationCard extends StatelessWidget {
  const PersonalizationCard({super.key, required this.child, this.bottomPadding = Spacing.md});
  final Widget child;
  final double bottomPadding;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final radius = BorderRadius.circular(28);
    return ClipRSuperellipse(
      borderRadius: radius,
      child: Container(
        width: double.infinity,
        padding: EdgeInsets.fromLTRB(Spacing.md, Spacing.md, Spacing.md, bottomPadding),
        decoration: ShapeDecoration(
          color: c.elevated,
          shape: RoundedSuperellipseBorder(
            borderRadius: radius,
            side: BorderSide(color: c.border, width: 0.5),
          ),
        ),
        child: child,
      ),
    );
  }
}

/// Native slider; with [step] it snaps and plays a selection haptic per step.
class PersonalizationSlider extends StatelessWidget {
  const PersonalizationSlider({
    super.key,
    required this.value,
    required this.onChanged,
    this.min = 0,
    this.max = 1,
    this.step,
  });

  final double value;
  final ValueChanged<double> onChanged;
  final double min, max;
  final double? step;

  @override
  Widget build(BuildContext context) => AppSlider(
    value: value,
    min: min,
    max: max,
    divisions: step == null ? null : ((max - min) / step!).round(),
    color: context.colors.fg(0.8),
    onChanged: (v) {
      if (step != null) {
        v = (v / step!).round() * step!;
        if (v != value) HapticFeedback.selectionClick();
      }
      onChanged(v);
    },
  );
}

// MARK: - Step 1: Genres

/// Multi-select genre chips, three per row.
class PersonalizationGenresStep extends StatelessWidget {
  const PersonalizationGenresStep({super.key, required this.draft, required this.onChanged});
  final PersonalizationDraft draft;
  final VoidCallback onChanged;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (var r = 0; r < PersonalizationDraft.genreRows.length; r++) ...[
          if (r > 0) const SizedBox(height: Spacing.sm),
          Appear(
            delay: Duration(milliseconds: r * 40),
            scale: 1,
            offset: 6,
            duration: Motion.smoothDuration,
            curve: Motion.smooth,
            child: FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerLeft,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  for (final (i, g) in PersonalizationDraft.genreRows[r].indexed) ...[
                    if (i > 0) const SizedBox(width: Spacing.sm),
                    _chip(context, g.name, g.emoji),
                  ],
                ],
              ),
            ),
          ),
        ],
      ],
    );
  }

  Widget _chip(BuildContext context, String name, String emoji) {
    final c = context.colors;
    final selected = draft.genres.contains(name);
    return Pressable(
      onTap: () {
        HapticFeedback.selectionClick();
        if (selected) {
          draft.genres.remove(name);
        } else {
          draft.genres.add(name);
        }
        onChanged();
      },
      child: AnimatedContainer(
        duration: Motion.springDuration,
        curve: Curves.easeOut,
        height: 44,
        padding: const EdgeInsets.symmetric(horizontal: Spacing.md),
        alignment: Alignment.center,
        decoration: ShapeDecoration(
          color: c.elevated,
          shape: StadiumBorder(
            side: BorderSide(color: selected ? c.fg(0.6) : c.border, width: selected ? 1 : 0.5),
          ),
        ),
        child: Text(
          '$name $emoji',
          maxLines: 1,
          style: TextStyle(fontSize: 14, color: selected ? c.foreground : c.fg(0.7)),
        ),
      ),
    );
  }
}

// MARK: - Step 2: Habits

/// Format and content-type preferences.
class PersonalizationHabitsStep extends StatelessWidget {
  const PersonalizationHabitsStep({super.key, required this.draft, required this.onChanged});
  final PersonalizationDraft draft;
  final VoidCallback onChanged;

  @override
  Widget build(BuildContext context) {
    return Appear(
      delay: const Duration(milliseconds: 20),
      child: PersonalizationCard(
        child: Column(
          children: [
            PersonalizationSegmented<FormatPreference>(
              options: {for (final f in FormatPreference.values) f: f.label},
              value: draft.format,
              onChanged: (v) {
                draft.format = v;
                onChanged();
              },
            ),
            const SizedBox(height: 36),
            PersonalizationSegmented<KindPreference>(
              options: {for (final k in KindPreference.values) k: k.label},
              value: draft.kind,
              onChanged: (v) {
                draft.kind = v;
                onChanged();
              },
            ),
          ],
        ),
      ),
    );
  }
}

// MARK: - Step 3: Goal

/// Reading goal: period or daily target with a slider.
class PersonalizationGoalStep extends StatelessWidget {
  const PersonalizationGoalStep({super.key, required this.draft, required this.onChanged});
  final PersonalizationDraft draft;
  final VoidCallback onChanged;

  static const _periods = [30, 90, 180, 365];
  static const _minutes = [15, 30, 45, 60];

  @override
  Widget build(BuildContext context) {
    final isPeriod = draft.goalMode == GoalMode.period;
    final Widget body = isPeriod
        ? Column(
            key: const ValueKey('period'),
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const _SectionLabel('Choose Duration'),
              const SizedBox(height: 10),
              PersonalizationSegmented<int>(
                options: {for (final p in _periods) p: '$p Days'},
                value: draft.periodDays,
                onChanged: (v) {
                  draft.periodDays = v;
                  onChanged();
                },
              ),
              const SizedBox(height: Spacing.lg),
              _GoalRange(
                title: 'Number of Books',
                value: draft.booksCount,
                min: 1,
                max: 190,
                onChanged: (v) {
                  draft.booksCount = v;
                  onChanged();
                },
              ),
            ],
          )
        : Column(
            key: const ValueKey('daily'),
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const _SectionLabel('Minutes per Day'),
              const SizedBox(height: 10),
              PersonalizationSegmented<int>(
                options: {for (final m in _minutes) m: '$m min'},
                value: draft.dailyMinutes,
                onChanged: (v) {
                  draft.dailyMinutes = v;
                  onChanged();
                },
              ),
              const SizedBox(height: Spacing.lg),
              _GoalRange(
                title: 'Chapters per Day',
                value: draft.chaptersPerDay,
                min: 1,
                max: 10,
                onChanged: (v) {
                  draft.chaptersPerDay = v;
                  onChanged();
                },
              ),
            ],
          );

    return Appear(
      delay: const Duration(milliseconds: 20),
      child: PersonalizationCard(
        bottomPadding: Spacing.lg,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            PersonalizationSegmented<GoalMode>(
              options: {for (final m in GoalMode.values) m: m.label},
              value: draft.goalMode,
              onChanged: (v) {
                draft.goalMode = v;
                onChanged();
              },
            ),
            const SizedBox(height: Spacing.lg),
            AnimatedSize(
              duration: Motion.springDuration,
              curve: Motion.spring,
              alignment: Alignment.topCenter,
              child: AnimatedSwitcher(
                duration: Motion.springDuration,
                switchInCurve: Curves.linear,
                switchOutCurve: Curves.linear,
                layoutBuilder: (current, previous) =>
                    Stack(alignment: Alignment.topLeft, children: [...previous, ?current]),
                transitionBuilder: (child, a) {
                  // Period content moves in from (and out to) the leading edge,
                  // daily content from the trailing edge.
                  final edge = child.key == const ValueKey('period') ? -1.0 : 1.0;
                  return FadeTransition(
                    opacity: CurvedAnimation(parent: a, curve: Curves.easeOut),
                    child: SlideTransition(
                      position: Tween(
                        begin: Offset(edge, 0),
                        end: Offset.zero,
                      ).animate(CurvedAnimation(parent: a, curve: Motion.spring)),
                      child: child,
                    ),
                  );
                },
                child: body,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Labelled native slider with a glass value bubble centered over the thumb
/// and 🐌 / 🧠 end markers.
class _GoalRange extends StatelessWidget {
  const _GoalRange({
    required this.title,
    required this.value,
    required this.min,
    required this.max,
    required this.onChanged,
  });

  final String title;
  final double value;
  final double min, max;
  final ValueChanged<double> onChanged;

  /// Horizontal center of the slider thumb for [fraction] in a slider of
  /// [width]. Mirrors the native slider geometry: the Cupertino thumb travels
  /// between 8 pt padding plus its 14 pt radius on each side; the Material
  /// thumb travels inside the 24 pt overlay inset, plus half the rounded
  /// track height for discrete sliders.
  static double thumbCenter(BuildContext context, double width, double fraction) {
    if (context.isCupertino) return 22 + (width - 44) * fraction;
    final trackHeight = SliderTheme.of(context).trackHeight ?? 4;
    return 24 + trackHeight / 2 + (width - 48 - trackHeight) * fraction;
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final fraction = ((value - min) / (max - min)).clamp(0.0, 1.0);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _SectionLabel(title),
        const SizedBox(height: Spacing.sm),
        LayoutBuilder(
          builder: (context, constraints) {
            final center = thumbCenter(context, constraints.maxWidth, fraction);
            return Stack(
              clipBehavior: Clip.none,
              children: [
                Padding(
                  padding: const EdgeInsets.only(top: 36),
                  child: PersonalizationSlider(value: value, min: min, max: max, step: 1, onChanged: onChanged),
                ),
                Positioned(
                  left: center,
                  top: 0,
                  child: IgnorePointer(
                    child: FractionalTranslation(
                      translation: const Offset(-0.5, 0),
                      child: Glass(
                        child: Container(
                          height: 32,
                          padding: const EdgeInsets.symmetric(horizontal: 14),
                          alignment: Alignment.center,
                          child: Text(
                            '${value.round()}',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                              fontFeatures: const [FontFeature.tabularFigures()],
                              color: c.foreground,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            );
          },
        ),
        const SizedBox(height: Spacing.sm),
        const SizedBox(
          height: 32,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('🐌', style: TextStyle(fontSize: 24)),
              Text('🧠', style: TextStyle(fontSize: 24)),
            ],
          ),
        ),
      ],
    );
  }
}

// MARK: - Step 4: Appearance

/// Theme, accent color, brightness and text size.
class PersonalizationAppearanceStep extends StatelessWidget {
  const PersonalizationAppearanceStep({super.key, required this.draft, required this.onChanged, required this.onTheme});
  final PersonalizationDraft draft;
  final VoidCallback onChanged;

  /// Called when the user picks a theme.
  final ValueChanged<ThemePreference> onTheme;

  /// Tailwind 500 accents in the order the design lays them out (two rows of eight).
  static const accents = <Color>[
    Color(0xFFEF4444),
    Color(0xFFF97316),
    Color(0xFFF59E0B),
    Color(0xFFEAB308),
    Color(0xFF84CC16),
    Color(0xFF22C55E),
    Color(0xFF10B981),
    Color(0xFF14B8A6),
    Color(0xFF06B6D4),
    Color(0xFF0EA5E9),
    Color(0xFF3B82F6),
    Color(0xFF8B5CF6),
    Color(0xFFA855F7),
    Color(0xFFD946EF),
    Color(0xFFEC4899),
    Color(0xFFF43F5E),
  ];

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return PersonalizationCard(
      bottomPadding: Spacing.lg,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Appear(
            delay: const Duration(milliseconds: 40),
            child: Row(
              children: [
                const Expanded(child: _SectionLabel('Theme')),
                const SizedBox(width: Spacing.sm),
                SizedBox(
                  width: 210,
                  child: PersonalizationSegmented<ThemePreference>(
                    options: {for (final t in ThemePreference.values) t: t.label},
                    value: draft.theme,
                    onChanged: onTheme,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: Spacing.md),
          const _Divider(),
          const SizedBox(height: Spacing.md),
          Appear(
            delay: const Duration(milliseconds: 80),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: Spacing.xs),
                  child: Row(
                    children: [
                      const Expanded(child: _SectionLabel('Accent')),
                      _switch(draft.accentEnabled, (v) => draft.accentEnabled = v),
                    ],
                  ),
                ),
                const SizedBox(height: Spacing.sm),
                AnimatedOpacity(
                  opacity: draft.accentEnabled ? 1 : 0.35,
                  duration: const Duration(milliseconds: 200),
                  child: IgnorePointer(ignoring: !draft.accentEnabled, child: _swatches(c)),
                ),
              ],
            ),
          ),
          const SizedBox(height: Spacing.md),
          const _Divider(),
          const SizedBox(height: Spacing.md),
          Appear(
            delay: const Duration(milliseconds: 120),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Expanded(child: _SectionLabel('Brightness')),
                    const SizedBox(width: Spacing.sm),
                    Text('Auto', style: TextStyle(fontSize: 12, color: c.fg(0.6))),
                    const SizedBox(width: Spacing.sm),
                    _switch(draft.autoBrightness, (v) => draft.autoBrightness = v),
                  ],
                ),
                const SizedBox(height: Spacing.xs + Spacing.sm),
                _adjust(c, draft.brightness, (v) => draft.brightness = v, ('onb-sun-dim', 20), ('onb-sun', 20)),
              ],
            ),
          ),
          const SizedBox(height: Spacing.md),
          const _Divider(),
          const SizedBox(height: Spacing.md),
          Appear(
            delay: const Duration(milliseconds: 160),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const _SectionLabel('Text Size'),
                const SizedBox(height: Spacing.xs + Spacing.sm),
                _adjust(
                  c,
                  draft.textSize,
                  (v) => draft.textSize = v,
                  ('onb-text-smaller', 18),
                  ('onb-text-larger', 24),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _switch(bool value, ValueChanged<bool> set) => AppSwitch(
    value: value,
    onChanged: (v) {
      HapticFeedback.selectionClick();
      set(v);
      onChanged();
    },
  );

  Widget _swatches(AppColors c) {
    return SizedBox(
      height: 73,
      width: double.infinity,
      child: Align(
        alignment: Alignment.topCenter,
        child: FittedBox(
          fit: BoxFit.scaleDown,
          alignment: Alignment.topCenter,
          child: SizedBox(
            width: 8 * 28 + 7 * Spacing.md,
            child: Wrap(
              spacing: Spacing.md,
              runSpacing: Spacing.md,
              children: [for (final (i, color) in accents.indexed) _swatch(c, i, color)],
            ),
          ),
        ),
      ),
    );
  }

  Widget _swatch(AppColors c, int index, Color color) {
    final selected = draft.accentIndex == index;
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () {
        if (!selected) HapticFeedback.selectionClick();
        draft.accentIndex = index;
        onChanged();
      },
      child: SizedBox(
        width: 28,
        height: 28,
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            Positioned.fill(
              child: DecoratedBox(
                decoration: BoxDecoration(shape: BoxShape.circle, color: color),
              ),
            ),
            Positioned.fill(
              child: AnimatedOpacity(
                opacity: selected ? 1 : 0,
                duration: const Duration(milliseconds: 200),
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(color: c.elevated, width: 2),
                  ),
                ),
              ),
            ),
            Positioned(
              left: -2.25,
              top: -2.25,
              right: -2.25,
              bottom: -2.25,
              child: AnimatedOpacity(
                opacity: selected ? 1 : 0,
                duration: const Duration(milliseconds: 200),
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(color: color, width: 1.5),
                  ),
                ),
              ),
            ),
            Center(
              child: AnimatedOpacity(
                opacity: selected ? 1 : 0,
                duration: const Duration(milliseconds: 200),
                child: const KitIcon('icon-check', size: 16, color: Color(0xFFFAFAFA)),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _adjust(
    AppColors c,
    double value,
    ValueChanged<double> set,
    (String, double) leading,
    (String, double) trailing,
  ) {
    return Row(
      children: [
        KitIcon(leading.$1, size: leading.$2, color: c.foregroundMuted),
        const SizedBox(width: 20),
        Expanded(
          child: PersonalizationSlider(
            value: value,
            onChanged: (v) {
              set(v);
              onChanged();
            },
          ),
        ),
        const SizedBox(width: 20),
        KitIcon(trailing.$1, size: trailing.$2, color: c.foregroundMuted),
      ],
    );
  }
}
