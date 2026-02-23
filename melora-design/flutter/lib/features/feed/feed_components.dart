import 'dart:io';
import 'dart:math' as math;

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
import 'feed_models.dart';
import 'post_detail_screen.dart';
import 'public_profile_screen.dart';

// MARK: Shared pieces

/// Hairline separator with a leading inset.
class FeedHairline extends StatelessWidget {
  const FeedHairline({super.key, this.inset = 44});
  final double inset;

  @override
  Widget build(BuildContext context) => Padding(
    padding: EdgeInsets.only(left: inset),
    child: SizedBox(
      height: 0.5,
      width: double.infinity,
      child: ColoredBox(color: context.colors.border),
    ),
  );
}

/// Horizontal "more" glyph (rotate a quarter turn for the vertical variant).
class FeedEllipsis extends StatelessWidget {
  const FeedEllipsis({super.key, this.size = 14, this.vertical = false, this.color});
  final double size;
  final bool vertical;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final icon = KitIcon('ellipsis', size: size, color: color ?? context.colors.fg(0.7));
    return vertical ? RotatedBox(quarterTurns: 1, child: icon) : icon;
  }
}

/// Mute / Report menu for a person.
Future<void> showFeedUserMenu(BuildContext context, FeedUser user) async {
  final choice = await showAppActionSheet<String>(
    context,
    actions: [
      AppAlertAction('Mute ${user.name}', value: 'mute'),
      const AppAlertAction('Report', value: 'report', destructive: true),
    ],
  );
  if (!context.mounted || choice == null) return;
  showToast(context, choice == 'mute' ? '${user.name} muted' : 'Thanks, we’ll review this post');
}

/// Rounded search field used by the book pickers.
class FeedSearchField extends StatelessWidget {
  const FeedSearchField({
    super.key,
    required this.controller,
    this.focusNode,
    this.color,
    this.bordered = false,
    this.onChanged,
  });
  final TextEditingController controller;
  final FocusNode? focusNode;
  final Color? color;
  final bool bordered;
  final ValueChanged<String>? onChanged;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Container(
      height: 40,
      padding: const EdgeInsets.symmetric(horizontal: Spacing.sm),
      decoration: ShapeDecoration(
        color: color ?? c.elevated,
        shape: RoundedSuperellipseBorder(
          borderRadius: BorderRadius.circular(Radii.md),
          side: bordered ? BorderSide(color: c.border, width: 0.5) : BorderSide.none,
        ),
      ),
      child: Row(
        children: [
          KitIcon('magnifyingglass', size: 16, color: c.foregroundMuted),
          const SizedBox(width: Spacing.xs),
          Expanded(
            child: TextField(
              controller: controller,
              focusNode: focusNode,
              onChanged: onChanged,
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
    );
  }
}

/// Empty search result.
class FeedNoResults extends StatelessWidget {
  const FeedNoResults({super.key, required this.query});
  final String query;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(Spacing.lg),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            KitIcon('magnifyingglass', size: 40, color: c.foregroundMuted),
            const SizedBox(height: Spacing.sm),
            Text(
              'No Results for “$query”',
              textAlign: TextAlign.center,
              style: AppType.xlSemibold.copyWith(color: c.foreground),
            ),
            const SizedBox(height: Spacing.xxs),
            Text(
              'Check the spelling or try a new search.',
              textAlign: TextAlign.center,
              style: AppType.base.copyWith(color: c.foregroundMuted),
            ),
          ],
        ),
      ),
    );
  }
}

/// Round radio indicator used by the book pickers.
class FeedSelectionDot extends StatelessWidget {
  const FeedSelectionDot({super.key, required this.selected});
  final bool selected;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      width: 24,
      height: 24,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: selected ? c.primary : c.background,
        border: Border.all(color: selected ? c.primary : c.border),
      ),
      child: selected ? Center(child: KitIcon('checkmark', size: 14, color: c.primaryForeground)) : null,
    );
  }
}

