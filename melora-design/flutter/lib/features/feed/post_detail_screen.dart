import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import '../../app/nav.dart';
import '../../design/components.dart';
import '../../design/kit_widgets.dart';
import '../../design/motion.dart';
import '../../design/theme.dart';
import 'feed_components.dart';
import 'feed_models.dart';
import 'new_post_sheet.dart';
import 'public_profile_screen.dart';

/// A post with its comment thread. The compose button adds a comment.
class PostDetailScreen extends StatefulWidget {
  const PostDetailScreen({super.key, required this.post});
  final FeedPost post;

  @override
  State<PostDetailScreen> createState() => _PostDetailScreenState();
}

class _PostDetailScreenState extends State<PostDetailScreen> {
  final _comments = FeedMock.comments();

  Future<void> _compose() async {
    final reply = await showNewPostSheet(context);
    if (reply == null || !mounted) return;
    final text = reply.text.isEmpty ? (reply.attachment != null ? 'Shared an attachment' : '') : feedPlain(reply.text);
    setState(() {
      _comments.add(FeedComment(author: FeedMock.me, text: text, commentCount: 0));
      widget.post.comments += 1;
    });
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final bottom = AppNav.bottomInset(context);
    return Scaffold(
      backgroundColor: c.background,
      appBar: AppBar(
        centerTitle: false,
        titleSpacing: 0,
        title: Text('Post', style: AppType.lgMedium.copyWith(color: c.foreground)),
      ),
      body: Stack(
        children: [
          RefreshIndicator.adaptive(
            onRefresh: () => Future<void>.delayed(const Duration(seconds: 1)),
            child: ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: EdgeInsets.fromLTRB(Spacing.md, Spacing.sm, Spacing.md, 96 + bottom),
              children: [
                Appear(
                  child: FeedPostRow(post: widget.post, isDetail: true, onChanged: () => setState(() {})),
                ),
                const SizedBox(height: Spacing.md + Spacing.xxs),
                const FeedHairline(),
                for (final comment in _comments) ...[
                  const SizedBox(height: Spacing.md + Spacing.xxs),
                  Appear(
                    key: ValueKey(comment.id),
                    delay: Motion.stagger,
                    child: _CommentThread(comment: comment),
                  ),
                ],
              ],
            ),
          ),
          Positioned(
            right: 0,
            bottom: bottom,
            child: FeedComposeButton(onPressed: _compose),
          ),
        ],
      ),
    );
  }
}

// MARK: Comment thread

/// A top-level comment followed by its replies, joined by curved connector lines.
class _CommentThread extends StatefulWidget {
  const _CommentThread({required this.comment});
  final FeedComment comment;

  @override
  State<_CommentThread> createState() => _CommentThreadState();
}

class _CommentThreadState extends State<_CommentThread> {
  final _box = GlobalKey();
  final Map<String, GlobalKey> _replyKeys = {};
  List<double> _ends = const [];

  void _measure() {
    final root = _box.currentContext?.findRenderObject() as RenderBox?;
    if (root == null || !root.hasSize) return;
    final ends = <double>[];
    for (final reply in widget.comment.replies) {
      final box = _replyKeys[reply.id]?.currentContext?.findRenderObject() as RenderBox?;
      if (box == null || !box.hasSize) continue;
      ends.add(box.localToGlobal(Offset.zero, ancestor: root).dy + 16);
    }
    ends.sort();
    if (!listEquals(ends, _ends)) setState(() => _ends = ends);
  }

