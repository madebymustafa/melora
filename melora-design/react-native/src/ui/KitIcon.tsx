import { SymbolView, type SymbolViewProps } from 'expo-symbols';
import type { ColorValue, StyleProp, ViewStyle } from 'react-native';
import { Platform, View } from 'react-native';
import { SvgXml } from 'react-native-svg';

import { kitIcons } from '@/generated/icons';
import { useColors } from '@/theme';

/**
 * Draws the kit's own icon (the Figma icon set, synced from `shared/icons`)
 * for a symbol name, falling back to the platform symbol set when the kit has
 * no matching glyph: SF Symbols on iOS, Material Symbols on Android.
 *
 * Names follow the SF Symbols vocabulary used by the mock data and the other
 * platform versions (`"square.and.arrow.up"`). Kit icon names (`"icon-share"`,
 * `"lucide-bell-ring"`) work too.
 *
 * ```tsx
 * <KitIcon name="square.and.arrow.up" size={20} color={colors.foreground} />
 * ```
 */
export function KitIcon({
  name,
  size = 20,
  color,
  style,
}: {
  name: string;
  size?: number;
  color?: ColorValue;
  style?: StyleProp<ViewStyle>;
}) {
  const colors = useColors();
  const tint = (color ?? colors.foreground) as string;
  const kit = kitIconName(name);
  if (kit) {
    return (
      <View style={[{ width: size, height: size }, style]} pointerEvents="none">
        <SvgXml xml={kitIcons[kit]} width={size} height={size} color={tint} />
      </View>
    );
  }
  return (
    <SymbolView
      name={{ ios: name as SymbolViewProps['name'] & string, android: materialName(name), web: materialName(name) } as SymbolViewProps['name']}
      size={size}
      tintColor={tint}
      weight="medium"
      style={[{ width: size, height: size }, style]}
      resizeMode="scaleAspectFit"
    />
  );
}

/** Kit icon file name for a symbol or icon name, if the kit has one on this platform. */
export function kitIconName(name: string): string | undefined {
  if (kitIcons[name]) return name;
  const mapped = (Platform.OS === 'ios' ? iosKitMap : androidKitMap)[name];
  return mapped && kitIcons[mapped] ? mapped : undefined;
}

/**
 * SF Symbol → kit icon. iOS keeps SF Symbols for filled variants (the kit set
 * only has outline glyphs), matching the native iOS version.
 */
const iosKitMap: Record<string, string> = {
  house: 'icon-home',
  'square.stack': 'icon-feed',
  'books.vertical': 'icon-bookshelf',
  'person.crop.circle': 'icon-account',
  magnifyingglass: 'icon-search',
  clock: 'icon-clock',
  globe: 'icon-globe',
  calendar: 'icon-calendar',
  mic: 'icon-microphone',
  'chevron.left': 'icon-back',
  'chevron.right': 'icon-chevron-right',
  'chevron.down': 'icon-chevron-down',
  'square.and.arrow.up': 'icon-share',
  ellipsis: 'icon-more',
  'play.fill': 'icon-play',
  'pause.fill': 'icon-pause',
  'gobackward.15': 'icon-skip-back-15',
  'goforward.15': 'icon-skip-forward-15',
  'arrow.down.circle': 'icon-download',
  bookmark: 'icon-bookmark',
  'list.bullet': 'icon-list',
  moon: 'icon-moon',
  gift: 'icon-gift',
  heart: 'icon-heart',
  bell: 'icon-bell',
  envelope: 'icon-mail',
  gearshape: 'icon-settings',
  xmark: 'icon-close',
  plus: 'icon-plus',
  'slider.horizontal.3': 'icon-filter',
  'arrow.up.arrow.down': 'icon-sort',
  headphones: 'icon-headphones',
  book: 'icon-book',
  'bubble.left': 'icon-chat',
  sparkles: 'icon-sparkles',
  checkmark: 'icon-check',
};

