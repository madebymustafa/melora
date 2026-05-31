import 'package:flutter/material.dart';
import 'package:share_plus/share_plus.dart';

import '../../app/nav.dart';
import '../../app/routes.dart';
import '../../core/models.dart';
import '../../design/components.dart';
import '../../design/glass.dart';
import '../../design/kit_icon.dart';
import '../../design/kit_widgets.dart';
import '../../design/motion.dart';
import '../../design/theme.dart';
import 'profile_components.dart';

/// Shared layout for author and narrator profiles: photo with role tag, name,
/// stat tags, expandable bio, optional author extras and a searchable list of
/// titles.
class PersonProfileScaffold extends StatefulWidget {
  const PersonProfileScaffold({
    super.key,
    required this.name,
    required this.roleLabel,
    required this.avatarSymbol,
    this.avatarImage,
    required this.bio,
    required this.followers,
    required this.books,
    required this.caption,
    this.showsAskAI = false,
    this.releaseNote,
  });

  final String name;
  final String roleLabel;
  final String avatarSymbol;
  final String? avatarImage;
  final String bio;
  final int followers;
  final List<Book> books;
  final String Function(Book) caption;

  /// Author-only extras: the "Ask the Author" pill and an upcoming-release banner.
  final bool showsAskAI;
  final String? releaseNote;

  @override
  State<PersonProfileScaffold> createState() => _PersonProfileScaffoldState();
}

class _PersonProfileScaffoldState extends State<PersonProfileScaffold> {
  String _query = '';
  bool _sortAscending = false;
  final Set<String> _favorites = {};
  bool _isFollowing = false;
  bool _isBioExpanded = false;

