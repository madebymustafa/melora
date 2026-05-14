import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:share_plus/share_plus.dart';

import '../../app/nav.dart';
import '../../core/models.dart';
import '../../core/services.dart';
import '../../design/components.dart';
import '../../design/controls.dart';
import '../../design/kit_icon.dart';
import '../../design/kit_widgets.dart';
import '../../design/motion.dart';
import '../../design/theme.dart';
import '../profile/badge_unlocked_screen.dart';
import '../profile/profile_shared.dart';
import 'goal_progress_hero.dart';
import 'set_period_goal_sheet.dart';

/// Listening goals with Period and Daily tabs.
///
/// Period shows long-term progress toward a book target, a half-arc hero and
/// the achievement badges. Daily shows a scrolling calendar of listening days.
class ListeningGoalsScreen extends StatefulWidget {
  const ListeningGoalsScreen({super.key});

  @override
  State<ListeningGoalsScreen> createState() => _ListeningGoalsScreenState();
}

class _ListeningGoalsScreenState extends State<ListeningGoalsScreen> {
  static const _booksFinished = 56;
  static const _daysRemaining = 138;

  /// Overall period progress shown in the hero and the progress bar.
  static const _periodProgress = 0.74;

  int _tab = 0; // 0 = Period, 1 = Daily
  int _dailyMinutes = AppServices.repo.user?.dailyGoalMinutes ?? 30;
  int _periodBooks = 90;
  int _periodDays = 365;

  int get _todayMinutes => (AppServices.repo.user?.minutesListenedThisWeek ?? 0) ~/ 5;

  Future<void> _editGoal() async {
    final result = await showAppSheet<GoalSettings>(
      context,
      builder: (_) => SetPeriodGoalSheet(
        initial: (books: _periodBooks, days: _periodDays, minutes: _dailyMinutes),
        initialTab: _tab,
      ),
    );
    if (result == null || !mounted) return;
    setState(() {
      _periodBooks = result.books;
      _periodDays = result.days;
      _dailyMinutes = result.minutes;
    });
  }

  void _showBadge(ProfileBadge badge) => showAppSheet(
    context,
    expand: true,
    builder: (ctx) => BadgeUnlockedScreen(badge: badge, onClose: () => Navigator.of(ctx).pop()),
  );

