import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import 'theme.dart';

/// Draws an icon from the kit's Figma icon set (`assets/icons/*.svg`, synced
/// from `shared/icons`). Accepts a kit name (`'icon-share'`, `'lucide-gift'`)
/// or a symbol name shared with the other platforms (`'square.and.arrow.up'`).
/// Symbols the kit has no glyph for fall back to Cupertino icons on iOS and
/// Material Symbols on Android.
///
/// ```dart
/// KitIcon('square.and.arrow.up', size: 20)
/// ```
class KitIcon extends StatelessWidget {
  const KitIcon(this.name, {super.key, this.size = 20, this.color});

  final String name;
  final double size;
  final Color? color;

  /// Kit asset for a symbol, if the kit has one.
  static String? assetFor(String name) {
    if (name.startsWith('icon-') ||
        name.startsWith('lucide-') ||
        name.startsWith('onb-') ||
        name.startsWith('wrapped-')) {
      return name;
    }
    return _map[name];
  }

  static const _map = <String, String>{
    'house': 'icon-home',
    'house.fill': 'icon-home-fill',
    'square.stack': 'icon-feed',
    'books.vertical': 'icon-bookshelf',
    'person.crop.circle': 'icon-account',
    'magnifyingglass': 'icon-search',
    'clock': 'icon-clock',
    'globe': 'icon-globe',
    'calendar': 'icon-calendar',
    'mic': 'icon-microphone',
    'chevron.left': 'icon-back',
    'chevron.right': 'icon-chevron-right',
    'chevron.down': 'icon-chevron-down',
    'square.and.arrow.up': 'icon-share',
    'ellipsis': 'icon-more',
    'play.fill': 'icon-play-solid',
    'pause.fill': 'icon-pause-solid',
    'gobackward.15': 'icon-skip-back-15',
    'goforward.15': 'icon-skip-forward-15',
    'arrow.down.circle': 'icon-download',
    'bookmark': 'icon-bookmark',
    'bookmark.fill': 'icon-bookmark-filled',
    'list.bullet': 'icon-list',
    'moon': 'icon-moon',
    'gift': 'icon-gift',
    'heart': 'icon-heart',
    'heart.fill': 'icon-heart-filled',
    'star': 'icon-star',
    'star.fill': 'icon-star-filled',
    'bell': 'icon-bell',
    'envelope': 'icon-mail',
    'gearshape': 'icon-settings',
    'xmark': 'icon-close',
    'plus': 'icon-plus',
    'slider.horizontal.3': 'icon-filter',
    'arrow.up.arrow.down': 'icon-sort',
    'headphones': 'icon-headphones',
    'book': 'icon-book',
    'bubble.left': 'icon-chat',
    'sparkles': 'icon-sparkles',
    'checkmark': 'icon-check',
    'camera': 'icon-camera',
    'photo': 'icon-image',
    'square.and.pencil': 'icon-square-pen',
    'paperplane': 'lucide-send',
    'airplayaudio': 'icon-cast',
    'person.2': 'icon-users',
    'hand.thumbsup': 'icon-thumbs-up',
    'mappin': 'icon-map-pin',
    'arrow.counterclockwise': 'icon-rotate-ccw',
    'arrow.clockwise': 'icon-rotate-cw',
    'eye.slash': 'icon-eye-off',
    'ellipsis.vertical': 'icon-ellipsis-vertical',
  };