/// Book row with a selection dot, used by the post and session book pickers.
class FeedBookPickerRow extends StatelessWidget {
  const FeedBookPickerRow({
    super.key,
    required this.book,
    required this.selected,
    required this.onTap,
    this.showsMore = true,
  });
  final Book book;
  final bool selected;
  final VoidCallback onTap;
  final bool showsMore;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Semantics(
      selected: selected,
      child: Pressable(
        onTap: () {
          HapticFeedback.selectionClick();
          onTap();
        },
        scale: 0.98,
        child: Row(
          children: [
            FeedSelectionDot(selected: selected),
            const SizedBox(width: Spacing.md),
            BookCover.book(book, width: 64),
            const SizedBox(width: Spacing.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          book.title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(fontSize: 12, fontWeight: FontWeight.w500, color: c.foreground),
                        ),
                      ),
                      if (showsMore) const FeedEllipsis(size: 12, vertical: true),
                    ],
                  ),
                  const SizedBox(height: Spacing.xxs),
                  Text(
                    AppServices.repo.author(book.authorId)?.name ?? '',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppType.xs.copyWith(color: c.fg(0.7)),
                  ),
                  const SizedBox(height: Spacing.xxs),
                  FeedBookStatus(book: book),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// MARK: Compose button

/// Round primary button that opens the post composer.
class FeedComposeButton extends StatelessWidget {
  const FeedComposeButton({super.key, required this.onPressed});
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Padding(
      padding: const EdgeInsets.only(right: Spacing.md, bottom: Spacing.md),
      child: Appear(
        delay: const Duration(milliseconds: 400),
        scale: 0.5,
        child: Pressable(
          onTap: onPressed,
          semanticLabel: 'New post',
          child: Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(shape: BoxShape.circle, color: c.primary),
            child: Center(child: KitIcon('icon-feather-plus', size: 16, color: c.primaryForeground)),
          ),
        ),
      ),
    );
  }
}

// MARK: Count button

const _countStyle = TextStyle(fontSize: 11, fontWeight: FontWeight.w500, fontFeatures: [FontFeature.tabularFigures()]);

class _AnimatedCount extends StatelessWidget {
  const _AnimatedCount(this.count, this.color);
  final int count;
  final Color color;

  @override
  Widget build(BuildContext context) => AnimatedSwitcher(
    duration: const Duration(milliseconds: 250),
    transitionBuilder: (child, animation) => FadeTransition(
      opacity: animation,
      child: SlideTransition(
        position: Tween(begin: const Offset(0, 0.4), end: Offset.zero).animate(animation),
        child: child,
      ),
    ),
    child: Text(
      '$count',
      key: ValueKey(count),
      style: _countStyle.copyWith(color: color),
    ),
  );
}

/// Icon + count action (like, save) with an optional heart burst.
class FeedCountButton extends StatefulWidget {
  const FeedCountButton({
    super.key,
    required this.symbol,
    this.activeSymbol,
    required this.count,
    this.isActive = false,
    this.activeColor,
    this.bursts = false,
    required this.onPressed,
    this.label,
  });
  final String symbol;
  final String? activeSymbol;
  final int count;
  final bool isActive;
  final Color? activeColor;
  final bool bursts;
  final VoidCallback onPressed;
  final String? label;

  @override
  State<FeedCountButton> createState() => _FeedCountButtonState();
}

