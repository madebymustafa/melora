import * as Haptics from 'expo-haptics';
import { useEffect, useRef, useState, type ComponentRef } from 'react';
import { View, type StyleProp, type ViewStyle } from 'react-native';
import Animated, { useAnimatedStyle, useSharedValue, withDelay, withSequence, withSpring } from 'react-native-reanimated';

import { AppText, Avatar, KitIcon, Motion, PressableScale } from '@/ui';
import { Spacing, useColors } from '@/theme';

/** Selection haptic that never throws. */
export function selectionHaptic() {
  Haptics.selectionAsync().catch(() => {});
}

/** "8.4k" style follower and rating counts. */
export function compactCount(value: number): string {
  if (value < 1000) return String(value);
  const thousands = Math.round(value / 100) / 10;
  return `${Number.isInteger(thousands) ? thousands : thousands.toFixed(1)}k`;
}

/** Verified seal with a check in the background color. */
export function PersonVerifiedBadge({ size = 18 }: { size?: number }) {
  const colors = useColors();
  return (
    <View accessibilityLabel="Verified" style={{ width: size, height: size, alignItems: 'center', justifyContent: 'center' }}>
      <KitIcon name="icon-badge-check" size={size} color={colors.foreground} style={{ position: 'absolute' }} />
      <KitIcon name="icon-check" size={size * 0.5} color={colors.background} />
    </View>
  );
}

/**
 * Interactive 1–5 star input. Tap or drag across the stars to set a score;
 * each newly selected star pops and fires a selection haptic. Taps never
 * dismiss the keyboard.
 */
export function StarRatingInput({
  rating,
  onChange,
  size = 40,
  spacing = 12,
  filledColor,
  emptyColor,
}: {
  rating: number;
  onChange: (rating: number) => void;
  size?: number;
  spacing?: number;
  filledColor?: string;
  emptyColor?: string;
}) {
  const colors = useColors();
  const filled = filledColor ?? colors.warning;
  const empty = emptyColor ?? colors.fg(0.25);
  const ratingRef = useRef(rating);
  useEffect(() => {
    ratingRef.current = rating;
  }, [rating]);
  const [popped, setPopped] = useState<{ index: number; key: number } | null>(null);

  const select = (x: number) => {
    const pitch = size + spacing;
    const index = Math.min(5, Math.max(1, Math.floor(x / pitch) + 1));
    if (index === ratingRef.current) return;
    ratingRef.current = index;
    onChange(index);
    selectionHaptic();
    setPopped({ index, key: Date.now() });
  };

  const container = useRef<ComponentRef<typeof View>>(null);
  const originX = useRef(0);

  return (
      <View
        ref={container}
        onLayout={() => container.current?.measureInWindow((x) => (originX.current = x))}
        onStartShouldSetResponder={() => true}
        onMoveShouldSetResponder={() => true}
        onResponderTerminationRequest={() => false}
        onResponderGrant={(e) => {
          const { pageX } = e.nativeEvent;
          container.current?.measureInWindow((x) => {
            originX.current = x;
            select(pageX - x);
          });
        }}
        onResponderMove={(e) => select(e.nativeEvent.pageX - originX.current)}
        accessible
        accessibilityRole="adjustable"
        accessibilityLabel="Rating"
        accessibilityValue={{ text: `${rating} of 5 stars` }}
        accessibilityActions={[{ name: 'increment' }, { name: 'decrement' }]}
        onAccessibilityAction={(e) => {
          if (e.nativeEvent.actionName === 'increment') onChange(Math.min(5, rating + 1));
          if (e.nativeEvent.actionName === 'decrement') onChange(Math.max(1, rating - 1));
        }}
        style={{ flexDirection: 'row', gap: spacing }}>
        {[1, 2, 3, 4, 5].map((index) => (
          <Star
            key={index}
            index={index}
            size={size}
            on={index <= rating}
            color={index <= rating ? filled : empty}
            popKey={popped?.index === index ? popped.key : 0}
          />
        ))}
      </View>
  );
}

