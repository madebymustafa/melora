import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../design/components.dart';
import '../../design/glass.dart';
import '../../design/kit_icon.dart';
import '../../design/motion.dart';
import '../../design/theme.dart';

// Shared profile building blocks: small widgets and in-file mock data used by
// the profile, notes, reviews, leaderboard, goals and badge screens.

/// Color filter that scales saturation (1 = original, 0 = grayscale).
ColorFilter saturationFilter(double s) {
  const r = 0.2126, g = 0.7152, b = 0.0722;
  final i = 1 - s;
  return ColorFilter.matrix([
    r * i + s, g * i, b * i, 0, 0, //
    r * i, g * i + s, b * i, 0, 0, //
    r * i, g * i, b * i + s, 0, 0, //
    0, 0, 0, 1, 0,
  ]);
}

/// Formats a date as "Nov 6".
String shortMonthDay(DateTime d) => '${_months[d.month - 1]} ${d.day}';

/// Abbreviated month name ("Nov").
String shortMonth(DateTime d) => _months[d.month - 1];

const _months = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];

// MARK: Count-up text

/// Integer that counts up from zero when it appears and animates on change.
class ProfileCountText extends StatefulWidget {
  const ProfileCountText({super.key, required this.value, this.style});
  final int value;
  final TextStyle? style;

  @override
  State<ProfileCountText> createState() => _ProfileCountTextState();
}

class _ProfileCountTextState extends State<ProfileCountText> {
  int _from = 0;
  int _to = 0;
  bool _started = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return;
    _started = true;
    if (Motion.reduced(context)) {
      _to = _from = widget.value;
      return;
    }
    Future.delayed(const Duration(milliseconds: 250), () {
      if (mounted) setState(() => _to = widget.value);
    });
  }

  @override
  void didUpdateWidget(ProfileCountText old) {
    super.didUpdateWidget(old);
    if (old.value != widget.value) {
      _from = _to;
      _to = widget.value;
    }
  }

  @override
  Widget build(BuildContext context) => TweenAnimationBuilder<double>(
    tween: Tween(begin: _from.toDouble(), end: _to.toDouble()),
    duration: const Duration(milliseconds: 620),
    curve: Curves.easeOut,
    builder: (_, v, _) => Text(
      '${v.round()}',
      style: (widget.style ?? const TextStyle()).copyWith(fontFeatures: const [FontFeature.tabularFigures()]),
    ),
  );
}

// MARK: Medal shape

/// A rounded, scalloped medal outline.
class ProfileMedalShape extends StatelessWidget {
  const ProfileMedalShape({super.key, required this.color, this.lobes = 12, this.child});
  final Color color;
  final int lobes;
  final Widget? child;

  @override
  Widget build(BuildContext context) => CustomPaint(
    painter: _MedalPainter(color: color, lobes: lobes),
    child: child,
  );
}

class _MedalPainter extends CustomPainter {
  _MedalPainter({required this.color, required this.lobes});
  final Color color;
  final int lobes;

  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);
    final radius = math.min(size.width, size.height) / 2;
    final amplitude = radius * 0.05;
    const steps = 240;
    final path = Path();
    for (var step = 0; step <= steps; step++) {
      final angle = step / steps * 2 * math.pi;
      final r = radius - amplitude + amplitude * math.cos(lobes * angle);
      final p = center + Offset(math.cos(angle) * r, math.sin(angle) * r);
      step == 0 ? path.moveTo(p.dx, p.dy) : path.lineTo(p.dx, p.dy);
    }
    path.close();
    canvas.drawPath(
      path,
      Paint()
        ..color = color
        ..isAntiAlias = true,
    );
  }

  @override
  bool shouldRepaint(_MedalPainter old) => old.color != color || old.lobes != lobes;
}

// MARK: Actions row