class _FeedCountButtonState extends State<FeedCountButton> with SingleTickerProviderStateMixin {
  late final AnimationController _burst = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 550),
    value: 1,
  );

  @override
  void dispose() {
    _burst.dispose();
    super.dispose();
  }

  void _tap() {
    final wasActive = widget.isActive;
    widget.onPressed();
    HapticFeedback.lightImpact();
    if (widget.bursts && !wasActive && !Motion.reduced(context)) _burst.forward(from: 0);
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final active = widget.isActive;
    final iconColor = active ? (widget.activeColor ?? c.foreground) : c.fg(0.6);
    return Pressable(
      onTap: _tap,
      semanticLabel: widget.label,
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 24),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Stack(
              clipBehavior: Clip.none,
              alignment: Alignment.center,
              children: [
                KitIcon(active ? (widget.activeSymbol ?? widget.symbol) : widget.symbol, size: 16, color: iconColor),
                if (widget.bursts)
                  IgnorePointer(
                    child: AnimatedBuilder(
                      animation: _burst,
                      builder: (context, _) {
                        final b = Curves.easeOut.transform(_burst.value);
                        if (b >= 1) return const SizedBox.shrink();
                        return SizedBox.square(
                          dimension: 16,
                          child: Stack(
                            clipBehavior: Clip.none,
                            children: [
                              for (var i = 0; i < 7; i++)
                                Positioned(
                                  left: 6 + math.cos(i / 7 * 2 * math.pi) * 18 * b,
                                  top: 6 + math.sin(i / 7 * 2 * math.pi) * 18 * b,
                                  child: Opacity(
                                    opacity: (1 - b).clamp(0, 1),
                                    child: Transform.scale(
                                      scale: 1 - b * 0.5,
                                      child: Container(
                                        width: 4,
                                        height: 4,
                                        decoration: BoxDecoration(shape: BoxShape.circle, color: c.destructive),
                                      ),
                                    ),
                                  ),
                                ),
                            ],
                          ),
                        );
                      },
                    ),
                  ),
              ],
            ),
            const SizedBox(width: Spacing.xxs),
            _AnimatedCount(widget.count, c.fg(0.6)),
          ],
        ),
      ),
    );
  }
}

/// Icon + count pair for the comment action.
class FeedCountLabel extends StatelessWidget {
  const FeedCountLabel({super.key, required this.symbol, required this.count});
  final String symbol;
  final int count;

  @override
  Widget build(BuildContext context) {
    final color = context.colors.fg(0.6);
    return ConstrainedBox(
      constraints: const BoxConstraints(minHeight: 24),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          KitIcon(symbol, size: 16, color: color),
          const SizedBox(width: Spacing.xxs),
          _AnimatedCount(count, color),
        ],
      ),
    );
  }
}

// MARK: Post row

/// One post in the timeline: avatar, header, text, attachment and actions.
/// Long-press opens the post's context actions.
class FeedPostRow extends StatefulWidget {
  const FeedPostRow({super.key, required this.post, this.isDetail = false, this.avatarSize = 32, this.onChanged});
  final FeedPost post;
  final bool isDetail;
  final double avatarSize;

  /// Called after the post's like / save state changes.
  final VoidCallback? onChanged;

  @override
  State<FeedPostRow> createState() => _FeedPostRowState();
}

class _FeedPostRowState extends State<FeedPostRow> {
  FeedPost get post => widget.post;

  void _update(VoidCallback change) {
    setState(change);
    widget.onChanged?.call();
  }

  void _toggleLike() => _update(() {
    post.isLiked = !post.isLiked;
    post.likes += post.isLiked ? 1 : -1;
  });

  void _toggleSave() => _update(() {
    post.isSaved = !post.isSaved;
    post.saves += post.isSaved ? 1 : -1;
  });

  void _share() => SharePlus.instance.share(ShareParams(text: post.shareText));

  Future<void> _openDetail() async {
    await AppNav.push(context, PostDetailScreen(post: post));
    if (mounted) _update(() {});
  }

  void _openProfile() => AppNav.push(context, PublicProfileScreen(user: post.author));

  Future<void> _contextMenu() async {
    HapticFeedback.mediumImpact();
    final choice = await showAppActionSheet<String>(
      context,
      actions: [
        const AppAlertAction('Share', value: 'share'),
        const AppAlertAction('Copy text', value: 'copy'),
        AppAlertAction(post.isSaved ? 'Remove bookmark' : 'Bookmark', value: 'save'),
        const AppAlertAction('Report', value: 'report', destructive: true),
      ],
    );
    if (!mounted) return;
    switch (choice) {
      case 'share':
        _share();
      case 'copy':
        await Clipboard.setData(ClipboardData(text: feedPlain(post.text)));
        if (mounted) showToast(context, 'Copied');
      case 'save':
        _toggleSave();
      case 'report':
        showToast(context, 'Thanks, we’ll review this post');
    }
  }