  List<Book> get _visibleBooks {
    final q = _query.toLowerCase();
    final filtered = q.isEmpty ? widget.books : widget.books.where((b) => b.title.toLowerCase().contains(q)).toList();
    return _sortAscending ? ([...filtered]..sort((a, b) => a.title.compareTo(b.title))) : filtered;
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Scaffold(
      backgroundColor: c.background,
      appBar: AppBar(
        actions: [
          BarIconButton(
            icon: 'square.and.arrow.up',
            size: 14,
            tooltip: 'Share',
            onPressed: () => SharePlus.instance.share(ShareParams(text: widget.name)),
          ),
          Padding(
            padding: const EdgeInsets.only(right: Spacing.md),
            child: FollowButton(isFollowing: _isFollowing, onChanged: (v) => setState(() => _isFollowing = v)),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.only(bottom: Spacing.xxl + AppNav.bottomInset(context)),
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: Spacing.md),
              child: Column(
                children: [
                  _header(context),
                  const SizedBox(height: Spacing.md),
                  _bio(context),
                  if (widget.showsAskAI) ...[const SizedBox(height: Spacing.md), _askAI(context)],
                  if (widget.releaseNote != null) ...[
                    const SizedBox(height: Spacing.md),
                    _releaseBanner(context, widget.releaseNote!),
                  ],
                ],
              ),
            ),
            const SizedBox(height: Spacing.lg),
            _titles(context),
          ],
        ),
      ),
    );
  }

  // MARK: Sections

  Widget _header(BuildContext context) {
    final c = context.colors;
    final count = widget.books.length;
    return Column(
      children: [
        Appear(
          scale: 0.8,
          offset: 0,
          curve: Motion.pop,
          child: Padding(
            padding: const EdgeInsets.only(bottom: Spacing.xs),
            child: SizedBox(
              width: 96,
              height: 96,
              child: Stack(
                clipBehavior: Clip.none,
                alignment: Alignment.bottomCenter,
                children: [
                  Avatar(image: widget.avatarImage, symbol: widget.avatarSymbol, size: 96),
                  Positioned(
                    bottom: -12,
                    child: Glass(
                      child: Container(
                        height: 24,
                        padding: const EdgeInsets.symmetric(horizontal: Spacing.xs),
                        alignment: Alignment.center,
                        child: Text(widget.roleLabel, style: AppType.xsMedium.copyWith(color: c.foreground)),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        const SizedBox(height: Spacing.sm),
        Appear(
          delay: const Duration(milliseconds: 100),
          child: Column(
            children: [
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Flexible(
                    child: Text(widget.name, style: AppType.xlSemibold.copyWith(color: c.foreground)),
                  ),
                  const SizedBox(width: Spacing.xxs),
                  const PersonVerifiedBadge(),
                ],
              ),
              const SizedBox(height: Spacing.xs),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  ProfileTag(
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(Format.count(widget.followers), style: TextStyle(color: c.fg(0.6))),
                        const SizedBox(width: Spacing.xxs),
                        Text('Followers', style: TextStyle(color: c.foreground)),
                      ],
                    ),
                  ),
                  const SizedBox(width: Spacing.xs),
                  ProfileTag(
                    child: Text(count == 1 ? '1 Title' : '$count Titles', style: TextStyle(color: c.fg(0.6))),
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _bio(BuildContext context) {
    final c = context.colors;
    return Appear(
      delay: const Duration(milliseconds: 200),
      child: SizedBox(
        width: double.infinity,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            AnimatedSize(
              duration: Motion.springDuration,
              curve: Motion.spring,
              alignment: Alignment.topCenter,
              child: Text(
                widget.bio,
                maxLines: _isBioExpanded ? null : 3,
                overflow: _isBioExpanded ? TextOverflow.visible : TextOverflow.ellipsis,
                style: AppType.sm.copyWith(color: c.fg(0.9)),
              ),
            ),
            const SizedBox(height: Spacing.xs),
            Pressable(
              onTap: () => setState(() => _isBioExpanded = !_isBioExpanded),
              child: Text(
                _isBioExpanded ? 'Show less' : 'See more',
                style: AppType.xsMedium.copyWith(color: c.foreground),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _askAI(BuildContext context) {
    final c = context.colors;
    return Appear(
      delay: const Duration(milliseconds: 250),
      child: Pressable(
        onTap: widget.books.isEmpty ? null : () => Routes.askAuthor(context, widget.books.first),
        semanticLabel: 'Ask the Author',
        child: Container(
          height: 40,
          padding: const EdgeInsets.only(left: Spacing.lg - Spacing.xxs, right: Spacing.xs),
          decoration: ShapeDecoration(
            shape: StadiumBorder(side: BorderSide(color: c.border, width: 2)),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text('Ask the Author', style: AppType.smMedium.copyWith(color: c.fg(0.9))),
              const SizedBox(width: Spacing.xs),
              Container(
                height: 24,
                padding: const EdgeInsets.symmetric(horizontal: Spacing.xs),
                decoration: ShapeDecoration(
                  color: hexColor('#4C2A9A'),
                  shape: StadiumBorder(side: BorderSide(color: hexColor('#7C5CE0').withValues(alpha: 0.5), width: 1)),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const KitIcon('icon-sparkles', size: 14, color: Colors.white),
                    const SizedBox(width: Spacing.xxs),
                    Text('AI', style: AppType.xsMedium.copyWith(color: Colors.white)),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _releaseBanner(BuildContext context, String text) {
    final c = context.colors;
    return Appear(
      delay: const Duration(milliseconds: 300),
      child: Container(
        height: 32,
        width: double.infinity,
        padding: const EdgeInsets.only(left: Spacing.md),
        decoration: ShapeDecoration(
          color: c.elevated,
          shape: RoundedSuperellipseBorder(
            borderRadius: BorderRadius.circular(Radii.lg),
            side: BorderSide(color: c.border, width: 0.5),
          ),
        ),
        child: Row(
          children: [
            KitIcon('icon-feather-plus', size: 12, color: c.fg(0.9)),
            const SizedBox(width: Spacing.xs),
            Expanded(
              child: Text(
                text,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppType.xs.copyWith(color: c.fg(0.9)),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _searchRow(BuildContext context) {
    final c = context.colors;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: Spacing.md),
      child: Row(
        children: [
          Expanded(
            child: Container(
              height: 40,
              padding: const EdgeInsets.symmetric(horizontal: Spacing.sm),
              decoration: ShapeDecoration(
                color: c.elevated,
                shape: RoundedSuperellipseBorder(borderRadius: BorderRadius.circular(Radii.xl / 2)),
              ),
              child: Row(
                children: [
                  KitIcon('icon-search', size: 16, color: c.foregroundMuted),
                  const SizedBox(width: Spacing.xs),
                  Expanded(
                    child: TextField(
                      onChanged: (v) => setState(() => _query = v),
                      textInputAction: TextInputAction.search,
                      style: AppType.base.copyWith(color: c.foreground),
                      cursorColor: c.foreground,
                      decoration: InputDecoration(
                        isCollapsed: true,
                        border: InputBorder.none,
                        hintText: 'Search',
                        hintStyle: AppType.base.copyWith(color: c.foregroundMuted),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(width: 10),
          Pressable(
            onTap: () => setState(() => _sortAscending = !_sortAscending),
            semanticLabel: 'Sort',
            child: Padding(
              padding: const EdgeInsets.all(4),
              child: KitIcon('icon-sort', size: 16, color: _sortAscending ? c.foreground : c.fg(0.7)),
            ),
          ),
        ],
      ),
    );
  }

  Widget _titles(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _searchRow(context),
        const SizedBox(height: Spacing.md),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: Spacing.md),
          child: ProfileBookList(
            books: _visibleBooks,
            favorites: _favorites,
            onToggleFavorite: (b) => setState(() {
              if (!_favorites.remove(b.id)) _favorites.add(b.id);
            }),
            caption: widget.caption,
          ),
        ),
      ],
    );
  }
}
