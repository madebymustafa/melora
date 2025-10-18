import { BlurView } from 'expo-blur';
import { LinearGradient } from 'expo-linear-gradient';
import { useState } from 'react';
import { StyleSheet, View } from 'react-native';

import type { Book } from '@/core/models';
import { repo } from '@/core/repository';
import { Radius, Spacing, p3, useColors } from '@/theme';
import { AppText, KitIcon, KitImage, PressableScale } from '@/ui';

const BANNER_HEIGHT = 142;
const BAND_TOP = 74;
const COVER_IDS = ['book-ikigai', 'book-dune', 'book-the-lord-of-the-rings', 'book-1984'];
const COVER_WIDTHS = [54, 60, 54, 60];

/** Four covers in two rows, tilted and peeking in from the top right. */
function CoverGrid({ covers, centerX }: { covers: Book[]; centerX: number }) {
  return (
    <View
      pointerEvents="none"
      style={{
        position: 'absolute',
        left: centerX - 61.8,
        top: 67 - 76,
        width: 123.6,
        gap: 8,
        alignItems: 'center',
        transform: [{ rotate: '-30deg' }],
      }}>
      {[0, 1].map((row) => (
        <View key={row} style={{ flexDirection: 'row', gap: 4.8 }}>
          {[0, 1].map((col) => {
            const i = row * 2 + col;
            const cover = covers[i];
            if (!cover) return null;
            return (
              <KitImage
                key={cover.id}
                name={cover.coverImage}
                style={{ width: COVER_WIDTHS[i], height: 72, borderRadius: 3.6, borderCurve: 'continuous' }}
              />
            );
          })}
        </View>
      ))}
    </View>
  );
}

/** Premium upsell (or "active") banner with a frosted lower band. */
export function PremiumBanner({ isPremium, onPress }: { isPremium: boolean; onPress: () => void }) {
  const colors = useColors();
  const [width, setWidth] = useState(329);
  const covers = COVER_IDS.map((id) => repo.book(id)).filter((b): b is Book => !!b);
  const top = colors.isDark ? p3(0.78, 0.1, 0.42) : p3(0.97, 0.66, 0.84);
  const bottom = colors.isDark ? p3(0.72, 0.08, 0.4) : p3(0.96, 0.55, 0.77);
  const centerX = width - 23;

  return (
    <View
      onLayout={(e) => setWidth(e.nativeEvent.layout.width)}
      style={{ height: BANNER_HEIGHT, borderRadius: Radius.md, borderCurve: 'continuous', overflow: 'hidden' }}>
      <LinearGradient colors={[top, bottom]} style={StyleSheet.absoluteFill} />
      <CoverGrid covers={covers} centerX={centerX} />

      <View style={{ position: 'absolute', left: 0, right: 0, top: BAND_TOP, bottom: 0, overflow: 'hidden', backgroundColor: bottom }}>
        <View style={{ position: 'absolute', left: 0, right: 0, top: -BAND_TOP, height: BANNER_HEIGHT }}>
          <CoverGrid covers={covers} centerX={centerX} />
        </View>
        <BlurView intensity={40} tint="default" style={StyleSheet.absoluteFill} />
        <View style={[StyleSheet.absoluteFill, { backgroundColor: 'rgba(255,255,255,0.1)' }]} />
        <View style={{ position: 'absolute', top: 0, left: 0, right: 0, height: StyleSheet.hairlineWidth, backgroundColor: 'rgba(255,255,255,0.5)' }} />
      </View>

      <View style={{ position: 'absolute', left: 0, top: 0, padding: Spacing.md, gap: Spacing.xxs }}>
        <AppText variant="base">{isPremium ? 'Premium Active' : 'Get Premium Access'}</AppText>
        <AppText variant="xs" color={colors.fg(0.7)}>
          {isPremium ? 'Thanks for supporting us.' : 'Listen without limits, anytime.'}
        </AppText>
      </View>

      <PressableScale
        onPress={onPress}
        accessibilityRole="button"
        style={{
          position: 'absolute',
          left: Spacing.md,
          top: 92,
          height: 34,
          paddingHorizontal: Spacing.md,
          borderRadius: 17,
          backgroundColor: colors.primary,
          flexDirection: 'row',
          alignItems: 'center',
          gap: Spacing.xs,
        }}>
        <KitIcon name={isPremium ? 'lucide-settings' : 'lucide-lock-open'} size={14} color={colors.primaryForeground} />
        <AppText variant="smMedium" color={colors.primaryForeground}>
          {isPremium ? 'Manage' : 'Unlock'}
        </AppText>
      </PressableScale>
    </View>
  );
}