  @override
  Widget build(BuildContext context) {
    final avatar = Pressable(
      onTap: _openProfile,
      semanticLabel: post.author.name,
      child: ProfileAvatar(
        symbol: post.author.avatarSymbol,
        image: post.author.avatarImage,
        size: widget.isDetail ? 28 : widget.avatarSize,
      ),
    );
    final content = _content(context);
    return GestureDetector(
      onLongPress: _contextMenu,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          avatar,
          const SizedBox(width: Spacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _header(context),
                const SizedBox(height: Spacing.xs),
                widget.isDetail ? content : Pressable(onTap: _openDetail, scale: 0.98, child: content),
                const SizedBox(height: Spacing.sm),
                _actions(context),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _header(BuildContext context) {
    final c = context.colors;
    return ConstrainedBox(
      constraints: const BoxConstraints(minHeight: 16),
      child: Row(
        children: [
          Flexible(
            child: Text(
              post.author.name,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppType.smMedium.copyWith(color: c.fg(0.7)),
            ),
          ),
          if (post.author.showsBadgeOnPosts && !widget.isDetail) ...[
            const SizedBox(width: Spacing.xxs),
            const VerifiedBadge(size: 18),
          ],
          const Spacer(),
          const SizedBox(width: Spacing.xs),
          Text(post.dateText, style: AppType.xs.copyWith(color: c.fg(0.7))),
          const SizedBox(width: Spacing.xs),
          Pressable(
            onTap: () => showFeedUserMenu(context, post.author),
            semanticLabel: 'More',
            child: const FeedEllipsis(),
          ),
        ],
      ),
    );
  }

  Widget _content(BuildContext context) {
    final c = context.colors;
    final style = AppType.base.copyWith(
      color: c.fg(0.7),
      fontWeight: post.isBold ? FontWeight.w600 : null,
      fontStyle: post.isItalic ? FontStyle.italic : null,
      decoration: post.isUnderlined ? TextDecoration.underline : null,
      decorationColor: c.fg(0.7),
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (post.text.isNotEmpty)
          SizedBox(
            width: double.infinity,
            child: Text.rich(
              TextSpan(
                children: feedStyledSpans(post.text, highlight: c.foreground, hashtag: c.info),
              ),
              style: style,
            ),
          ),
        if (post.attachment != null)
          Padding(
            padding: EdgeInsets.only(top: post.text.isEmpty ? 0 : Spacing.xs * 2),
            child: FeedAttachmentView(attachment: post.attachment!),
          ),
        if (post.location != null) ...[
          const SizedBox(height: Spacing.xs),
          Row(
            children: [
              KitIcon('icon-map-pin', size: 12, color: c.fg(0.7)),
              const SizedBox(width: Spacing.xxs),
              Text(post.location!, style: AppType.xs.copyWith(color: c.fg(0.7))),
            ],
          ),
        ],
      ],
    );
  }

  Widget _actions(BuildContext context) {
    final c = context.colors;
    return Row(
      children: [
        Expanded(
          child: Align(
            alignment: Alignment.centerLeft,
            child: Pressable(
              onTap: widget.isDetail ? null : _openDetail,
              semanticLabel: 'Comments',
              child: FeedCountLabel(symbol: 'bubble.left', count: post.comments),
            ),
          ),
        ),
        Expanded(
          child: Align(
            alignment: Alignment.centerLeft,
            child: FeedCountButton(
              symbol: 'heart',
              activeSymbol: 'heart.fill',
              count: post.likes,
              isActive: post.isLiked,
              activeColor: c.destructive,
              bursts: true,
              label: 'Like',
              onPressed: _toggleLike,
            ),
          ),
        ),
        Expanded(
          child: Align(
            alignment: Alignment.centerLeft,
            child: FeedCountButton(
              symbol: 'bookmark',
              activeSymbol: 'bookmark.fill',
              count: post.saves,
              isActive: post.isSaved,
              label: 'Bookmark',
              onPressed: _toggleSave,
            ),
          ),
        ),
        Pressable(
          onTap: _share,
          semanticLabel: 'Share',
          child: SizedBox(
            height: 24,
            child: Center(child: KitIcon('square.and.arrow.up', size: 16, color: c.fg(0.6))),
          ),
        ),
      ],
    );
  }
}

// MARK: Attachments

class FeedAttachmentView extends StatelessWidget {
  const FeedAttachmentView({super.key, required this.attachment});
  final FeedAttachment attachment;

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(Radii.md);
    return switch (attachment) {
      FeedBookAttachment(:final bookId) => FeedBookCard(bookId: bookId),
      FeedBadgeAttachment(:final title, :final image) => _FeedBadgeCard(title: title, image: image),
      FeedPhotoAttachment(:final image) => Align(
        alignment: Alignment.centerLeft,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 293),
          child: AspectRatio(
            aspectRatio: 293 / 339,
            child: ClipRSuperellipse(borderRadius: radius, child: KitImage(image)),
          ),
        ),
      ),
      FeedFileAttachment(:final path) => ClipRSuperellipse(
        borderRadius: radius,
        child: SizedBox(
          width: double.infinity,
          height: 280,
          child: Image.file(File(path), fit: BoxFit.cover),
        ),
      ),
    };
  }
}

