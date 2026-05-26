import 'dart:ui';

import 'package:flutter/material.dart';

import '../../core/models.dart';
import '../../design/components.dart';
import '../../design/kit_icon.dart';
import '../../design/motion.dart';
import '../../design/theme.dart';
import 'notification_models.dart';

/// One notification: leading visual, headline, optional extras (release card,
/// likers, friend-request buttons), time and an unread dot.
class NotificationRow extends StatelessWidget {
  const NotificationRow({
    super.key,
    required this.item,
    required this.book,
    required this.onOpenBook,
    required this.onRespond,
  });

  final AppNotification item;
  final Book? book;
  final ValueChanged<Book> onOpenBook;
  final VoidCallback onRespond;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: Spacing.md),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _leading(context),
          const SizedBox(width: Spacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _headline(context),
                if (item.subtitle != null) ...[
                  const SizedBox(height: Spacing.xxs),
                  Text.rich(_markdown(item.subtitle!), style: AppType.xs.copyWith(color: c.fg(0.8))),
                ],
                if (item.kind == NotificationKind.release && book != null) ...[
                  const SizedBox(height: Spacing.xxs),
                  _releaseCard(context, book!),
                ],
                if (item.kind == NotificationKind.like) ...[
                  const SizedBox(height: Spacing.xxs),
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: Spacing.xxs),
                    child: _likerStack(context),
                  ),
                ],
                const SizedBox(height: Spacing.xxs),
                Text(item.time, style: AppType.xs.copyWith(color: c.fg(0.6))),
                if (item.kind == NotificationKind.friendRequest) ...[
                  const SizedBox(height: Spacing.xxs),
                  _friendActions(context),
                ],
              ],
            ),
          ),
          AnimatedSwitcher(
            duration: const Duration(milliseconds: 300),
            transitionBuilder: (child, a) => ScaleTransition(
              scale: a,
              child: FadeTransition(opacity: a, child: child),
            ),
            child: item.isUnread
                ? Padding(
                    key: const ValueKey('dot'),
                    padding: const EdgeInsets.only(top: Spacing.xs, left: Spacing.xs),
                    child: Container(
                      width: 8,
                      height: 8,
                      decoration: BoxDecoration(shape: BoxShape.circle, color: c.successBright),
                    ),
                  )
                : const SizedBox.shrink(key: ValueKey('none')),
          ),
        ],
      ),
    );
  }

  /// "Anna → sent you a friend request": actor in medium weight, action muted.
  Widget _headline(BuildContext context) {
    final c = context.colors;
    final style = AppType.base.copyWith(color: c.foreground);
    if (item.actor == null) {
      return Text(item.title, style: style.copyWith(fontWeight: FontWeight.w500));
    }
    return Text.rich(
      TextSpan(
        children: [
          TextSpan(
            text: item.actor,
            style: const TextStyle(fontWeight: FontWeight.w500),
          ),
          TextSpan(
            text: ' → ',
            style: TextStyle(color: c.fg(0.6)),
          ),
          TextSpan(
            text: item.title,
            style: TextStyle(color: c.fg(0.8)),
          ),
        ],
      ),
      style: style,
    );
  }

  /// Inline `**bold**` markup.
  static TextSpan _markdown(String text) {
    final parts = text.split('**');
    return TextSpan(
      children: [
        for (var i = 0; i < parts.length; i++)
          TextSpan(
            text: parts[i],
            style: i.isOdd ? const TextStyle(fontWeight: FontWeight.w700) : null,
          ),
      ],
    );
  }

  // MARK: Leading visual

  Widget _leading(BuildContext context) {
    final c = context.colors;
    switch (item.kind) {
      case NotificationKind.release:
        return Container(
          width: 32,
          height: 32,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: c.isDark ? const Color(0xFFFBCFE8) : const Color(0xFFFCE7F3),
          ),
          child: const Text('\u{1F389}', style: TextStyle(fontSize: 16)),
        );
      case NotificationKind.goal:
        return Container(
          width: 32,
          height: 32,
          padding: const EdgeInsets.all(7),
          decoration: ShapeDecoration(
            color: c.muted,
            shape: RoundedSuperellipseBorder(borderRadius: BorderRadius.circular(Radii.sm)),
          ),
          child: const KitImage('logo-icon', fit: BoxFit.contain),
        );
      case NotificationKind.like:
        return Container(
          width: 32,
          height: 32,
          alignment: Alignment.center,
          decoration: BoxDecoration(shape: BoxShape.circle, color: c.muted),
          child: KitIcon('icon-thumbs-up', size: 16, color: c.foreground),
        );
      case NotificationKind.download:
        return Container(
          width: 32,
          height: 32,
          alignment: Alignment.center,
          decoration: BoxDecoration(shape: BoxShape.circle, color: c.success),
          child: const KitIcon('icon-download', size: 16, color: Colors.white),
        );
      case NotificationKind.friendRequest:
      case NotificationKind.follow:
      case NotificationKind.noteLike:
      case NotificationKind.resume:
        final image = item.avatarImage;
        if (image == null) return const SizedBox(width: 32);
        return ClipOval(child: KitImage(image, width: 32, height: 32));
    }
  }

  Widget _likerStack(BuildContext context) {
    final c = context.colors;
    const names = ['notif-avatar-liker-1', 'notif-avatar-liker-2', 'notif-avatar-liker-3', 'notif-avatar-liker-4'];
    Widget ring(Widget child, {Color? fill}) => Container(
      width: 28,
      height: 28,
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(shape: BoxShape.circle, color: fill),
      foregroundDecoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(color: c.elevated, width: 2),
      ),
      child: child,
    );
    return SizedBox(
      width: 28.0 * 5 - 7 * 4,
      height: 28,
      child: Stack(
        children: [
          for (var i = 0; i < names.length; i++)
            Positioned(left: i * 21.0, child: ring(KitImage(names[i], width: 28, height: 28))),
          Positioned(
            left: 4 * 21.0,
            child: ring(
              Center(
                child: Text('KL', style: AppType.xsMedium.copyWith(fontSize: 11, color: c.foreground)),
              ),
              fill: c.muted,
            ),
          ),
        ],
      ),
    );
  }

  // MARK: Actions

  Widget _releaseCard(BuildContext context, Book book) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: Spacing.xxs),
      child: Pressable(
        onTap: () => onOpenBook(book),
        child: ClipRSuperellipse(
          borderRadius: BorderRadius.circular(Radii.md),
          child: SizedBox(
            height: 183,
            width: double.infinity,
            child: Stack(
              fit: StackFit.expand,
              children: [
                ImageFiltered(
                  imageFilter: ImageFilter.blur(sigmaX: 6, sigmaY: 6, tileMode: TileMode.decal),
                  child: KitImage(book.coverImage, fit: BoxFit.cover),
                ),
                ColoredBox(color: Colors.black.withValues(alpha: 0.35)),
                Padding(
                  padding: const EdgeInsets.only(left: Spacing.lg),
                  child: Row(
                    children: [
                      Container(
                        width: 110,
                        height: 142,
                        clipBehavior: Clip.antiAlias,
                        decoration: ShapeDecoration(
                          shape: RoundedSuperellipseBorder(borderRadius: BorderRadius.circular(Radii.sm)),
                          shadows: [
                            BoxShadow(
                              color: Colors.black.withValues(alpha: 0.4),
                              blurRadius: 16,
                              offset: const Offset(0, 4),
                            ),
                          ],
                        ),
                        child: KitImage(book.coverImage, width: 110, height: 142),
                      ),
                      const SizedBox(width: Spacing.md),
                      Container(
                        width: 36,
                        height: 36,
                        alignment: Alignment.center,
                        decoration: const BoxDecoration(shape: BoxShape.circle, color: Color(0xFFFAFAFA)),
                        child: const KitIcon('icon-play-solid', size: 16, color: Colors.black),
                      ),
                      const SizedBox(width: Spacing.xs),
                      Text('Listen\nNow', style: AppType.baseMedium.copyWith(color: Colors.white)),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _friendActions(BuildContext context) {
    final c = context.colors;
    return Padding(
      padding: const EdgeInsets.only(top: Spacing.xs),
      child: Row(
        children: [
          Pressable(
            onTap: onRespond,
            child: Container(
              height: 36,
              padding: const EdgeInsets.symmetric(horizontal: Spacing.lg),
              alignment: Alignment.center,
              decoration: ShapeDecoration(shape: const StadiumBorder(), color: c.primary),
              child: Text('Accept', style: AppType.baseMedium.copyWith(color: c.primaryForeground)),
            ),
          ),
          const SizedBox(width: Spacing.xs),
          Pressable(
            onTap: onRespond,
            child: Container(
              height: 36,
              padding: const EdgeInsets.symmetric(horizontal: Spacing.md),
              alignment: Alignment.center,
              decoration: ShapeDecoration(
                shape: StadiumBorder(side: BorderSide(color: c.border, width: 1)),
              ),
              child: Text('Decline', style: AppType.baseMedium.copyWith(color: c.fg(0.8))),
            ),
          ),
        ],
      ),
    );
  }
}