/// Comment, like, bookmark and share counters under a post or review.
class ProfileActionsRow extends StatelessWidget {
  const ProfileActionsRow({
    super.key,
    required this.comments,
    required this.likes,
    this.isLiked = false,
    required this.bookmarks,
  });
  final int comments;
  final int likes;
  final bool isLiked;
  final int bookmarks;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final tint = c.fg(0.7);
    Widget item(Widget icon, int count) => Expanded(
      child: Row(
        spacing: Spacing.xxs,
        children: [
          icon,
          Text('$count', style: AppType.xs.copyWith(color: tint)),
        ],
      ),
    );
    return Row(
      children: [
        item(KitIcon('lucide-message-circle', size: 16, color: tint), comments),
        item(
          isLiked
              ? SizedBox.square(
                  dimension: 16,
                  child: Center(child: KitIcon('heart.fill', size: 14, color: p3(0.88, 0.12, 0.32))),
                )
              : KitIcon('lucide-heart', size: 16, color: tint),
          likes,
        ),
        item(KitIcon('lucide-bookmark', size: 16, color: tint), bookmarks),
        KitIcon('icon-share-small', size: 16, color: tint),
      ],
    );
  }
}

// MARK: Badges

/// An achievement shown on the profile, the goals screen and in the unlock celebration.
class ProfileBadge {
  const ProfileBadge({required this.id, required this.name, required this.message, this.isUnlocked = true});
  final String id;
  final String name;
  final String message;
  final bool isUnlocked;

  /// Kit image of the 3D badge art.
  String get imageName => 'badge-$id';

  static const sciFiVoyager = ProfileBadge(
    id: 'sci-fi-voyager',
    name: 'Sci-Fi Voyager',
    message: 'Explore the stars, one story at a time.',
  );

  static const nightOwl = ProfileBadge(
    id: 'night-owl',
    name: 'Night Owl',
    message: 'Late chapters make the best company.',
  );

  /// Achievements in the order they appear on the goals screen.
  static const samples = <ProfileBadge>[
    ProfileBadge(id: 'page-turner', name: 'Page Turner', message: 'Finish your first book.'),
    ProfileBadge(id: 'classics', name: 'Classics', message: 'Listen to five timeless classics.'),
    ProfileBadge(id: 'golden-ear', name: 'Golden Ear', message: 'Listen for a hundred hours.', isUnlocked: false),
    sciFiVoyager,
    ProfileBadge(id: '100-club', name: '100 Club', message: 'Finish a hundred titles.'),
    nightOwl,
    ProfileBadge(id: 'marathoner', name: 'Marathoner', message: 'Listen for ten hours in a week.'),
    ProfileBadge(id: 'russian-classics', name: 'Russian Classics', message: 'Dive into the great Russian novels.'),
    ProfileBadge(
      id: 'the-historian',
      name: 'The Historian',
      message: 'Explore history, one era at a time.',
      isUnlocked: false,
    ),
    ProfileBadge(id: 'early-bird', name: 'Early Bird', message: 'Start your day with a story.'),
    ProfileBadge(id: 'recommender', name: 'Recommender', message: 'Share books your friends will love.'),
    ProfileBadge(id: 'reviewer', name: 'Reviewer', message: 'Share thoughtful reviews.', isUnlocked: false),
  ];
}

/// The 3D badge artwork (desaturated and dimmed while locked).
class BadgeArt extends StatelessWidget {
  const BadgeArt({super.key, required this.badge, this.size = 100});
  final ProfileBadge badge;
  final double size;

  @override
  Widget build(BuildContext context) {
    final art = KitImage(badge.imageName, width: size, height: size, fit: BoxFit.contain);
    return ExcludeSemantics(
      child: badge.isUnlocked
          ? art
          : Opacity(
              opacity: 0.55,
              child: ColorFiltered(colorFilter: saturationFilter(0.35), child: art),
            ),
    );
  }
}

/// Label pill under a badge: clear glass tinted with the badge's color.
class BadgeLabel extends StatelessWidget {
  const BadgeLabel({super.key, required this.title, this.large = false});
  final String title;

  /// Uses the large (16 pt) type instead of 12 pt.
  final bool large;

  /// Badge accent colors (Display P3), matched to the badge artwork.
  static Color tint(String title) => switch (title.toLowerCase()) {
    'page turner' || 'early bird' => p3(0.93, 0.52, 0.36),
    'classics' || 'sci-fi voyager' => p3(0.68, 0.45, 0.92),
    'golden ear' || 'marathoner' => p3(0.35, 0.68, 0.95),
    '100 club' => p3(0.96, 0.5, 0.55),
    'night owl' => p3(0.5, 0.46, 0.82),
    'russian classics' => p3(0.72, 0.32, 0.32),
    'the historian' || 'reviewer' => p3(0.85, 0.66, 0.32),
    'recommender' => p3(0.4, 0.78, 0.5),
    _ => p3(0.6, 0.6, 0.65),
  };