class _FeedBadgeCard extends StatelessWidget {
  const _FeedBadgeCard({required this.title, required this.image});
  final String title;
  final String image;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(Spacing.xs),
      decoration: ShapeDecoration(
        color: c.card,
        shape: RoundedSuperellipseBorder(borderRadius: BorderRadius.circular(Radii.md)),
      ),
      child: Row(
        children: [
          KitImage(image, width: 72, height: 72, fit: BoxFit.contain),
          const SizedBox(width: Spacing.xs),
          Expanded(
            child: Text(
              '“Achieved the $title milestone for staying up late with a book.”',
              style: AppType.sm.copyWith(color: c.fg(0.7)),
            ),
          ),
        ],
      ),
    );
  }
}

/// Compact card for a book attached to a post or composer.
class FeedBookCard extends StatelessWidget {
  const FeedBookCard({super.key, required this.bookId, this.onRemove});
  final String bookId;
  final VoidCallback? onRemove;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final book = AppServices.repo.book(bookId);
    if (book == null) return const SizedBox.shrink();
    return Container(
      padding: const EdgeInsets.all(Spacing.xs),
      decoration: ShapeDecoration(
        color: c.cardInner,
        shape: RoundedSuperellipseBorder(borderRadius: BorderRadius.circular(Radii.md)),
      ),
      child: Row(
        children: [
          BookCover.book(book, width: 56),
          const SizedBox(width: Spacing.sm),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  book.title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(fontSize: 12, fontWeight: FontWeight.w500, color: c.foreground),
                ),
                const SizedBox(height: 2),
                Text(
                  AppServices.repo.author(book.authorId)?.name ?? '',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppType.xs.copyWith(color: c.fg(0.7)),
                ),
                const SizedBox(height: 2),
                FeedBookStatus(book: book),
              ],
            ),
          ),
          if (onRemove != null)
            Pressable(
              onTap: onRemove,
              semanticLabel: 'Remove book',
              child: SizedBox.square(
                dimension: 28,
                child: Center(child: KitIcon('xmark', size: 12, color: c.foregroundMuted)),
              ),
            ),
        ],
      ),
    );
  }
}

/// "Finished" or "Xh Ym left" label for a book, based on the user's progress.
class FeedBookStatus extends StatelessWidget {
  const FeedBookStatus({super.key, required this.book});
  final Book book;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final listened = AppServices.repo.user?.progress[book.id] ?? 0;
    const style = TextStyle(fontSize: 11, fontWeight: FontWeight.w500);
    if (listened >= book.durationSeconds) {
      final green = hexColor('#059669');
      return Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          KitIcon('checkmark', size: 12, color: green),
          const SizedBox(width: Spacing.xxs),
          Text('Finished', style: style.copyWith(color: green)),
        ],
      );
    }
    if (listened > 0) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          ExploreProgressBar(fraction: listened / book.durationSeconds),
          const SizedBox(height: Spacing.xxs),
          Text('${Format.short(book.durationSeconds - listened)} left', style: style.copyWith(color: c.fg(0.6))),
        ],
      );
    }
    return Text(Format.short(book.durationSeconds), style: style.copyWith(color: c.fg(0.6)));
  }
}