  void _setTab(int v) {
    HapticFeedback.selectionClick();
    setState(() => _tab = v);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Listening Goals')),
      body: SingleChildScrollView(
        padding: EdgeInsets.fromLTRB(Spacing.md, 0, Spacing.md, Spacing.xl + AppNav.bottomInset(context)),
        child: AnimatedSwitcher(
          duration: Motion.smoothDuration,
          layoutBuilder: (current, previous) =>
              Stack(alignment: Alignment.topCenter, children: [...previous, ?current]),
          child: _tab == 1 ? _dailyContent(context) : _periodContent(context),
        ),
      ),
    );
  }

  Widget _segmented(double width) => SizedBox(
    width: width,
    child: AppSegmented<int>(segments: const {0: 'Period', 1: 'Daily'}, value: _tab, onChanged: _setTab),
  );

  // MARK: Daily

  Widget _dailyContent(BuildContext context) => CardSurface(
    key: const ValueKey('daily'),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: Spacing.lg,
      children: [
        Row(children: [_segmented(150), const Spacer(), _editGoalButton(context, fullWidth: false)]),
        _GoalCalendar(dailyGoal: _dailyMinutes, todayMinutes: _todayMinutes, books: AppServices.repo.books),
      ],
    ),
  );

  // MARK: Period

  Widget _periodContent(BuildContext context) {
    final c = context.colors;
    return Column(
      key: const ValueKey('period'),
      spacing: Spacing.md,
      children: [
        CardSurface(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: Spacing.md,
            children: [
              _segmented(150),
              Column(
                children: [
                  Row(
                    children: [
                      KitIcon('lucide-circle-dashed', size: 16, color: c.fg(0.7)),
                      const SizedBox(width: Spacing.xs),
                      Text('Progress', style: AppType.base.copyWith(color: c.fg(0.7))),
                      const Spacer(),
                      Text(
                        '${(_periodProgress * 100).round()}%',
                        style: AppType.lgMedium.copyWith(color: c.foreground),
                      ),
                    ],
                  ),
                  const SizedBox(height: Spacing.sm),
                  const _AnimatedProgressBar(value: _periodProgress),
                  const SizedBox(height: Spacing.sm + Spacing.xs),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _stat(context, 'Book Finished', 'lucide-book-open', _booksFinished, _periodBooks),
                      _stat(context, 'Days Remaining', 'lucide-calendar', _daysRemaining, _periodDays),
                    ],
                  ),
                ],
              ),
              Row(
                spacing: Spacing.sm,
                children: [
                  Pressable(
                    onTap: () => SharePlus.instance.share(
                      ShareParams(text: "I've finished $_booksFinished of $_periodBooks books this year!"),
                    ),
                    child: Container(
                      height: 34,
                      padding: const EdgeInsets.symmetric(horizontal: Spacing.md),
                      decoration: ShapeDecoration(
                        shape: StadiumBorder(side: BorderSide(color: c.border)),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        spacing: Spacing.xs,
                        children: [
                          KitIcon('lucide-upload', size: 14, color: c.foreground),
                          Text('Share', style: AppType.smMedium.copyWith(color: c.foreground)),
                        ],
                      ),
                    ),
                  ),
                  Expanded(child: _editGoalButton(context, fullWidth: true)),
                ],
              ),
            ],
          ),
        ),
        const GoalProgressHero(progress: _periodProgress),
        _achievements(context),
      ],
    );
  }

  Widget _editGoalButton(BuildContext context, {required bool fullWidth}) {
    final c = context.colors;
    return Pressable(
      onTap: _editGoal,
      child: Container(
        height: 34,
        width: fullWidth ? double.infinity : null,
        padding: const EdgeInsets.symmetric(horizontal: Spacing.md),
        alignment: Alignment.center,
        decoration: ShapeDecoration(shape: const StadiumBorder(), color: c.primary),
        child: Text('Edit Goal', style: AppType.smMedium.copyWith(color: c.primaryForeground)),
      ),
    );
  }

  Widget _stat(BuildContext context, String title, String icon, int value, int total) {
    final c = context.colors;
    return Expanded(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: Spacing.xs,
        children: [
          KitIcon(icon, size: 16, color: c.fg(0.7)),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: Spacing.xxs,
            children: [
              Text(title, style: AppType.xs.copyWith(color: c.fg(0.7))),
              Text.rich(
                TextSpan(
                  style: AppType.baseMedium.copyWith(color: c.foregroundMuted),
                  children: [
                    TextSpan(
                      text: '$value',
                      style: TextStyle(color: c.foreground),
                    ),
                    TextSpan(text: '/$total'),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _achievements(BuildContext context) {
    final c = context.colors;
    const badges = ProfileBadge.samples;
    return CardSurface(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: Spacing.lg,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: Spacing.xxs,
            children: [
              Text('Achievements', style: AppType.xsMedium.copyWith(color: c.foreground)),
              Text('Collect badges as you read and listen.', style: AppType.xs.copyWith(color: c.fg(0.7))),
            ],
          ),
          Column(
            spacing: 28,
            children: [
              for (var row = 0; row < (badges.length / 3).ceil(); row++)
                Row(
                  spacing: Spacing.sm,
                  children: [
                    for (var col = 0; col < 3; col++)
                      Expanded(
                        child: row * 3 + col < badges.length
                            ? Appear(
                                delay: Duration(milliseconds: 30 * (row * 3 + col)),
                                child: Pressable(
                                  onTap: () => _showBadge(badges[row * 3 + col]),
                                  semanticLabel: badges[row * 3 + col].name,
                                  child: Stack(
                                    alignment: Alignment.bottomCenter,
                                    children: [
                                      Center(child: BadgeArt(badge: badges[row * 3 + col], size: 100)),
                                      BadgeLabel(title: badges[row * 3 + col].name),
                                    ],
                                  ),
                                ),
                              )
                            : const SizedBox.shrink(),
                      ),
                  ],
                ),
            ],
          ),
        ],
      ),
    );
  }
}

// MARK: - Pieces

/// Native progress bar that fills with a spring.
class _AnimatedProgressBar extends StatelessWidget {
  const _AnimatedProgressBar({required this.value});
  final double value;

  @override
  Widget build(BuildContext context) => TweenAnimationBuilder<double>(
    tween: Tween(begin: Motion.reduced(context) ? value : 0, end: value),
    duration: const Duration(milliseconds: 1100),
    curve: const Interval(0.18, 1, curve: Motion.spring),
    builder: (_, v, _) => AppProgressBar(value: v, color: context.colors.primary),
  );
}

/// Vertically stacked months, each with a weekday header and a day grid.
class _GoalCalendar extends StatelessWidget {
  const _GoalCalendar({required this.dailyGoal, required this.todayMinutes, required this.books});
  final int dailyGoal;
  final int todayMinutes;
  final List<Book> books;

  static const _monthCount = 4;
  static const _weekdays = ['S', 'M', 'T', 'W', 'T', 'F', 'S'];

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    spacing: Spacing.lg,
    children: [for (var i = 0; i < _monthCount; i++) _month(context, i)],
  );

  Widget _month(BuildContext context, int offset) {
    final c = context.colors;
    final today = DateTime.now();
    final first = DateTime(today.year, today.month + offset);
    final days = DateTime(first.year, first.month + 1, 0).day;
    final lead = first.weekday % 7; // Sunday-first grid
    final todayNumber = offset == 0 ? today.day : null;

    final cells = <Widget>[
      for (final s in _weekdays)
        Center(
          child: Text(s, style: AppType.xs.copyWith(color: c.foregroundMuted)),
        ),
      for (var i = 0; i < lead; i++) const SizedBox(height: 40),
      for (var d = 1; d <= days; d++)
        _DayCell(day: d, progress: _progress(d, todayNumber), cover: _cover(d, offset), isToday: d == todayNumber),
    ];
    final rows = <Widget>[];
    for (var i = 0; i < cells.length; i += 7) {
      final slice = cells.sublist(i, (i + 7).clamp(0, cells.length));
      rows.add(
        Row(
          children: [
            for (var j = 0; j < 7; j++) Expanded(child: j < slice.length ? slice[j] : const SizedBox.shrink()),
          ],
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: Spacing.sm,
      children: [
        Text(shortMonth(first), style: AppType.xsMedium.copyWith(color: c.fg(0.9))),
        Column(spacing: Spacing.xs, children: rows),
      ],
    );
  }

  /// Fraction of the daily goal listened: sample data for past days, real minutes for today.
  double _progress(int day, int? todayNumber) {
    if (todayNumber == null) return 0;
    if (day == todayNumber) return todayMinutes / (dailyGoal < 1 ? 1 : dailyGoal);
    if (day > todayNumber) return 0;
    final bucket = (day * 7 + 3) % 10;
    if (bucket <= 2) return 0;
    if (bucket <= 5) return 0.35 + (bucket - 3) * 0.2;
    return 1;
  }

  String? _cover(int day, int offset) => books.isEmpty ? null : books[(day * 5 + offset) % books.length].coverImage;
}

/// One calendar day: plain number, or a cover thumbnail with a progress ring.
class _DayCell extends StatelessWidget {
  const _DayCell({required this.day, required this.progress, required this.cover, required this.isToday});
  final int day;
  final double progress;
  final String? cover;
  final bool isToday;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final gold = c.isDark ? p3(0.98, 0.75, 0.14) : p3(0.92, 0.65, 0.02);
    final done = progress >= 1;
    return SizedBox(
      height: 40,
      child: Center(
        child: SizedBox.square(
          dimension: 36,
          child: Stack(
            alignment: Alignment.center,
            children: [
              if (isToday)
                Container(
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: gold.withValues(alpha: 0.18),
                    border: Border.all(color: gold, width: 2),
                  ),
                )
              else if (progress > 0 && cover != null) ...[
                ClipOval(
                  child: SizedBox.square(
                    dimension: 34,
                    child: Stack(
                      fit: StackFit.expand,
                      children: [
                        KitImage(cover!, width: 34, height: 34),
                        ColoredBox(color: Colors.black.withValues(alpha: done ? 0.55 : 0.35)),
                      ],
                    ),
                  ),
                ),
                CustomPaint(
                  size: const Size.square(36),
                  painter: _RingPainter(c.fg(0.25), c.foreground, done ? 0 : progress),
                ),
              ],
              if (done && !isToday)
                const KitIcon('checkmark', size: 12, color: Colors.white)
              else
                Text('$day', style: AppType.xs.copyWith(color: progress > 0 && !isToday ? Colors.white : c.fg(0.7))),
            ],
          ),
        ),
      ),
    );
  }
}

class _RingPainter extends CustomPainter {
  _RingPainter(this.track, this.color, this.progress);
  final Color track;
  final Color color;
  final double progress;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2
      ..strokeCap = StrokeCap.round;
    canvas.drawOval(rect, paint..color = track);
    if (progress > 0) {
      canvas.drawArc(rect, -1.5707963, 6.2831853 * progress.clamp(0, 1), false, paint..color = color);
    }
  }

  @override
  bool shouldRepaint(_RingPainter old) => old.progress != progress || old.color != color || old.track != track;
}