function Star({ index, size, on, color, popKey }: { index: number; size: number; on: boolean; color: string; popKey: number }) {
  const appear = useSharedValue(0);
  const pop = useSharedValue(0);
  useEffect(() => {
    appear.value = withDelay(index * 60, withSpring(1, Motion.pop));
  }, [appear, index]);
  useEffect(() => {
    if (!popKey) return;
    pop.value = withSequence(withSpring(1, Motion.pop), withDelay(180, withSpring(0, Motion.spring)));
  }, [popKey, pop]);
  const style = useAnimatedStyle(() => ({
    opacity: Math.min(1, appear.value),
    transform: [{ scale: (0.4 + 0.6 * appear.value) * (1 + 0.4 * pop.value) }, { rotate: `${-14 * pop.value}deg` }],
  }));
  return (
    <Animated.View style={[{ width: size, height: size, alignItems: 'center', justifyContent: 'center' }, style]}>
      <KitIcon name={on ? 'icon-star-filled' : 'icon-star'} size={size * 0.6} color={color} />
    </Animated.View>
  );
}

/** Read-only row of stars with an optional trailing half star. Empty positions are left out. */
export function StarRatingDisplay({ rating, size = 14, spacing = 2, color }: { rating: number; size?: number; spacing?: number; color?: string }) {
  const colors = useColors();
  const tint = color ?? colors.foreground;
  return (
    <View accessibilityLabel={`Rated ${rating.toFixed(1)} out of 5`} style={{ flexDirection: 'row', gap: spacing }}>
      {[1, 2, 3, 4, 5].map((index) => {
        const value = rating - (index - 1);
        if (value >= 0.75) return <KitIcon key={index} name="icon-star-filled" size={size} color={tint} />;
        if (value >= 0.25)
          return (
            <View key={index} style={{ width: size, height: size }}>
              <KitIcon name="icon-star" size={size} color={tint} style={{ position: 'absolute' }} />
              <View style={{ width: size / 2, height: size, overflow: 'hidden' }}>
                <KitIcon name="icon-star-filled" size={size} color={tint} />
              </View>
            </View>
          );
        return null;
      })}
    </View>
  );
}

const reviewerImages = [1, 2, 3, 4, 5].map((n) => `avatar-person-0${n}`);

/** Circular reviewer avatar; the photo is picked from the name so each user keeps a stable look. */
export function ReviewAvatar({ name, size = 44 }: { name: string; size?: number }) {
  let seed = 0;
  for (const ch of name) seed += ch.codePointAt(0) ?? 0;
  return <Avatar image={reviewerImages[seed % reviewerImages.length]} size={size} />;
}

/** Filled capsule button (primary colors). */
export function PillButton({
  title,
  icon,
  height = 40,
  fillsWidth,
  onPress,
  disabled,
  style,
}: {
  title: string;
  icon?: string;
  height?: number;
  fillsWidth?: boolean;
  onPress: () => void;
  disabled?: boolean;
  style?: StyleProp<ViewStyle>;
}) {
  const colors = useColors();
  return (
    <PressableScale
      onPress={onPress}
      disabled={disabled}
      accessibilityRole="button"
      style={[
        {
          height,
          borderRadius: height / 2,
          paddingHorizontal: Spacing.lg,
          backgroundColor: colors.primary,
          flexDirection: 'row',
          alignItems: 'center',
          justifyContent: 'center',
          gap: Spacing.xs,
          alignSelf: fillsWidth ? 'stretch' : 'auto',
        },
        style,
      ]}>
      {icon ? <KitIcon name={icon} size={16} color={colors.primaryForeground} /> : null}
      <AppText variant="baseMedium" color={colors.primaryForeground}>
        {title}
      </AppText>
    </PressableScale>
  );
}
