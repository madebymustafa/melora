import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:share_plus/share_plus.dart';

import '../../app/nav.dart';
import '../../app/routes.dart';
import '../../core/models.dart';
import '../../core/services.dart';
import '../../design/components.dart';
import '../../design/controls.dart';
import '../../design/kit_icon.dart';
import '../../design/kit_widgets.dart';
import '../../design/motion.dart';
import '../../design/theme.dart';
import '../listen_together/listen_together_screen.dart';
import 'feed_components.dart';
import 'feed_models.dart';

enum _Tab { timeline, bookshelf, reviews }

/// Another reader's profile: header, follow button and timeline / bookshelf / reviews.
class PublicProfileScreen extends StatefulWidget {
  const PublicProfileScreen({super.key, required this.user});
  final FeedUser user;

  @override
  State<PublicProfileScreen> createState() => _PublicProfileScreenState();
}

class _PublicProfileScreenState extends State<PublicProfileScreen> {
  _Tab _tab = _Tab.timeline;
  bool _isFollowing = false;
  late final List<FeedPost> _posts = _styled(_ownPosts());

  FeedUser get user => widget.user;

  List<FeedPost> _ownPosts() {
    final own = FeedMock.posts().where((p) => p.author.id == user.id).toList();
    if (own.isNotEmpty) return own;
    return [
      for (final p in FeedMock.posts().take(3))
        FeedPost(
          author: user,
          text: p.text,
          dateText: p.dateText,
          attachment: p.attachment,
          likes: p.likes,
          comments: p.comments,
          saves: p.saves,
          isLiked: p.isLiked,
        ),
    ];
  }

  /// Timeline rows use the profile portrait and hide the verified badge, as in the design.
  List<FeedPost> _styled(List<FeedPost> posts) {
    final author = user.copyWith(avatarImage: user.profileImage ?? user.avatarImage, showsBadgeOnPosts: false);
    return [for (final p in posts) p.copyWith(author: author)];
  }

  void _toggleFollow() {
    HapticFeedback.mediumImpact();
    setState(() => _isFollowing = !_isFollowing);
  }

  Future<void> _more() async {
    final choice = await showAppActionSheet<String>(
      context,
      actions: [
        const AppAlertAction('Share profile', value: 'share'),
        AppAlertAction('Mute ${user.name}', value: 'mute'),
        const AppAlertAction('Report', value: 'report', destructive: true),
      ],
    );
    if (!mounted) return;
    switch (choice) {
      case 'share':
        SharePlus.instance.share(ShareParams(text: '${user.name} (${user.handle}) on Audiobook'));
      case 'mute':
        showToast(context, '${user.name} muted');
      case 'report':
        showToast(context, 'Thanks, we’ll review this profile');
    }
  }

