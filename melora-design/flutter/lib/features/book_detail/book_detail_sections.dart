import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:share_plus/share_plus.dart';

import '../../app/routes.dart';
import '../../core/models.dart';
import '../../core/services.dart';
import '../../design/components.dart';
import '../../design/kit_icon.dart';
import '../../design/kit_widgets.dart';
import '../../design/motion.dart';
import '../../design/theme.dart';
import '../ai_chat/ai_chat_models.dart';

/// Section title with a trailing chevron: "Rating & reviews  ›".
class BookSectionTitle extends StatelessWidget {
  const BookSectionTitle({super.key, required this.title, required this.onTap, this.badge});
  final String title;
  final VoidCallback onTap;
  final Widget? badge;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Pressable(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: Spacing.md),
        child: Row(
          children: [
            ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 28),
              child: Center(
                widthFactor: 1,
                child: Text(title, style: AppType.xlSemibold.copyWith(color: c.foreground)),
              ),
            ),
            if (badge != null) ...[const SizedBox(width: Spacing.xs), badge!],
            const Spacer(),
            const SizedBox(width: Spacing.xs),
            KitIcon('chevron.right', size: 20, color: c.foreground),
          ],
        ),
      ),
    );
  }
}

/// "Chat with Characters" teaser: avatar row and a call to action.
class BookCharactersSection extends StatelessWidget {
  const BookCharactersSection({super.key, required this.book});
  final Book book;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final dark = c.isDark;
    final personas = AIPersonaCatalog.characters(book).take(6).toList();
    final badgeFg = dark ? Colors.white : const Color(0xFF4C1D95);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        BookSectionTitle(
          title: 'Chat with Characters',
          onTap: () => Routes.characters(context, book),
          badge: Container(
            padding: const EdgeInsets.symmetric(horizontal: Spacing.xs, vertical: Spacing.xxs),
            decoration: ShapeDecoration(
              color: dark ? const Color(0xFF5B3FD0) : const Color(0xFFEDE9FE),
              shape: StadiumBorder(
                side: BorderSide(color: dark ? const Color(0xFF7B61E8) : const Color(0xFFDDD6FE), width: 1),
              ),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                KitIcon('icon-sparkles', size: 14, color: badgeFg),
                const SizedBox(width: Spacing.xxs),
                Text('AI', style: AppType.xsMedium.copyWith(color: badgeFg)),
              ],
            ),
          ),
        ),
        const SizedBox(height: Spacing.md),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.symmetric(horizontal: Spacing.md),
          child: Row(
            children: [
              for (var i = 0; i < personas.length; i++) ...[
                if (i > 0) const SizedBox(width: Spacing.md),
                _avatar(context, personas[i]),
              ],
            ],
          ),
        ),
        const SizedBox(height: Spacing.md + Spacing.md),
        SizedBox(
          width: double.infinity,
          child: Column(
            children: [
              Pressable(
                onTap: () => Routes.characters(context, book),
                child: Container(
                  height: 40,
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  decoration: ShapeDecoration(shape: const StadiumBorder(), color: c.primary),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      KitIcon('icon-messages-square', size: 14, color: c.primaryForeground),
                      const SizedBox(width: Spacing.xs),
                      Text('Talk to a Character', style: AppType.smMedium.copyWith(color: c.primaryForeground)),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: Spacing.xs),
              Text(
                'Chat with iconic characters, brought to life by AI.',
                style: AppType.xsMedium.copyWith(fontSize: 11, color: c.fg(0.7)),
              ),
            ],
          ),
        ),
      ],
    );
  }

  /// Each avatar opens that character's chat.
  Widget _avatar(BuildContext context, AIPersona persona) {
    final c = context.colors;
    return Pressable(
      onTap: () => Routes.characterChat(context, book, persona),
      semanticLabel: 'Chat with ${persona.name}',
      child: Container(
        width: 64,
        height: 64,
        clipBehavior: Clip.antiAlias,
        decoration: const BoxDecoration(shape: BoxShape.circle),
        foregroundDecoration: BoxDecoration(
          shape: BoxShape.circle,
          border: Border.all(color: c.background, width: 2),
        ),
        child: KitImage(persona.avatarImage ?? AIPersona.portrait(book.id, 0), width: 64, height: 64),
      ),
    );
  }
}

/// Review card with comment, like, bookmark and share actions.
class BookReviewCard extends StatelessWidget {
  const BookReviewCard({
    super.key,
    required this.book,
    required this.review,
    required this.liked,
    required this.saved,
    required this.onLike,
    required this.onSave,
  });

