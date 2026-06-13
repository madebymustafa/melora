import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../app/nav.dart';
import '../../app/routes.dart';
import '../../core/services.dart';
import '../../design/components.dart';
import '../../design/controls.dart';
import '../../design/glass.dart';
import '../../design/kit_icon.dart';
import '../../design/kit_widgets.dart';
import '../../design/motion.dart';
import '../../design/theme.dart';
import '../account/account_detail_screen.dart';
import 'add_note_screen.dart';
import 'profile_bookshelf.dart';
import 'profile_notes.dart';
import 'profile_reviews_screen.dart';
import 'profile_shared.dart';

/// The profile card's tabs.
enum ProfileTab {
  timeline('Timeline'),
  bookshelf('Bookshelf'),
  notes('Notes'),
  reviews('Reviews');

  const ProfileTab(this.title);
  final String title;
}

/// The signed-in user's profile: identity header, a "now listening" bar and a
/// card with Timeline, Bookshelf, Notes and Reviews tabs.
class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  ProfileTab _tab = ProfileTab.timeline;
  List<ProfileNote> _notes = ProfileNote.samples();

  void _addNote() => showAppSheet(
    context,
    expand: true,
    builder: (_) => AddNoteScreen(onSaveNote: (note) => setState(() => _notes = [note, ..._notes])),
  );

  void _editNote(ProfileNote note) => showAppSheet(
    context,
    expand: true,
    builder: (_) => AddNoteScreen(
      editing: note,
      onSaveNote: (updated) => setState(() => _notes = [for (final n in _notes) n.id == updated.id ? updated : n]),
    ),
  );

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final bottom = AppNav.bottomInset(context);
    return Scaffold(
      appBar: AppBar(
        title: const Text('Profile'),
        actions: [
          TextButton(
            onPressed: () => AppNav.push(context, const AccountDetailScreen()),
            child: Text('Edit Profile', style: AppType.smMedium.copyWith(color: c.foreground)),
          ),
          const SizedBox(width: Spacing.xs),
        ],
      ),
      body: Stack(
        children: [
          SingleChildScrollView(
            padding: EdgeInsets.fromLTRB(
              Spacing.md,
              0,
              Spacing.md,
              Spacing.xl + bottom + (_tab == ProfileTab.notes ? 52 : 0),
            ),
            child: Column(
              spacing: Spacing.md,
              children: [
                Appear(child: _header(context)),
                Appear(delay: Motion.stagger, child: _nowListening(context)),
                Appear(delay: Motion.stagger * 2, child: _card(context)),
              ],
            ),
          ),
          Positioned(
            left: 0,
            right: 0,
            bottom: bottom + Spacing.xs,
            child: Center(
              child: AnimatedSwitcher(
                duration: Motion.springDuration,
                switchInCurve: Motion.spring,
                transitionBuilder: (child, anim) => FadeTransition(
                  opacity: anim,
                  child: SlideTransition(
                    position: Tween(begin: const Offset(0, 1), end: Offset.zero).animate(anim),
                    child: child,
                  ),
                ),
                child: _tab == ProfileTab.notes ? _addNoteButton(context) : const SizedBox.shrink(),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // MARK: Header

  Widget _header(BuildContext context) {
    final c = context.colors;
    final user = AppServices.repo.user;
    final meta = AppType.xs.copyWith(color: c.foregroundMuted);
    return Padding(
      padding: const EdgeInsets.only(top: Spacing.xs),
      child: SizedBox(
        width: double.infinity,
        child: Column(
          children: [
            ProfileAvatar(
              symbol: user?.avatarSymbol ?? 'person.fill',
              image: user?.avatarImage,
              size: 64,
              showsOnlineDot: true,
            ),
            const SizedBox(height: Spacing.xs),
            Row(
              mainAxisSize: MainAxisSize.min,
              spacing: Spacing.xxs,
              children: [
                Text(user?.name ?? 'Listener', style: AppType.lgMedium.copyWith(color: c.foreground)),
                const VerifiedBadge(),
              ],
            ),
            const SizedBox(height: Spacing.xxs),
            Text('Dostoevsky for depth, Gogol for grin.', style: AppType.xs.copyWith(color: c.fg(0.9))),
            const SizedBox(height: Spacing.xxs),
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                KitIcon('lucide-map-pin', size: 12, color: c.foregroundMuted),
                const SizedBox(width: Spacing.xxs),
                Text('Italy', style: meta),
                const SizedBox(width: Spacing.sm),
                KitIcon('lucide-calendar', size: 12, color: c.foregroundMuted),
                const SizedBox(width: Spacing.xxs),
                Text('Joined July 2025', style: meta),
              ],
            ),
            const SizedBox(height: Spacing.xs + Spacing.xxs),
            Row(
              mainAxisSize: MainAxisSize.min,
              spacing: Spacing.xs,
              children: [_followChip(context, 149, 'Followers'), _followChip(context, 311, 'Following')],
            ),
          ],
        ),
      ),
    );
  }

  Widget _followChip(BuildContext context, int value, String label) {
    final c = context.colors;
    final style = AppType.xsMedium.copyWith(color: c.foreground);
    return Container(
      height: 24,
      padding: const EdgeInsets.symmetric(horizontal: Spacing.xs),
      decoration: ShapeDecoration(
        color: c.card,
        shape: StadiumBorder(side: BorderSide(color: c.border, width: 0.5)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        spacing: Spacing.xxs,
        children: [
          ProfileCountText(value: value, style: style),
          Text(label, style: style),
        ],
      ),
    );
  }

  // MARK: Now listening

  Widget _nowListening(BuildContext context) {
    final c = context.colors;
    final repo = AppServices.repo;
    return ListenableBuilder(
      listenable: AppServices.player,
      builder: (context, _) {
        final book = AppServices.player.book ?? repo.book('book-oblomov') ?? repo.books.firstOrNull;
        final author = book == null ? '' : repo.author(book.authorId)?.name ?? '';
        final tint = c.fg(0.7);
        return Pressable(
          onTap: book == null ? null : () => Routes.bookDetail(context, book),
          child: Container(
            height: 32,
            padding: const EdgeInsets.symmetric(horizontal: Spacing.md),
            decoration: ShapeDecoration(
              color: c.card,
              shape: StadiumBorder(side: BorderSide(color: c.border, width: 0.5)),
            ),
            child: Row(
              spacing: Spacing.xs,
              children: [
                KitIcon('lucide-headphones', size: 12, color: tint),
                Expanded(
                  child: Text(
                    'Now Listening: “${book?.title ?? ''}” by $author',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppType.xs.copyWith(color: tint),
                  ),
                ),
                KitIcon('lucide-chevron-right', size: 14, color: tint),
              ],
            ),
          ),
        );
      },
    );
  }

  // MARK: Tabs card

  Widget _card(BuildContext context) {
    final content = switch (_tab) {
      ProfileTab.timeline => const ProfileTimeline(),
      ProfileTab.bookshelf => const ProfileBookshelfList(),
      ProfileTab.notes => ProfileNotesList(
        notes: _notes,
        onEdit: _editNote,
        onToggleStar: (note) => setState(() {
          _notes = [for (final n in _notes) n.id == note.id ? n.copyWith(isStarred: !n.isStarred) : n];
        }),
        onDelete: (note) => setState(() => _notes = _notes.where((n) => n.id != note.id).toList()),
      ),
      ProfileTab.reviews => const ProfileReviewsList(),
    };
    return CardSurface(
      radius: Radii.lg,
      child: Column(
        spacing: Spacing.lg,
        children: [
          AppSegmented<ProfileTab>(
            segments: {for (final t in ProfileTab.values) t: t.title},
            value: _tab,
            onChanged: (t) {
              HapticFeedback.selectionClick();
              setState(() => _tab = t);
            },
          ),
          AnimatedSwitcher(
            duration: Motion.smoothDuration,
            layoutBuilder: (current, previous) =>
                Stack(alignment: Alignment.topCenter, children: [...previous, ?current]),
            child: KeyedSubtree(key: ValueKey(_tab), child: content),
          ),
        ],
      ),
    );
  }

  Widget _addNoteButton(BuildContext context) {
    final c = context.colors;
    return Pressable(
      key: const ValueKey('add-note'),
      onTap: _addNote,
      child: Glass(
        child: SizedBox(
          height: 44,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: Spacing.lg),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              spacing: Spacing.xs,
              children: [
                KitIcon('lucide-pen-line', size: 16, color: c.foreground),
                Text('Add Note', style: AppType.smMedium.copyWith(color: c.foreground)),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// MARK: - Timeline

/// The user's activity feed: a finished-book post, a photo post and an achievement.
class ProfileTimeline extends StatefulWidget {
  const ProfileTimeline({super.key});

  @override
  State<ProfileTimeline> createState() => _ProfileTimelineState();
}

class _ProfileTimelineState extends State<ProfileTimeline> {
  static const _initiallyLiked = {0, 2};
  final _liked = {..._initiallyLiked};

  void _toggle(int i) {
    HapticFeedback.lightImpact();
    setState(() => _liked.contains(i) ? _liked.remove(i) : _liked.add(i));
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final body = AppType.base.copyWith(color: c.fg(0.9));
    final bold = body.copyWith(fontWeight: FontWeight.w700);
    return Column(
      children: [
        _activity(
          context,
          index: 0,
          time: '15:24',
          text: Text.rich(
            TextSpan(
              style: body,
              children: [
                const TextSpan(text: 'Finished reading '),
                TextSpan(text: 'War and Peace', style: bold),
                const TextSpan(text: ' by '),
                TextSpan(text: 'Leo Tolstoy', style: bold),
                const TextSpan(text: '.'),
              ],
            ),
          ),
        ),
        _divider(context),
        _activity(
          context,
          index: 1,
          time: 'Yesterday',
          text: Text(
            'Halfway through 1984 and I’m both hooked and uncomfortable… in a good way. \u{1F605}',
            style: body,
          ),
          media: Padding(
            padding: const EdgeInsets.only(top: Spacing.xs),
            child: ClipRSuperellipse(
              borderRadius: BorderRadius.circular(Radii.md),
              child: const KitImage('profile-post-photo', width: double.infinity, height: 339),
            ),
          ),
        ),
        _divider(context),
        _activity(
          context,
          index: 2,
          time: 'Jul 27',
          media: Container(
            padding: const EdgeInsets.all(Spacing.xs),
            decoration: ShapeDecoration(
              color: c.cardInner,
              shape: RoundedSuperellipseBorder(borderRadius: BorderRadius.circular(Radii.md)),
            ),
            child: Row(
              spacing: Spacing.xs,
              children: [
                const BadgeArt(badge: ProfileBadge.nightOwl, size: 72),
                Expanded(
                  child: Text(
                    '“Achieved the Night Owl milestone for staying up late with a book.”',
                    style: AppType.sm.copyWith(color: c.fg(0.7)),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _divider(BuildContext context) => Padding(
    padding: const EdgeInsets.only(left: 44, top: Spacing.md, bottom: Spacing.md),
    child: Container(height: 0.5, color: context.colors.border),
  );

  Widget _activity(BuildContext context, {required int index, required String time, Widget? text, Widget? media}) {
    final c = context.colors;
    final user = AppServices.repo.user;
    final liked = _liked.contains(index);
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: Spacing.sm,
      children: [
        Avatar(image: user?.avatarImage, symbol: user?.avatarSymbol ?? 'person.fill', size: 28),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: Spacing.xs,
            children: [
              Row(
                spacing: Spacing.xs,
                children: [
                  Expanded(
                    child: Text(user?.name ?? 'Listener', style: AppType.xsMedium.copyWith(color: c.fg(0.9))),
                  ),
                  Text(time, style: AppType.xs.copyWith(color: c.foregroundMuted)),
                  KitIcon('lucide-ellipsis', size: 14, color: c.fg(0.7)),
                ],
              ),
              ?text,
              ?media,
              Padding(
                padding: const EdgeInsets.only(top: Spacing.xxs),
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: () => _toggle(index),
                  child: ProfileActionsRow(
                    comments: 3,
                    likes: 18 + (liked ? 1 : 0) - (_initiallyLiked.contains(index) ? 1 : 0),
                    isLiked: liked,
                    bookmarks: 2,
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
