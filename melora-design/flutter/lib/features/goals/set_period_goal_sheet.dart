import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../design/components.dart';
import '../../design/controls.dart';
import '../../design/kit_icon.dart';
import '../../design/kit_widgets.dart';
import '../../design/motion.dart';
import '../../design/theme.dart';

/// Result of [SetPeriodGoalSheet].
typedef GoalSettings = ({int books, int days, int minutes});

/// Sheet to set a goal: a Period / Daily switch, then either a duration with
/// a number of books or a number of listening minutes per day.
///
/// Present with `showAppSheet`; it pops with the confirmed [GoalSettings].
class SetPeriodGoalSheet extends StatefulWidget {
  const SetPeriodGoalSheet({super.key, required this.initial, this.initialTab = 0});
  final GoalSettings initial;
  final int initialTab;

  @override
  State<SetPeriodGoalSheet> createState() => _SetPeriodGoalSheetState();
}

class _SetPeriodGoalSheetState extends State<SetPeriodGoalSheet> {
  static const _durations = [30, 90, 180, 365];

  late int _tab = widget.initialTab;
  late double _books = widget.initial.books.toDouble();
  late int _days = widget.initial.days;
  late double _minutes = widget.initial.minutes.toDouble();

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Material(
      color: c.elevated,
      child: SafeArea(
        top: false,
        child: SizedBox(
          height: 500,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(Spacing.md, 0, Spacing.md, Spacing.md),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                GoalSheetHeader(title: 'Set Your Goal', onClose: () => Navigator.of(context).maybePop()),
                const SizedBox(height: Spacing.lg),
                SizedBox(
                  width: 160,
                  child: AppSegmented<int>(
                    segments: const {0: 'Period', 1: 'Daily'},
                    value: _tab,
                    onChanged: (v) {
                      HapticFeedback.selectionClick();
                      setState(() => _tab = v);
                    },
                  ),
                ),
                const SizedBox(height: Spacing.lg),
                AnimatedSwitcher(
                  duration: Motion.smoothDuration,
                  child: _tab == 0 ? _periodForm(context) : _dailyForm(context),
                ),
                const Spacer(),
                Pressable(
                  onTap: () =>
                      Navigator.of(context)
                          .pop<GoalSettings>((books: _books.round(), days: _days, minutes: _minutes.round())),
                  child: Container(
                    height: 48,
                    width: double.infinity,
                    alignment: Alignment.center,
                    decoration: ShapeDecoration(shape: const StadiumBorder(), color: c.primary),
                    child: Text('Confirm Goal', style: AppType.smMedium.copyWith(color: c.primaryForeground)),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _periodForm(BuildContext context) {
    final c = context.colors;
    return Column(
      key: const ValueKey('period'),
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Choose Duration', style: AppType.sm.copyWith(color: c.fg(0.7))),
        const SizedBox(height: Spacing.sm),
        AppSegmented<int>(
          segments: {for (final d in _durations) d: '$d Days'},
          value: _days,
          onChanged: (v) {
            HapticFeedback.selectionClick();
            setState(() => _days = v);
          },
        ),
        const SizedBox(height: Spacing.lg),
        _sliderBlock(
          context,
          title: 'Number of Books',
          value: _books,
          min: 1,
          max: 100,
          step: 1,
          onChanged: (v) => setState(() => _books = v),
          icon: 'lucide-book-open',
          bubble: '${_books.round()} Books',
        ),
      ],
    );
  }

  Widget _dailyForm(BuildContext context) => KeyedSubtree(
    key: const ValueKey('daily'),
    child: _sliderBlock(
      context,
      title: 'Minutes per Day',
      value: _minutes,
      min: 5,
      max: 240,
      step: 5,
      onChanged: (v) => setState(() => _minutes = v),
      icon: 'lucide-clock',
      bubble: Format.short(_minutes.round() * 60),
    ),
  );

  Widget _sliderBlock(
    BuildContext context, {
    required String title,
    required double value,
    required double min,
    required double max,
    required double step,
    required ValueChanged<double> onChanged,
    required String icon,
    required String bubble,
  }) {
    final c = context.colors;
    final fraction = (value - min) / (max - min);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: Spacing.sm,
      children: [
        Text(title, style: AppType.sm.copyWith(color: c.fg(0.7))),
        LayoutBuilder(
          builder: (context, box) => SizedBox(
            height: 40,
            width: box.maxWidth,
            child: Stack(
              clipBehavior: Clip.none,
              children: [
                Positioned(
                  left: 16 + (box.maxWidth - 32) * fraction,
                  top: 0,
                  child: FractionalTranslation(
                    translation: const Offset(-0.5, 0),
                    child: Container(
                      height: 40,
                      padding: const EdgeInsets.symmetric(horizontal: Spacing.md),
                      decoration: ShapeDecoration(
                        color: const Color(0xFF3B2A7A),
                        shape: StadiumBorder(side: BorderSide(color: Colors.white.withValues(alpha: 0.25), width: 0.5)),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        spacing: Spacing.xs,
                        children: [
                          KitIcon(icon, size: 16, color: Colors.white),
                          Text(bubble, style: AppType.smMedium.copyWith(color: Colors.white)),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        AppSlider(
          value: value,
          min: min,
          max: max,
          divisions: ((max - min) / step).round(),
          onChanged: (v) {
            if (v.round() != value.round()) HapticFeedback.selectionClick();
            onChanged(v);
          },
        ),
        const Row(
          children: [
            Text('\u{1F40C}', style: TextStyle(fontSize: 16)),
            Spacer(),
            Text('\u{1F9E0}', style: TextStyle(fontSize: 16)),
          ],
        ),
      ],
    );
  }
}