  @override
  Widget build(BuildContext context) => Glass(
    tint: tint(title).withValues(alpha: 0.55),
    child: Container(
      height: 24,
      padding: const EdgeInsets.symmetric(horizontal: Spacing.sm),
      child: Center(
        widthFactor: 1,
        child: Text(
          title,
          maxLines: 1,
          style: (large ? AppType.lg : AppType.xs).copyWith(
            color: Colors.white,
            height: 1,
            shadows: [Shadow(color: Colors.black.withValues(alpha: 0.25), blurRadius: 2, offset: const Offset(0, 1))],
          ),
        ),
      ),
    ),
  );
}

// MARK: Notes mock

/// Pastel color options for a note (the same in dark and light, as in the design).
enum NoteSwatch {
  yellow(Color(0xFFFFF1B8), Color(0xFF92400E), Color(0xFFFDE68A)),
  green(Color(0xFFCDF7E1), Color(0xFF065F46), Color(0xFF6EE7B7)),
  blue(Color(0xFFC9E9FB), Color(0xFF075985), Color(0xFF7DD3FC)),
  indigo(Color(0xFFDDE2FF), Color(0xFF3730A3), Color(0xFFA5B4FC)),
  violet(Color(0xFFEAD9FB), Color(0xFF6B21A8), Color(0xFFD8B4FE)),
  pink(Color(0xFFF9D4FA), Color(0xFF86198F), Color(0xFFF0ABFC)),
  red(Color(0xFFFFD5DA), Color(0xFF9F1239), Color(0xFFFDA4AF));

  const NoteSwatch(this.fill, this.ink, this.dot);

  /// Note background.
  final Color fill;

  /// Readable text color on top of [fill].
  final Color ink;

  /// Color of the picker dot.
  final Color dot;

  String get title => name[0].toUpperCase() + name.substring(1);
}

/// A short personal note about a book.
class ProfileNote {
  ProfileNote({String? id, required this.text, DateTime? date, required this.swatch, this.isStarred = false})
    : id = id ?? '${DateTime.now().microsecondsSinceEpoch}-${_counter++}',
      date = date ?? DateTime.now();

  static int _counter = 0;

  final String id;
  final String text;
  final DateTime date;
  final NoteSwatch swatch;
  final bool isStarred;

  ProfileNote copyWith({String? text, NoteSwatch? swatch, bool? isStarred}) => ProfileNote(
    id: id,
    text: text ?? this.text,
    date: date,
    swatch: swatch ?? this.swatch,
    isStarred: isStarred ?? this.isStarred,
  );

  static List<ProfileNote> samples() {
    final now = DateTime.now();
    return [
      ProfileNote(
        text:
            "Power is never given freely, it's always taken. The hero's transformation from a boy into a leader "
            'is both terrifying and fascinating. What struck me most is how destiny and personal choice blur.',
        date: now.subtract(const Duration(days: 2)),
        swatch: NoteSwatch.yellow,
        isStarred: true,
      ),
      ProfileNote(
        text: 'Even the smallest person can change the course of the future, the journey proves it.',
        date: now.subtract(const Duration(days: 9)),
        swatch: NoteSwatch.indigo,
      ),
      ProfileNote(
        text: 'The tragedy of wasted potential. The endless hesitation felt both painful and familiar.',
        date: now.subtract(const Duration(days: 16)),
        swatch: NoteSwatch.green,
      ),
    ];
  }
}

/// Centered empty-state message (icon, title, optional description).
class ProfileEmptyState extends StatelessWidget {
  const ProfileEmptyState({super.key, required this.icon, required this.title, this.message});
  final String icon;
  final String title;
  final String? message;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: Spacing.xl),
      child: Column(
        spacing: Spacing.xs,
        children: [
          KitIcon(icon, size: 40, color: c.foregroundMuted),
          const SizedBox(height: Spacing.xxs),
          Text(title, style: AppType.title2.copyWith(color: c.foreground)),
          if (message != null)
            Text(
              message!,
              textAlign: TextAlign.center,
              style: AppType.base.copyWith(color: c.foregroundMuted),
            ),
        ],
      ),
    );
  }
}
