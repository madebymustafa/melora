import { useState } from 'react';
import { Share, Text, View, type StyleProp, type ViewStyle } from 'react-native';
import Svg, { Path } from 'react-native-svg';

import { Appear, AppText, KitIcon, Motion, PressableScale } from '@/ui';
import { Spacing } from '@/theme';

import type { WrappedPalette, WrappedRanked } from './content';

/** Title flanked by laurel branches. */
export function WrappedLaurelTitle({ title, ink, style }: { title: string; ink: string; style?: StyleProp<ViewStyle> }) {
  const laurel = (mirrored: boolean) => (
    <View style={{ width: 28.7, height: 51.3, alignItems: 'center', justifyContent: 'center', overflow: 'visible' }}>
      <View style={mirrored ? { transform: [{ scaleX: -1 }] } : undefined}>
        <KitIcon name="wrapped-laurel" size={51.3} color={ink} />
      </View>
    </View>
  );
  return (
    <View
      accessible
      accessibilityRole="header"
      accessibilityLabel={title}
      style={[{ flexDirection: 'row', alignItems: 'center', alignSelf: 'stretch', paddingHorizontal: 46 }, style]}>
      {laurel(false)}
      <View style={{ flex: 1, alignItems: 'center', paddingHorizontal: Spacing.sm }}>
        <Text style={{ fontSize: 20, fontWeight: '600', color: ink }} numberOfLines={1}>
          {title}
        </Text>
      </View>
      {laurel(true)}
    </View>
  );
}

/** Scalloped rank seal such as "#1". */
export function WrappedRankSeal({ rank, fill, ink, size = 28 }: { rank: number; fill: string; ink: string; size?: number }) {
  return (
    <View style={{ width: size, height: size, alignItems: 'center', justifyContent: 'center' }}>
      <KitIcon name="wrapped-seal" size={size} color={fill} style={{ position: 'absolute' }} />
      <Text style={{ fontSize: size * 0.4, fontWeight: '600', color: ink }}>#{rank}</Text>
    </View>
  );
}

/** White capsule share button that sends the Wrapped summary. */
export function WrappedShareButton({ text }: { text: string }) {
  return (
    <PressableScale
      onPress={() => void Share.share({ message: text })}
      accessibilityRole="button"
      style={{
        height: 40,
        borderRadius: 20,
        backgroundColor: '#FFFFFF',
        flexDirection: 'row',
        alignItems: 'center',
        justifyContent: 'center',
        gap: Spacing.xs,
      }}>
      <KitIcon name="square.and.arrow.up" size={16} color="#000000" />
      <AppText variant="smMedium" color="#000000">
        Share
      </AppText>
    </PressableScale>
  );
}

/** Ranked rows with dividers, used by genres and narrators. */
export function WrappedRankedList({ rows, palette }: { rows: WrappedRanked[]; palette: WrappedPalette }) {
  return (
    <View>
      {rows.map((row, index) => (
        <Appear key={row.name} delay={100 + index * Motion.stagger}>
          <View style={{ flexDirection: 'row', alignItems: 'center', gap: Spacing.sm, paddingVertical: Spacing.sm }}>
            <WrappedRankSeal rank={index + 1} fill={palette.accent} ink="rgba(0,0,0,0.8)" size={32} />
            <View style={{ gap: Spacing.xxs, flex: 1 }}>
              <AppText variant="baseMedium" color={palette.ink}>
                {row.name}
              </AppText>
              <AppText variant="xs" color={withOpacity(palette.ink, 0.6)}>
                {row.detail}
              </AppText>
            </View>
          </View>
          {index < rows.length - 1 ? (
            <View style={{ height: 0.5, marginLeft: 44, backgroundColor: withOpacity(palette.ink, 0.18) }} />
          ) : null}
        </Appear>
      ))}
    </View>
  );
}

/** "#RRGGBB" at an opacity. */
export function withOpacity(hex: string, alpha: number): string {
  const n = parseInt(hex.slice(1), 16);
  return `rgba(${(n >> 16) & 255},${(n >> 8) & 255},${n & 255},${alpha})`;
}

/** A horizontal wavy line used as a decorative underline (6pt tall band, drawn with overflow). */
export function WrappedWave({ color, style }: { color: string; style?: StyleProp<ViewStyle> }) {
  const [width, setWidth] = useState(0);
  const wavelength = 8;
  const pad = 6;
  const mid = 3 + pad;
  const amp = 3;
  let d = `M0 ${mid}`;
  for (let x = 0, k = 0; x < width; x += wavelength, k += 1) {
    const cy = mid + (k % 2 === 0 ? -amp : amp) * 2;
    d += ` Q${x + wavelength / 2} ${cy} ${Math.min(x + wavelength, width)} ${mid}`;
  }
  return (
    <View pointerEvents="none" style={[{ height: 6 + pad * 2 }, style]} onLayout={(e) => setWidth(e.nativeEvent.layout.width)}>
      {width > 0 ? (
        <Svg width={width} height={6 + pad * 2}>
          <Path d={d} stroke={color} strokeWidth={2} fill="none" />
        </Svg>
      ) : null}
    </View>
  );
}
