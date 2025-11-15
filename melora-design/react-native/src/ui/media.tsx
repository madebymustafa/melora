import { Image, type ImageContentFit, type ImageStyle } from 'expo-image';
import { StyleSheet, View, type StyleProp } from 'react-native';
import { SvgXml } from 'react-native-svg';

import type { Book } from '@/core/models';
import { kitImages, kitSvgImages } from '@/generated/images';
import { p3, Radius, useColors } from '@/theme';

import { KitIcon } from './KitIcon';

/**
 * Kit artwork by name (`"cover-dune"`, `"avatar-person-03"`, `"walkthrough-1"`,
 * `"logo-icon"`...). Names are shared with the other platform versions; the full
 * list is in `src/generated/images.ts` (synced from `shared/`).
 */
export function KitImage({
  name,
  style,
  contentFit = 'cover',
  tintColor,
}: {
  name: string;
  style?: StyleProp<ImageStyle>;
  contentFit?: ImageContentFit;
  tintColor?: string;
}) {
  const svg = kitSvgImages[name];
  if (svg) {
    const flat = StyleSheet.flatten(style) ?? {};
    return (
      <View style={style as never}>
        <SvgXml xml={svg} width={(flat.width as number) ?? '100%'} height={(flat.height as number) ?? '100%'} />
      </View>
    );
  }
  const source = kitImages[name as keyof typeof kitImages];
  return <Image source={source} style={style} contentFit={contentFit} tintColor={tintColor} transition={0} />;
}

/** True when the kit has artwork with this name. */
export function hasKitImage(name: string | null | undefined): name is string {
  return !!name && (name in kitImages || name in kitSvgImages);
}

/**
 * A book cover with consistent corner radius and a subtle border.
 * Pass `width` for a fixed size, or omit it to fill the parent's width.
 */
export function BookCover({
  book,
  imageName,
  width,
  aspectRatio = 1,
  cornerRadius = Radius.sm,
  style,
}: {
  book?: Book;
  imageName?: string;
  width?: number;
  /** width / height; covers in the kit are square. */
  aspectRatio?: number;
  cornerRadius?: number;
  style?: StyleProp<ImageStyle>;
}) {
  const colors = useColors();
  const name = imageName ?? book?.coverImage ?? '';
  return (
    <View
      style={[
        width != null ? { width, height: width / aspectRatio } : { width: '100%', aspectRatio },
        { borderRadius: cornerRadius, overflow: 'hidden' },
        style as never,
      ]}>
      <KitImage name={name} style={StyleSheet.absoluteFill} />
      <View
        pointerEvents="none"
        style={[StyleSheet.absoluteFill, { borderRadius: cornerRadius, borderWidth: 0.5, borderColor: colors.fg(0.08) }]}
      />
    </View>
  );
}

/** Vivid Display P3 colors for avatars without a photo (first of each pair is used). */
const avatarPalettes = (dark: boolean) =>
  dark
    ? [p3(1.0, 0.45, 0.35), p3(0.35, 0.55, 1.0), p3(0.1, 0.8, 0.65), p3(1.0, 0.75, 0.15), p3(0.75, 0.4, 1.0)]
    : [p3(0.95, 0.38, 0.28), p3(0.25, 0.45, 0.95), p3(0.05, 0.7, 0.55), p3(0.97, 0.66, 0.05), p3(0.66, 0.32, 0.95)];

function avatarTintIndex(seed: string) {
  let hash = 0;
  for (const ch of seed) hash = (hash * 31 + (ch.codePointAt(0) ?? 0)) & 0x7fffffff;
  return hash % 5;
}

/**
 * A circular avatar: a photo from the kit, or a symbol in a vivid color on a
 * soft tint of the same color (picked from `seed`) when no photo is set.
 */
export function Avatar({
  image,
  symbol = 'person.fill',
  size = 40,
  seed,
}: {
  image?: string | null;
  symbol?: string;
  size?: number;
  seed?: string;
}) {
  const colors = useColors();
  if (hasKitImage(image)) {
    return (
      <View style={{ width: size, height: size, borderRadius: size / 2, overflow: 'hidden' }}>
        <KitImage name={image} style={{ width: size, height: size }} />
        <View
          pointerEvents="none"
          style={[StyleSheet.absoluteFill, { borderRadius: size / 2, borderWidth: 0.5, borderColor: colors.border }]}
        />
      </View>
    );
  }
  const tint = avatarPalettes(colors.isDark)[avatarTintIndex(seed ?? symbol)];
  return (
    <View
      style={{
        width: size,
        height: size,
        borderRadius: size / 2,
        alignItems: 'center',
        justifyContent: 'center',
      }}>
      <View style={[StyleSheet.absoluteFill, { borderRadius: size / 2, backgroundColor: tint, opacity: 0.16 }]} />
      <View
        style={[StyleSheet.absoluteFill, { borderRadius: size / 2, borderWidth: 0.5, borderColor: tint, opacity: 0.3 }]}
      />
      <KitIcon name={symbol} size={size * 0.42} color={tint} />
    </View>
  );
}
