import 'package:flutter/material.dart';

import '../../app/nav.dart';
import '../../app/routes.dart';
import '../../design/components.dart';
import '../../design/motion.dart';
import '../../design/theme.dart';
import 'feed_components.dart';
import 'feed_models.dart';
import 'new_post_sheet.dart';

/// Feed tab root: a timeline of posts with a floating compose button.
class FeedScreen extends StatefulWidget {
  /// [startEmpty] shows the empty state first; pull to refresh loads posts.
  const FeedScreen({super.key, this.startEmpty = false});
  final bool startEmpty;

  @override
  State<FeedScreen> createState() => _FeedScreenState();
}

class _FeedScreenState extends State<FeedScreen> {
  late List<FeedPost> _posts = widget.startEmpty ? [] : FeedMock.posts();

  Future<void> _refresh() async {
    await Future<void>.delayed(const Duration(seconds: 1));
    if (mounted && _posts.isEmpty) setState(() => _posts = FeedMock.posts());
  }

  Future<void> _compose() async {
    final post = await showNewPostSheet(context);
    if (post != null && mounted) setState(() => _posts.insert(0, post));
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final bottom = AppNav.bottomInset(context);
    return Scaffold(
      backgroundColor: c.background,
      appBar: AppBar(
        centerTitle: false,
        scrolledUnderElevation: 0,
        title: Text('Feed', style: AppType.xlSemibold.copyWith(color: c.foreground)),
        actions: [
          BarIconButton(icon: 'envelope', tooltip: 'Messages', onPressed: () => Routes.messages(context)),
          Stack(
            alignment: Alignment.center,
            children: [
              BarIconButton(icon: 'bell', tooltip: 'Notifications', onPressed: () => Routes.notifications(context)),
              Positioned(
                top: 12,
                right: 12,
                child: IgnorePointer(
                  child: Container(
                    width: 4,
                    height: 4,
                    decoration: BoxDecoration(shape: BoxShape.circle, color: c.destructive),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(width: Spacing.xxs),
        ],
      ),
      body: Stack(
        children: [
          RefreshIndicator.adaptive(onRefresh: _refresh, child: _posts.isEmpty ? _empty(context) : _list(bottom)),
          Positioned(
            right: 0,
            bottom: bottom,
            child: FeedComposeButton(onPressed: _compose),
          ),
        ],
      ),
    );
  }

  Widget _list(double bottom) => ListView.builder(
    physics: const AlwaysScrollableScrollPhysics(),
    padding: EdgeInsets.fromLTRB(Spacing.md, Spacing.sm, Spacing.md, 96 + bottom),
    itemCount: _posts.length,
    itemBuilder: (context, index) {
      final post = _posts[index];
      return Appear(
        key: ValueKey(post.id),
        delay: Motion.stagger * (index < 5 ? index : 5),
        scale: 0.96,
        child: Column(
          children: [
            FeedPostRow(post: post),
            if (index < _posts.length - 1) ...[
              const SizedBox(height: Spacing.md + Spacing.xxs),
              const FeedHairline(inset: 48),
              const SizedBox(height: Spacing.md + Spacing.xxs),
            ],
          ],
        ),
      );
    },
  );

  Widget _empty(BuildContext context) {
    final c = context.colors;
    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(Spacing.lg, 160, Spacing.lg, 0),
      children: [
        Appear(
          child: Text(
            'Nothing here yet',
            textAlign: TextAlign.center,
            style: AppType.lgMedium.copyWith(color: c.foreground),
          ),
        ),
        const SizedBox(height: Spacing.xs),
        Appear(
          delay: Motion.stagger,
          child: Text(
            'Pull down to see what readers are saying.',
            textAlign: TextAlign.center,
            style: AppType.base.copyWith(color: c.foregroundMuted),
          ),
        ),
      ],
    );
  }
}