  @override
  Widget build(BuildContext context) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _measure();
    });
    final replies = widget.comment.replies;
    return Stack(
      key: _box,
      children: [
        Positioned.fill(
          child: CustomPaint(
            painter: _ThreadLines(ends: _ends, color: context.colors.border),
          ),
        ),
        Column(
          children: [
            _CommentRow(comment: widget.comment),
            for (final reply in replies) ...[
              const SizedBox(height: Spacing.md + Spacing.xxs),
              const FeedHairline(),
              const SizedBox(height: Spacing.md + Spacing.xxs),
              Padding(
                key: _replyKeys.putIfAbsent(reply.id, GlobalKey.new),
                padding: const EdgeInsets.only(left: 40),
                child: _CommentRow(comment: reply),
              ),
            ],
            const SizedBox(height: Spacing.md + Spacing.xxs),
            const FeedHairline(),
          ],
        ),
      ],
    );
  }
}

/// Vertical line from the parent avatar with an elbow into each reply avatar.
class _ThreadLines extends CustomPainter {
  _ThreadLines({required this.ends, required this.color});
  final List<double> ends;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    if (ends.isEmpty) return;
    const x = 16.0, radius = 14.0, reach = 36.0;
    final path = Path()
      ..moveTo(x, 36)
      ..lineTo(x, ends.last - radius);
    for (final y in ends) {
      path
        ..moveTo(x, y - radius)
        ..quadraticBezierTo(x, y, x + radius, y)
        ..lineTo(reach, y);
    }
    canvas.drawPath(
      path,
      Paint()
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1,
    );
  }

  @override
  bool shouldRepaint(_ThreadLines old) => !listEquals(old.ends, ends) || old.color != color;
}

class _CommentRow extends StatefulWidget {
  const _CommentRow({required this.comment});
  final FeedComment comment;

  @override
  State<_CommentRow> createState() => _CommentRowState();
}

class _CommentRowState extends State<_CommentRow> {
  FeedComment get comment => widget.comment;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Pressable(
          onTap: () => AppNav.push(context, PublicProfileScreen(user: comment.author)),
          semanticLabel: comment.author.name,
          child: ProfileAvatar(symbol: comment.author.avatarSymbol, image: comment.author.avatarImage, size: 32),
        ),
        const SizedBox(width: Spacing.sm),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ConstrainedBox(
                constraints: const BoxConstraints(minHeight: 20),
                child: Row(
                  children: [
                    Flexible(
                      child: Text(
                        comment.author.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppType.baseMedium.copyWith(color: c.foreground),
                      ),
                    ),
                    if (comment.author.isVerified) ...[
                      const SizedBox(width: Spacing.xxs),
                      const VerifiedBadge(size: 18),
                    ],
                    const Spacer(),
                    Pressable(
                      onTap: () => showFeedUserMenu(context, comment.author),
                      semanticLabel: 'More',
                      child: const FeedEllipsis(),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: Spacing.xs),
              Text(comment.text, style: AppType.sm.copyWith(color: c.fg(0.7))),
              const SizedBox(height: Spacing.xs),
              Row(
                children: [
                  Expanded(
                    child: Align(
                      alignment: Alignment.centerLeft,
                      child: FeedCountLabel(symbol: 'bubble.left', count: comment.commentCount),
                    ),
                  ),
                  Expanded(
                    child: Align(
                      alignment: Alignment.centerLeft,
                      child: FeedCountButton(
                        symbol: 'heart',
                        activeSymbol: 'heart.fill',
                        count: comment.likes,
                        isActive: comment.isLiked,
                        activeColor: c.destructive,
                        bursts: true,
                        label: 'Like',
                        onPressed: () => setState(() {
                          comment.isLiked = !comment.isLiked;
                          comment.likes += comment.isLiked ? 1 : -1;
                        }),
                      ),
                    ),
                  ),
                  Expanded(
                    child: Align(
                      alignment: Alignment.centerLeft,
                      child: FeedCountButton(
                        symbol: 'bookmark',
                        activeSymbol: 'bookmark.fill',
                        count: comment.saves,
                        isActive: comment.isSaved,
                        label: 'Bookmark',
                        onPressed: () => setState(() {
                          comment.isSaved = !comment.isSaved;
                          comment.saves += comment.isSaved ? 1 : -1;
                        }),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }
}