  void _listenTogether() =>
      AppNav.present(context, ListenTogetherScreen(friendName: user.firstName, closesWhenCancelled: true));

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final book = user.nowListeningBookId == null ? null : AppServices.repo.book(user.nowListeningBookId!);
    return Scaffold(
      backgroundColor: c.background,
      appBar: AppBar(
        centerTitle: false,
        titleSpacing: 0,
        title: Text('Feed', style: AppType.xlSemibold.copyWith(color: c.foreground)),
        actions: [
          IconButton(
            tooltip: 'More',
            onPressed: _more,
            icon: FeedEllipsis(vertical: true, color: c.foreground),
          ),
          Center(
            child: Pressable(
              onTap: _toggleFollow,
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 250),
                height: 34,
                padding: const EdgeInsets.symmetric(horizontal: Spacing.md),
                decoration: ShapeDecoration(shape: const StadiumBorder(), color: c.primary),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    KitIcon(_isFollowing ? 'checkmark' : 'plus', size: 14, color: c.primaryForeground),
                    const SizedBox(width: Spacing.xs),
                    Text(
                      _isFollowing ? 'Following' : 'Follow',
                      style: AppType.smMedium.copyWith(color: c.primaryForeground),
                    ),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(width: Spacing.md),
        ],
      ),
      body: RefreshIndicator.adaptive(
        onRefresh: () => Future<void>.delayed(const Duration(seconds: 1)),
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: EdgeInsets.fromLTRB(Spacing.md, Spacing.sm, Spacing.md, Spacing.xl + AppNav.bottomInset(context)),
          children: [
            _header(context),
            if (book != null) ...[
              const SizedBox(height: Spacing.lg),
              Appear(delay: Motion.stagger * 3, child: _nowListening(context, book)),
            ],
            const SizedBox(height: Spacing.lg),
            Appear(
              delay: Motion.stagger * 5,
              child: Center(child: _ListenTogetherButton(onPressed: _listenTogether)),
            ),
            const SizedBox(height: Spacing.lg),
            Appear(delay: Motion.stagger * 6, child: _panel(context)),
          ],
        ),
      ),
    );
  }

  // MARK: Header

  Widget _header(BuildContext context) {
    final c = context.colors;
    return Column(
      children: [
        Appear(
          scale: 0.6,
          curve: Motion.pop,
          child: ProfileAvatar(
            symbol: user.avatarSymbol,
            image: user.profileImage ?? user.avatarImage,
            size: 64,
            showsOnlineDot: true,
          ),
        ),
        const SizedBox(height: Spacing.xs),
        Appear(
          delay: Motion.stagger,
          child: Column(
            children: [
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(user.name, style: AppType.xlSemibold.copyWith(color: c.foreground)),
                  if (user.isVerified) ...[const SizedBox(width: Spacing.xxs), const VerifiedBadge(size: 18)],
                ],
              ),
              const SizedBox(height: Spacing.xxs),
              Text(
                user.bio,
                textAlign: TextAlign.center,
                style: AppType.sm.copyWith(color: c.fg(0.7)),
              ),
              const SizedBox(height: Spacing.xxs),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  _detail(context, 'icon-map-pin', user.location),
                  const SizedBox(width: Spacing.sm),
                  _detail(context, 'icon-calendar', 'Joined ${user.joined}'),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: Spacing.xs),
        Appear(
          delay: Motion.stagger * 2,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              _tag(context, user.followers + (_isFollowing ? 1 : 0), 'Followers'),
              const SizedBox(width: Spacing.xs),
              _tag(context, user.following, 'Following'),
            ],
          ),
        ),
      ],
    );
  }

  Widget _detail(BuildContext context, String icon, String text) {
    final color = context.colors.fg(0.7);
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        KitIcon(icon, size: 12, color: color),
        const SizedBox(width: Spacing.xxs),
        Text(text, style: AppType.xs.copyWith(color: color)),
      ],
    );
  }

  Widget _tag(BuildContext context, int value, String title) {
    final c = context.colors;
    return Container(
      height: 24,
      padding: const EdgeInsets.symmetric(horizontal: Spacing.xs),
      decoration: ShapeDecoration(
        shape: StadiumBorder(side: BorderSide(color: c.border, width: 0.5)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          AnimatedSwitcher(
            duration: const Duration(milliseconds: 250),
            child: Text(
              '$value',
              key: ValueKey(value),
              style: AppType.xs.copyWith(color: c.fg(0.7), fontFeatures: const [FontFeature.tabularFigures()]),
            ),
          ),
          const SizedBox(width: Spacing.xxs),
          Text(title, style: AppType.xs.copyWith(color: c.foreground)),
        ],
      ),
    );
  }

  Widget _nowListening(BuildContext context, Book book) {
    final c = context.colors;
    final color = c.fg(0.7);
    final author = AppServices.repo.author(book.authorId)?.name ?? '';
    return Pressable(
      onTap: () => Routes.book(context, book),
      scale: 0.98,
      child: Container(
        height: 32,
        padding: const EdgeInsets.symmetric(horizontal: Spacing.md),
        decoration: ShapeDecoration(
          color: c.card,
          shape: StadiumBorder(side: BorderSide(color: c.border, width: 0.5)),
        ),
        child: Row(
          children: [
            KitIcon('headphones', size: 12, color: color),
            const SizedBox(width: Spacing.xs),
            Expanded(
              child: Text(
                'Now Listening: “${book.title}” by $author',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppType.xs.copyWith(color: color),
              ),
            ),
            const SizedBox(width: Spacing.xs),
            KitIcon('chevron.right', size: 14, color: color),
          ],
        ),
      ),
    );
  }

  // MARK: Content panel

  Widget _panel(BuildContext context) {
    final c = context.colors;
    return Container(
      padding: const EdgeInsets.all(Spacing.md),
      decoration: ShapeDecoration(
        color: c.elevated,
        shape: RoundedSuperellipseBorder(
          borderRadius: BorderRadius.circular(Radii.xl),
          side: BorderSide(color: c.border, width: 0.5),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AppSegmented<_Tab>(
            segments: {
              _Tab.timeline: 'Timeline',
              _Tab.bookshelf: 'Bookshelf (${user.bookshelfCount})',
              _Tab.reviews: 'Reviews',
            },
            value: _tab,
            onChanged: (t) {
              HapticFeedback.selectionClick();
              setState(() => _tab = t);
            },
          ),
          const SizedBox(height: Spacing.lg),
          AnimatedSwitcher(
            duration: const Duration(milliseconds: 250),
            layoutBuilder: (current, previous) =>
                Stack(alignment: Alignment.topCenter, children: [...previous, ?current]),
            child: KeyedSubtree(
              key: ValueKey(_tab),
              child: switch (_tab) {
                _Tab.timeline => _timeline(),
                _Tab.bookshelf => _bookshelf(),
                _Tab.reviews => _reviews(context),
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _timeline() => Column(
    children: [
      for (var i = 0; i < _posts.length; i++) ...[
        FeedPostRow(post: _posts[i], avatarSize: 28),
        if (i < _posts.length - 1) ...[
          const SizedBox(height: Spacing.md + Spacing.xxs),
          const FeedHairline(),
          const SizedBox(height: Spacing.md + Spacing.xxs),
        ],
      ],
    ],
  );

  Widget _bookshelf() => LayoutBuilder(
    builder: (context, constraints) {
      final side = ((constraints.maxWidth - Spacing.sm * 2) / 3).floorToDouble();
      return Wrap(
        spacing: Spacing.sm,
        runSpacing: Spacing.sm,
        children: [
          for (final book in AppServices.repo.books)
            Pressable(
              onTap: () => Routes.book(context, book),
              semanticLabel: book.title,
              child: BookCover.book(book, width: side),
            ),
        ],
      );
    },
  );

  Widget _reviews(BuildContext context) {
    final c = context.colors;
    final repo = AppServices.repo;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (final review in repo.reviews.take(4)) ...[
          Padding(
            padding: const EdgeInsets.all(Spacing.md),
            child: SizedBox(
              width: double.infinity,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (repo.book(review.bookId) case final book?) ...[
                    Text(book.title, style: AppType.baseMedium.copyWith(color: c.foreground)),
                    const SizedBox(height: Spacing.xs),
                  ],
                  RatingLabel(rating: review.rating.toDouble(), count: review.likes),
                  const SizedBox(height: Spacing.xs),
                  Text(
                    review.text,
                    maxLines: 3,
                    overflow: TextOverflow.ellipsis,
                    style: AppType.base.copyWith(color: c.fg(0.75)),
                  ),
                ],
              ),
            ),
          ),
          Divider(height: 0.5, thickness: 0.5, color: c.border),
        ],
      ],
    );
  }
}

/// "Listen Together" call to action.
class _ListenTogetherButton extends StatelessWidget {
  const _ListenTogetherButton({required this.onPressed});
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Pressable(
      onTap: onPressed,
      child: Container(
        height: 34,
        padding: const EdgeInsets.symmetric(horizontal: Spacing.md),
        decoration: ShapeDecoration(shape: const StadiumBorder(), color: c.primary),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            KitIcon('icon-users', size: 14, color: c.primaryForeground),
            const SizedBox(width: Spacing.xs),
            Text('Listen Together', style: AppType.smMedium.copyWith(color: c.primaryForeground)),
          ],
        ),
      ),
    );
  }
}
