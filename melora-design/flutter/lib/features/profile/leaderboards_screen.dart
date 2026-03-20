import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:share_plus/share_plus.dart';

import '../../app/nav.dart';
import '../../core/models.dart';
import '../../core/services.dart';
import '../../design/components.dart';
import '../../design/controls.dart';
import '../../design/kit_widgets.dart';
import '../../design/motion.dart';
import '../../design/theme.dart';
import 'profile_shared.dart';

/// Listening-time ranking with a period switcher, a top-3 podium and a list.
class LeaderboardsScreen extends StatefulWidget {
  const LeaderboardsScreen({super.key});

  @override
  State<LeaderboardsScreen> createState() => _LeaderboardsScreenState();
}

class _LeaderboardsScreenState extends State<LeaderboardsScreen> {
  LeaderboardPeriod _period = LeaderboardPeriod.week;

  Future<void> _more() async {
    final share = await showAppActionSheet<bool>(
      context,
      actions: const [AppAlertAction('Share Leaderboard', value: true)],
    );
    if (share != true) return;
    final entries = LeaderboardMock.entries(_period, AppServices.repo.user);
    final me = entries.indexWhere((e) => e.isCurrentUser) + 1;
    SharePlus.instance.share(
      ShareParams(
        text:
            "I'm #$me on the ${_period.title.toLowerCase()} listening leaderboard with "
            '${entries[me - 1].hours} hours!',
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final entries = LeaderboardMock.entries(_period, AppServices.repo.user);
    return Scaffold(
      appBar: AppBar(
        title: const Text('Leaderboards \u{1F3C6}'),
        actions: [BarIconButton(icon: 'icon-ellipsis-vertical', tooltip: 'More', onPressed: _more)],
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.fromLTRB(Spacing.md, 0, Spacing.md, Spacing.xl + AppNav.bottomInset(context)),
        child: Column(
          spacing: Spacing.lg,
          children: [
            Appear(
              child: AppSegmented<LeaderboardPeriod>(
                segments: {for (final p in LeaderboardPeriod.values) p: p.title},
                value: _period,
                onChanged: (p) {
                  HapticFeedback.selectionClick();
                  setState(() => _period = p);
                },
              ),
            ),
            if (entries.length >= 3)
              _Podium(key: ValueKey(_period), first: entries[0], second: entries[1], third: entries[2]),
            Column(
              spacing: Spacing.xxs,
              children: [
                for (var i = 3; i < entries.length; i++)
                  Appear(
                    key: ValueKey(entries[i].id),
                    delay: Motion.stagger * (i - 3).clamp(0, 6),
                    offset: 20,
                    child: _Row(rank: i + 1, entry: entries[i]),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

// MARK: - Podium

class _Podium extends StatefulWidget {
  const _Podium({super.key, required this.first, required this.second, required this.third});
  final LeaderboardEntry first, second, third;

  @override
  State<_Podium> createState() => _PodiumState();
}

class _PodiumState extends State<_Podium> with SingleTickerProviderStateMixin {
  late final _rise = AnimationController(vsync: this, duration: const Duration(milliseconds: 900));

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (Motion.reduced(context)) {
      _rise.value = 1;
    } else if (!_rise.isAnimating && _rise.value == 0) {
      Future.delayed(const Duration(milliseconds: 120), () {
        if (mounted) _rise.forward();
      });
    }
  }

  @override
  void dispose() {
    _rise.dispose();
    super.dispose();
  }

  /// Ring / badge color per rank (P3): gold, green, purple.
  Color _rankColor(AppColors c, int rank) => switch (rank) {
    1 => c.isDark ? p3(1.0, 0.65, 0.05) : p3(0.96, 0.6, 0.02),
    2 => c.isDark ? p3(0.1, 0.78, 0.55) : p3(0.05, 0.7, 0.48),
    _ => c.isDark ? p3(0.6, 0.38, 1.0) : p3(0.52, 0.3, 0.95),
  };

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: Spacing.md),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        Expanded(child: _column(context, widget.second, 2, 70)),
        Expanded(
          child: Transform.translate(offset: const Offset(0, -14), child: _column(context, widget.first, 1, 84)),
        ),
        Expanded(child: _column(context, widget.third, 3, 70)),
      ],
    ),
  );

  Widget _column(BuildContext context, LeaderboardEntry entry, int rank, double avatar) {
    final c = context.colors;
    final color = _rankColor(c, rank);
    final seal = rank == 1 ? 40.0 : 34.0;
    final pop = CurvedAnimation(
      parent: _rise,
      curve: Interval((rank * 0.08).clamp(0, 0.5), 1, curve: Motion.pop),
    );
    return MergeSemantics(
      child: Column(
        children: [
          SizedBox(
            height: avatar + 6,
            child: Stack(
              clipBehavior: Clip.none,
              alignment: Alignment.center,
              children: [
                if (rank == 1)
                  Transform.translate(
                    offset: Offset(0, avatar * 0.12),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      spacing: avatar * 0.62,
                      children: [
                        _AnimatedLaurel(leading: true, color: color, height: avatar * 0.62),
                        _AnimatedLaurel(leading: false, color: color, height: avatar * 0.62),
                      ],
                    ),
                  ),
                AnimatedBuilder(
                  animation: pop,
                  builder: (_, child) => Opacity(
                    opacity: pop.value.clamp(0, 1),
                    child: Transform.scale(scale: 0.6 + 0.4 * pop.value, child: child),
                  ),
                  child: Container(
                    padding: const EdgeInsets.all(0.5),
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(color: color, width: 2.5),
                    ),
                    child: ProfileAvatar(symbol: entry.symbol, image: entry.image, size: avatar),
                  ),
                ),
                Transform.translate(
                  offset: Offset(avatar * 0.42, -avatar * 0.4),
                  child: SizedBox.square(
                    dimension: seal,
                    child: ProfileMedalShape(
                      color: color,
                      lobes: 8,
                      child: Center(
                        child: Text(
                          '#$rank',
                          style: TextStyle(
                            fontSize: rank == 1 ? 17 : 14,
                            fontWeight: FontWeight.w700,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
                Transform.translate(
                  offset: Offset(0, avatar / 2 + 4),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: Spacing.xs, vertical: 4),
                    decoration: ShapeDecoration(
                      color: c.elevated,
                      shape: StadiumBorder(side: BorderSide(color: c.border, width: 0.5)),
                    ),
                    child: Text('${entry.hours} hours', style: AppType.xsMedium.copyWith(color: c.fg(0.8))),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 6 + Spacing.sm),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(entry.name, maxLines: 1, style: AppType.baseMedium.copyWith(color: c.foreground)),
          ),
        ],
      ),
    );
  }
}

/// A laurel branch that grows in once (bottom to top). Use a leading/trailing pair.
class _AnimatedLaurel extends StatefulWidget {
  const _AnimatedLaurel({required this.leading, required this.color, required this.height});
  final bool leading;
  final Color color;
  final double height;

  @override
  State<_AnimatedLaurel> createState() => _AnimatedLaurelState();
}

class _AnimatedLaurelState extends State<_AnimatedLaurel> with SingleTickerProviderStateMixin {
  late final _draw = AnimationController(vsync: this, duration: const Duration(milliseconds: 900));

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (Motion.reduced(context)) {
      _draw.value = 1;
    } else if (_draw.value == 0 && !_draw.isAnimating) {
      Future.delayed(const Duration(milliseconds: 300), () {
        if (mounted) _draw.forward();
      });
    }
  }

  @override
  void dispose() {
    _draw.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final h = widget.height;
    final svg = SvgPicture.asset(
      'assets/icons/wrapped-laurel.svg',
      width: h * 0.6,
      height: h,
      colorFilter: ColorFilter.mode(widget.color, BlendMode.srcIn),
    );
    return ExcludeSemantics(
      child: AnimatedBuilder(
        animation: _draw,
        builder: (_, child) {
          final t = Curves.easeOut.transform(_draw.value);
          return Opacity(
            opacity: t,
            child: ClipRect(clipper: _BottomUpClipper(t), child: child),
          );
        },
        child: Transform.flip(flipX: !widget.leading, child: svg),
      ),
    );
  }
}

class _BottomUpClipper extends CustomClipper<Rect> {
  _BottomUpClipper(this.fraction);
  final double fraction;
  @override
  Rect getClip(Size size) => Rect.fromLTRB(0, size.height * (1 - fraction), size.width, size.height);
  @override
  bool shouldReclip(_BottomUpClipper old) => old.fraction != fraction;
}

// MARK: - Row

class _Row extends StatelessWidget {
  const _Row({required this.rank, required this.entry});
  final int rank;
  final LeaderboardEntry entry;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final medal = c.isDark ? p3(0.99, 0.82, 0.25) : p3(0.99, 0.78, 0.2);
    return MergeSemantics(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: Spacing.sm, vertical: Spacing.xs),
        child: Row(
          spacing: Spacing.sm,
          children: [
            SizedBox.square(
              dimension: 44,
              child: ProfileMedalShape(
                color: medal,
                lobes: 8,
                child: Center(
                  child: Text('#$rank', style: AppType.smMedium.copyWith(color: const Color(0xFF422006))),
                ),
              ),
            ),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: 2,
                children: [
                  Text(entry.name, style: AppType.baseMedium.copyWith(color: c.foreground)),
                  Text('${entry.hours} hours', style: AppType.sm.copyWith(color: c.foregroundMuted)),
                ],
              ),
            ),
            _changeLabel(context),
            ProfileAvatar(symbol: entry.symbol, image: entry.image, size: 48),
          ],
        ),
      ),
    );
  }

  Widget _changeLabel(BuildContext context) {
    final c = context.colors;
    if (entry.change == 0) return Text('—', style: AppType.sm.copyWith(color: c.foregroundMuted));
    final up = entry.change > 0;
    return Column(
      mainAxisSize: MainAxisSize.min,
      spacing: 2,
      children: [
        Text('${entry.change.abs()}', style: AppType.sm.copyWith(color: c.foreground)),
        Icon(
          context.isCupertino
              ? (up ? CupertinoIcons.chevron_up : CupertinoIcons.chevron_down)
              : (up ? Icons.keyboard_arrow_up_rounded : Icons.keyboard_arrow_down_rounded),
          size: context.isCupertino ? 11 : 16,
          color: up ? c.successBright : c.destructive,
        ),
      ],
    );
  }
}

// MARK: - Mock data

/// Time window of the leaderboard.
enum LeaderboardPeriod {
  week('This Week'),
  month('This Month'),
  allTime('All Time');

  const LeaderboardPeriod(this.title);
  final String title;
}

class LeaderboardEntry {
  const LeaderboardEntry({
    required this.id,
    required this.name,
    required this.symbol,
    required this.image,
    required this.hours,
    required this.change,
    required this.isCurrentUser,
  });
  final String id;
  final String name;
  final String symbol;
  final String? image;
  final int hours;

  /// Positions gained (positive) or lost (negative) since the previous period.
  final int change;
  final bool isCurrentUser;
}

/// Fictional leaderboard data. Replace with a backend response.
class LeaderboardMock {
  static const _roster = [
    ('Anna Kovács', 'leaf.fill', 'avatar-person-13'),
    ('Liam Carter', 'moon.stars.fill', 'avatar-person-14'),
    ('Sofia Mendes', 'sparkles', 'avatar-person-15'),
    ('Mateo Rossi', 'headphones', 'avatar-person-16'),
    ('Elena Petrova', 'book.fill', 'avatar-person-17'),
    ('Jonas Müller', 'star.fill', 'avatar-person-10'),
    ('Isabella Chen', 'flame.fill', 'avatar-person-11'),
    ('David Kim', 'bolt.fill', 'avatar-person-09'),
    ('Lucas Silva', 'cloud.sun.fill', 'avatar-person-08'),
  ];

  static (List<int>, List<int>, int, int) _data(LeaderboardPeriod period) => switch (period) {
    LeaderboardPeriod.week => ([23, 17, 16, 15, 15, 14, 13, 11, 9], [1, 2, -2, 1, -1, 0, 2, 2, 2], 38, 3),
    LeaderboardPeriod.month => ([96, 88, 81, 74, 70, 66, 61, 55, 49], [0, 1, 2, -1, 1, 2, -2, 0, 1], 79, 2),
    LeaderboardPeriod.allTime => ([412, 388, 361, 340, 322, 301, 280, 262, 240], [0, 0, 1, -1, 0, 2, -1, 1, 0], 305, 1),
  };

  static List<LeaderboardEntry> entries(LeaderboardPeriod period, UserProfile? user) {
    final (hours, changes, userHours, userChange) = _data(period);
    final result = [
      for (var i = 0; i < _roster.length; i++)
        LeaderboardEntry(
          id: _roster[i].$1,
          name: _roster[i].$1,
          symbol: _roster[i].$2,
          image: _roster[i].$3,
          hours: hours[i],
          change: changes[i],
          isCurrentUser: false,
        ),
      LeaderboardEntry(
        id: 'current-user',
        name: user?.name ?? 'You',
        symbol: user?.avatarSymbol ?? 'person.fill',
        image: user?.avatarImage,
        hours: userHours,
        change: userChange,
        isCurrentUser: true,
      ),
    ];
    final indexed = result.indexed.toList()
      ..sort((a, b) {
        final byHours = b.$2.hours.compareTo(a.$2.hours);
        return byHours != 0 ? byHours : a.$1.compareTo(b.$1);
      });
    return [for (final e in indexed) e.$2];
  }
}