  static const _material = <String, IconData>{
    'apple.logo': Icons.apple,
    'arrow.uturn.backward.circle': Icons.undo_rounded,
    'bell.slash': Icons.notifications_off_outlined,
    'bird.fill': Icons.flutter_dash,
    'book.closed': Icons.book_outlined,
    'book.fill': Icons.menu_book_rounded,
    'books.vertical.fill': Icons.library_books_rounded,
    'bubble.left.and.bubble.right': Icons.forum_outlined,
    'checkmark.circle': Icons.check_circle_outline,
    'checkmark.circle.fill': Icons.check_circle_rounded,
    'checkmark.seal.fill': Icons.verified_rounded,
    'doc.on.doc': Icons.copy_rounded,
    'eye': Icons.visibility_outlined,
    'figure.wave': Icons.emoji_people_rounded,
    'flag': Icons.flag_outlined,
    'leaf.fill': Icons.eco_rounded,
    'link': Icons.link_rounded,
    'moon.stars.fill': Icons.nightlight_round,
    'note.text': Icons.sticky_note_2_outlined,
    'person.badge.minus': Icons.person_remove_outlined,
    'person.crop.circle.fill': Icons.account_circle_rounded,
    'person.fill': Icons.person_rounded,
    'rectangle.portrait.and.arrow.right': Icons.logout_rounded,
    'speaker.slash': Icons.volume_off_outlined,
    'square.grid.2x2.fill': Icons.grid_view_rounded,
    'star.bubble': Icons.reviews_outlined,
    'sun.max.fill': Icons.wb_sunny_rounded,
    'trash': Icons.delete_outline_rounded,
    'lock': Icons.lock_outline_rounded,
    'lock.fill': Icons.lock_rounded,
    'crown.fill': Icons.workspace_premium_rounded,
    'flame.fill': Icons.local_fire_department_rounded,
    'trophy.fill': Icons.emoji_events_rounded,
    'waveform': Icons.graphic_eq_rounded,
    'speaker.wave.2.fill': Icons.volume_up_rounded,
    'backward.end.fill': Icons.skip_previous_rounded,
    'forward.end.fill': Icons.skip_next_rounded,
    'stop.fill': Icons.stop_rounded,
    'info.circle': Icons.info_outline_rounded,
    'exclamationmark.triangle': Icons.warning_amber_rounded,
    'minus': Icons.remove_rounded,
    'arrow.up': Icons.arrow_upward_rounded,
    'arrow.down': Icons.arrow_downward_rounded,
    'phone.fill': Icons.call_rounded,
    'video.fill': Icons.videocam_rounded,
    'mic.fill': Icons.mic_rounded,
    'mic.slash.fill': Icons.mic_off_rounded,
    'wifi.slash': Icons.wifi_off_rounded,
  };

  static const _cupertino = <String, IconData>{
    'apple.logo': Icons.apple,
    'arrow.uturn.backward.circle': CupertinoIcons.arrow_uturn_left_circle,
    'bell.slash': CupertinoIcons.bell_slash,
    'book.closed': CupertinoIcons.book,
    'book.fill': CupertinoIcons.book_fill,
    'books.vertical.fill': CupertinoIcons.book_solid,
    'bubble.left.and.bubble.right': CupertinoIcons.chat_bubble_2,
    'checkmark.circle': CupertinoIcons.check_mark_circled,
    'checkmark.circle.fill': CupertinoIcons.check_mark_circled_solid,
    'checkmark.seal.fill': CupertinoIcons.checkmark_seal_fill,
    'doc.on.doc': CupertinoIcons.doc_on_doc,
    'eye': CupertinoIcons.eye,
    'flag': CupertinoIcons.flag,
    'link': CupertinoIcons.link,
    'moon.stars.fill': CupertinoIcons.moon_stars_fill,
    'person.fill': CupertinoIcons.person_fill,
    'person.crop.circle.fill': CupertinoIcons.person_crop_circle_fill,
    'person.badge.minus': CupertinoIcons.person_badge_minus,
    'rectangle.portrait.and.arrow.right': CupertinoIcons.square_arrow_right,
    'speaker.slash': CupertinoIcons.speaker_slash,
    'square.grid.2x2.fill': CupertinoIcons.square_grid_2x2_fill,
    'sun.max.fill': CupertinoIcons.sun_max_fill,
    'trash': CupertinoIcons.trash,
    'lock': CupertinoIcons.lock,
    'lock.fill': CupertinoIcons.lock_fill,
    'flame.fill': CupertinoIcons.flame_fill,
    'waveform': CupertinoIcons.waveform,
    'info.circle': CupertinoIcons.info_circle,
    'phone.fill': CupertinoIcons.phone_fill,
    'video.fill': CupertinoIcons.video_camera_solid,
    'mic.fill': CupertinoIcons.mic_fill,
    'mic.slash.fill': CupertinoIcons.mic_slash_fill,
  };

  /// Fallback glyph for a symbol the kit has no SVG for.
  static IconData fallback(String name, {required bool cupertino}) =>
      (cupertino ? _cupertino[name] : null) ?? _material[name] ?? Icons.circle_outlined;

  @override
  Widget build(BuildContext context) {
    final tint = color ?? IconTheme.of(context).color ?? context.colors.foreground;
    final asset = assetFor(name);
    if (asset != null) {
      return SvgPicture.asset(
        'assets/icons/$asset.svg',
        width: size,
        height: size,
        colorFilter: ColorFilter.mode(tint, BlendMode.srcIn),
        excludeFromSemantics: true,
      );
    }
    return Icon(
      fallback(name, cupertino: context.isCupertino),
      size: size * 0.95,
      color: tint,
    );
  }
}