  final Book book;
  final Review review;
  final bool liked;
  final bool saved;
  final VoidCallback onLike;
  final VoidCallback onSave;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Container(
      width: 330,
      padding: const EdgeInsets.all(Spacing.md),
      decoration: ShapeDecoration(
        color: c.card,
        shape: RoundedSuperellipseBorder(borderRadius: BorderRadius.circular(Radii.md)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              ReviewAvatar(name: review.userName, size: 32),
              const SizedBox(width: Spacing.sm),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        for (var i = 0; i < review.rating; i++) ...[
                          if (i > 0) const SizedBox(width: 2),
                          KitIcon('star.fill', size: 12, color: c.foreground),
                        ],
                      ],
                    ),
                    const SizedBox(height: 2),
                    Row(
                      children: [
                        Flexible(
                          child: Text(
                            review.userName,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: AppType.baseMedium.copyWith(color: c.foreground),
                          ),
                        ),
                        const SizedBox(width: Spacing.xxs),
                        SizedBox.square(
                          dimension: 18,
                          child: Stack(
                            children: [
                              KitIcon('icon-badge-check', size: 18, color: c.foreground),
                              KitIcon('icon-badge-check-mark', size: 18, color: c.primaryForeground),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: Spacing.xxs),
          Padding(
            padding: const EdgeInsets.only(left: 36),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.only(top: Spacing.xs, left: Spacing.xs),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(review.text, style: AppType.sm.copyWith(color: c.fg(0.8))),
                      if (review.tags.isNotEmpty) ...[
                        const SizedBox(height: 16),
                        Text(
                          review.tags.map((t) => '#$t').join(' '),
                          style: AppType.smMedium.copyWith(color: c.fg(0.8)),
                        ),
                      ],
                    ],
                  ),
                ),
                const SizedBox(height: Spacing.md),
                Padding(
                  padding: const EdgeInsets.only(left: Spacing.xs),
                  child: Row(
                    children: [
                      Expanded(
                        child: _ReviewAction(
                          icon: 'icon-message-circle',
                          count: review.comments,
                          onTap: () => Routes.reviews(context, book),
                        ),
                      ),
                      Expanded(
                        child: _ReviewAction(
                          icon: liked ? 'icon-heart-filled' : 'icon-heart-small',
                          count: review.likes + (liked ? 1 : 0),
                          tint: liked ? c.destructive : null,
                          onTap: () {
                            HapticFeedback.lightImpact();
                            onLike();
                          },
                        ),
                      ),
                      Expanded(
                        child: _ReviewAction(
                          icon: saved ? 'icon-bookmark-filled' : 'icon-bookmark-small',
                          count: review.likes ~/ 6 + (saved ? 1 : 0),
                          onTap: onSave,
                        ),
                      ),
                      Pressable(
                        semanticLabel: 'Share review',
                        onTap: () => SharePlus.instance.share(
                          ShareParams(text: '“${review.text}” — ${review.userName} on ${book.title}'),
                        ),
                        child: KitIcon('icon-share-small', size: 16, color: c.fg(0.6)),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ReviewAction extends StatelessWidget {
  const _ReviewAction({required this.icon, required this.count, required this.onTap, this.tint});
  final String icon;
  final int count;
  final VoidCallback onTap;
  final Color? tint;

  @override
  Widget build(BuildContext context) {
    final color = tint ?? context.colors.fg(0.6);
    return Align(
      alignment: Alignment.centerLeft,
      child: Pressable(
        onTap: onTap,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            AnimatedSwitcher(
              duration: const Duration(milliseconds: 200),
              transitionBuilder: (child, a) => ScaleTransition(scale: a, child: child),
              child: KitIcon(icon, key: ValueKey(icon), size: 16, color: color),
            ),
            const SizedBox(width: Spacing.xxs),
            AnimatedSwitcher(
              duration: const Duration(milliseconds: 200),
              transitionBuilder: (child, a) => FadeTransition(
                opacity: a,
                child: SlideTransition(
                  position: Tween(begin: const Offset(0, 0.4), end: Offset.zero).animate(a),
                  child: child,
                ),
              ),
              child: Text(
                '$count',
                key: ValueKey(count),
                style: AppType.xsMedium.copyWith(
                  fontSize: 11,
                  color: color,
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// "You May Also Like" shelf.
class BookSimilarSection extends StatelessWidget {
  const BookSimilarSection({super.key, required this.book});
  final Book book;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final repo = AppServices.repo;
    final others = repo.books.where((b) => b.id != book.id).toList();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        BookSectionTitle(
          title: 'You May Also Like',
          onTap: () => Routes.bookList(context, 'You May Also Like', [for (final b in others) b.id]),
        ),
        const SizedBox(height: Spacing.sm),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.symmetric(horizontal: Spacing.md),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              for (var i = 0; i < others.length; i++) ...[
                if (i > 0) const SizedBox(width: Spacing.md),
                Pressable(
                  onTap: () => Routes.book(context, others[i]),
                  child: SizedBox(
                    width: 158,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        BookCover.book(others[i], width: 158),
                        const SizedBox(height: Spacing.xs),
                        Text(
                          others[i].title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppType.smMedium.copyWith(color: c.foreground),
                        ),
                        const SizedBox(height: Spacing.xxs),
                        Text(
                          repo.author(others[i].authorId)?.name ?? '',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppType.xs.copyWith(color: c.fg(0.6)),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }
}
