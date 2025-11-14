import { BlurTargetView, BlurView } from 'expo-blur';
import { GlassView, isLiquidGlassAvailable } from 'expo-glass-effect';
import { createContext, useContext, useRef, type ComponentRef, type ReactNode, type RefObject } from 'react';
import { Platform, StyleSheet, View, type ColorValue, type StyleProp, type ViewProps, type ViewStyle } from 'react-native';

import { useTheme } from '@/theme';

/**
 * Glass surfaces.
 *
 * - **iOS 26+**: Apple's native Liquid Glass (`expo-glass-effect`).
 * - **Older iOS**: a system material blur.
 * - **Android**: frosted blur of the content behind when the glass sits inside a
 *   `<GlassBackdrop>`, otherwise a translucent tinted fill with a soft rim, so
 *   it still reads as glass on plain backgrounds.
 *
 * Use glass only where the design uses it (floating buttons, capsules, the mini
 * player, badges over art). Never on headers or toolbars: the system draws
 * those itself.
 *
 * ```tsx
 * <Glass style={{ borderRadius: 999, padding: 12 }} interactive>
 *   <KitIcon name="square.and.arrow.up" />
 * </Glass>
 * ```
 */
export type GlassProps = ViewProps & {
  /** `regular` (default) or `clear` — clear is highly transparent, best over colorful moving content. */
  variant?: 'regular' | 'clear';
  /** Optional color tint mixed into the glass. */
  tint?: ColorValue;
  /** Glass reacts to touches (iOS 26+). */
  interactive?: boolean;
  style?: StyleProp<ViewStyle>;
  children?: ReactNode;
};

const liquid = Platform.OS === 'ios' && isLiquidGlassAvailable();

const BackdropContext = createContext<RefObject<ComponentRef<typeof View> | null> | null>(null);

export function Glass({ variant = 'regular', tint, interactive, style, children, ...rest }: GlassProps) {
  const { isDark } = useTheme();
  const backdrop = useContext(BackdropContext);
  const flat = StyleSheet.flatten(style) ?? {};
  const radius = flat.borderRadius;

  if (liquid) {
    return (
      <GlassView
        glassEffectStyle={variant}
        tintColor={tint}
        isInteractive={interactive}
        style={style}
        {...rest}>
        {children}
      </GlassView>
    );
  }

  const rim = isDark ? 'rgba(255,255,255,0.16)' : 'rgba(0,0,0,0.06)';
  const fill = isDark
    ? variant === 'clear'
      ? 'rgba(255,255,255,0.06)'
      : 'rgba(255,255,255,0.10)'
    : variant === 'clear'
      ? 'rgba(255,255,255,0.35)'
      : 'rgba(255,255,255,0.72)';

  if (Platform.OS === 'ios' || backdrop) {
    return (
      <View style={[style, { overflow: 'hidden' }]} {...rest}>
        <BlurView
          intensity={variant === 'clear' ? 20 : 40}
          tint={isDark ? 'systemThinMaterialDark' : 'systemThinMaterialLight'}
          blurTarget={backdrop ?? undefined}
          blurMethod={Platform.OS === 'android' ? 'dimezisBlurViewSdk31Plus' : undefined}
          style={[StyleSheet.absoluteFill, { borderRadius: radius }]}
        />
        <View
          pointerEvents="none"
          style={[
            StyleSheet.absoluteFill,
            { borderRadius: radius, borderWidth: StyleSheet.hairlineWidth, borderColor: rim, backgroundColor: tint ?? (Platform.OS === 'android' ? fill : undefined) },
          ]}
        />
        {children}
      </View>
    );
  }

  // Nothing to blur: a denser frosted fill so text on top stays readable over content.
  const frosted = isDark ? 'rgba(44,46,52,0.94)' : 'rgba(255,255,255,0.94)';
  return (
    <View
      style={[{ backgroundColor: tint ?? frosted, borderWidth: StyleSheet.hairlineWidth, borderColor: rim, elevation: 2 }, style]}
      {...rest}>
      {children}
    </View>
  );
}

/**
 * Wrap a screen's scrolling content in a backdrop so `<Glass>` elements placed
 * inside it blur that content on Android (iOS glass always sees what is behind it).
 *
 * ```tsx
 * <GlassBackdrop content={<ScrollView>…</ScrollView>}>
 *   <Glass style={styles.floatingBar}>…</Glass>
 * </GlassBackdrop>
 * ```
 */
export function GlassBackdrop({ content, children, style }: { content: ReactNode; children?: ReactNode; style?: StyleProp<ViewStyle> }) {
  const ref = useRef<ComponentRef<typeof View>>(null);
  if (Platform.OS !== 'android') {
    return (
      <View style={[{ flex: 1 }, style]}>
        {content}
        {children}
      </View>
    );
  }
  return (
    <View style={[{ flex: 1 }, style]}>
      <BlurTargetView ref={ref} style={StyleSheet.absoluteFill}>
        {content}
      </BlurTargetView>
      <BackdropContext.Provider value={ref}>{children}</BackdropContext.Provider>
    </View>
  );
}

/** True when glass is Apple's native Liquid Glass. */
export const hasLiquidGlass = liquid;