/** Android has no SF Symbols, so it uses the kit glyph for filled variants as well. */
const androidKitMap: Record<string, string> = {
  ...iosKitMap,
  'house.fill': 'icon-home-fill',
  'ellipsis.vertical': 'icon-ellipsis-vertical',
  'play.fill': 'icon-play-solid',
  'pause.fill': 'icon-pause-solid',
  play: 'icon-play',
  pause: 'icon-pause',
  'bookmark.fill': 'icon-bookmark-filled',
  'heart.fill': 'icon-heart-filled',
  star: 'icon-star',
  'star.fill': 'icon-star-filled',
  'book.open': 'icon-book-open',
  camera: 'icon-camera',
  photo: 'icon-image',
  airplayaudio: 'icon-cast',
  'person.2': 'icon-users',
  'hand.thumbsup': 'icon-thumbs-up',
  'square.and.pencil': 'icon-square-pen',
  mappin: 'icon-map-pin',
  message: 'icon-message-circle',
  'bubble.left.and.bubble.right': 'icon-messages-square',
  waveform: 'icon-audio-lines',
};

/** Material Symbols names for SF Symbols the kit has no glyph for (Android). */
const material: Record<string, string> = {
  'apple.logo': 'account_circle',
  'arrow.uturn.backward.circle': 'undo',
  'bed.double.fill': 'bedtime',
  'bell.slash': 'notifications_off',
  'bird.fill': 'flutter_dash',
  'bolt.fill': 'bolt',
  'bubble.left.and.bubble.right.fill': 'forum',
  'bubble.left.fill': 'chat',
  'checkmark.circle': 'check_circle',
  'checkmark.circle.fill': 'check_circle',
  'checkmark.seal.fill': 'verified',
  'chevron.up': 'keyboard_arrow_up',
  'cloud.sun.fill': 'partly_cloudy_day',
  'sun.max.fill': 'light_mode',
  'doc.on.doc': 'content_copy',
  'envelope.badge': 'mark_email_unread',
  'envelope.open': 'drafts',
  'figure.mind.and.body': 'self_improvement',
  'figure.walk': 'directions_walk',
  'figure.wave': 'waving_hand',
  'flame.fill': 'local_fire_department',
  flag: 'flag',
  'flag.fill': 'flag',
  'graduationcap.fill': 'school',
  'leaf.fill': 'eco',
  link: 'link',
  'moon.stars.fill': 'bedtime',
  'music.note': 'music_note',
  'note.text': 'sticky_note_2',
  'scroll.fill': 'history_edu',
  paperplane: 'send',
  'paperplane.fill': 'send',
  'person.badge.minus': 'person_remove',
  'person.crop.circle.fill': 'account_circle',
  'person.fill': 'person',
  'person.wave.2.fill': 'record_voice_over',
  'globe.europe.africa.fill': 'public',
  'rectangle.portrait.and.arrow.right': 'logout',
  'sailboat.fill': 'sailing',
  'shield.fill': 'shield',
  'speaker.slash': 'volume_off',
  'speaker.wave.2': 'volume_up',
  'square.grid.2x2.fill': 'grid_view',
  'star.slash': 'star_border',
  'star.bubble': 'reviews',
  'theatermasks.fill': 'theater_comedy',
  'waveform.circle.fill': 'graphic_eq',
  'wand.and.stars': 'auto_fix_high',
  'binoculars.fill': 'explore',
  'building.columns.fill': 'account_balance',
  'book.fill': 'menu_book',
  'book.closed': 'book',
  'book.closed.fill': 'book',
  'books.vertical.fill': 'library_books',
  'mic.fill': 'mic',
  trash: 'delete',
  eye: 'visibility',
  'eye.fill': 'visibility',
  'eye.slash': 'visibility_off',
  'rocket.fill': 'rocket_launch',
  'brain.head.profile': 'psychology',
  'water.waves': 'waves',
  'sunset.fill': 'wb_twilight',
  'arrow.left': 'arrow_back',
  stethoscope: 'stethoscope',
  'laurel.leading': 'eco',
  'laurel.trailing': 'eco',
  'lock.fill': 'lock',
  'crown.fill': 'workspace_premium',
  'person.2.fill': 'group',
  'square.and.arrow.down': 'download',
  'info.circle': 'info',
  'exclamationmark.triangle': 'warning',
  'hand.thumbsup.fill': 'thumb_up',
  'xmark.circle.fill': 'cancel',
  'plus.circle.fill': 'add_circle',
  'minus.circle.fill': 'do_not_disturb_on',
  'arrow.clockwise': 'refresh',
  'wifi.slash': 'wifi_off',
  percent: 'percent',
  'moon.fill': 'bedtime',
  person: 'person',
  'person.circle': 'account_circle',
};

function materialName(name: string): string {
  return material[name] ?? 'auto_awesome';
}
