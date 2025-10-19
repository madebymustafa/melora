import * as ImagePicker from 'expo-image-picker';
import { Image } from 'expo-image';
import { useEffect, useState } from 'react';
import { Keyboard, Platform, StyleSheet, TextInput, View } from 'react-native';
import Animated, {
  Easing,
  useAnimatedStyle,
  useReducedMotion,
  useSharedValue,
  withRepeat,
  withTiming,
  type SharedValue,
} from 'react-native-reanimated';
import { useSafeAreaInsets } from 'react-native-safe-area-context';

import { AppText, Avatar, KitIcon, PressableScale } from '@/ui';
import { fonts, p3, Radius, Spacing, useColors, type FontVariant } from '@/theme';

import type { AIChatImage, AIChatMessage, AIPersona } from './models';

// MARK: - Accents

/** Rose used for the reader's own chat bubbles. */
export const aiBubble = '#F43F5E';

/** Pink used by the voice screen's microphone button and its ring. */
export function useMicColors() {
  const { isDark } = useColors();
  return {
    mic: p3(0.86, 0.15, 0.47),
    ring: isDark ? p3(0.62, 0.09, 0.3) : p3(0.98, 0.81, 0.91),
  };
}

// MARK: - Stat tag

/** "11k", "5.2k", "892". */
function compact(value: number): string {
  if (value < 1000) return String(value);
  const thousands = value / 1000;
  return `${Number.isInteger(thousands) ? String(thousands) : thousands.toFixed(1)}k`;
}

/** "11k Fans" pill: a muted number followed by a bright label. */
export function AIStatTag({ value, label }: { value: number; label: string }) {
  const colors = useColors();
  return (
    <View
      style={{
        flexDirection: 'row',
        gap: Spacing.xxs,
        paddingHorizontal: Spacing.xs,
        paddingVertical: Spacing.xxs,
        borderRadius: 999,
        backgroundColor: colors.card,
        borderWidth: 0.5,
        borderColor: colors.border,
      }}>
      <AppText variant="xsMedium" color={colors.fg(0.45)}>
        {compact(value)}
      </AppText>
      <AppText variant="xsMedium">{label}</AppText>
    </View>
  );
}

/** Icon + caption pair used for a persona's location and book count. */
export function AIDetailItem({ icon, text }: { icon: string; text: string }) {
  const colors = useColors();
  return (
    <View style={{ flexDirection: 'row', alignItems: 'center', gap: Spacing.xxs, maxWidth: '100%' }}>
      <KitIcon name={icon} size={12} color={colors.fg(0.7)} />
      <AppText variant="xs" color={colors.fg(0.7)} numberOfLines={1} style={{ flexShrink: 1 }}>
        {text}
      </AppText>
    </View>
  );
}

/** Verified seal used next to persona names. */
function PersonaVerifiedBadge() {
  const colors = useColors();
  return (
    <View accessibilityLabel="Verified" style={{ width: 18, height: 18 }}>
      <KitIcon name="icon-badge-check" size={18} color={colors.foreground} style={StyleSheet.absoluteFill} />
      <KitIcon name="icon-badge-check-mark" size={18} color={colors.background} style={StyleSheet.absoluteFill} />
    </View>
  );
}

/** Persona name with the verified badge. */
export function AIPersonaName({ name, variant = 'lgMedium', shrink }: { name: string; variant?: FontVariant; shrink?: boolean }) {
  return (
    <View style={{ flexDirection: 'row', alignItems: 'center', gap: Spacing.xxs, maxWidth: '100%' }}>
      <AppText
        variant={variant}
        numberOfLines={1}
        adjustsFontSizeToFit={shrink}
        minimumFontScale={0.9}
        style={{ flexShrink: 1 }}>
        {name}
      </AppText>
      <PersonaVerifiedBadge />
    </View>
  );
}

/** Circular photo portrait, with a neutral symbol fallback. */
export function AIPortrait({ persona, size = 64 }: { persona: AIPersona; size?: number }) {
  return <Avatar image={persona.avatarImage} symbol={persona.avatarSymbol} size={size} seed={persona.id} />;
}

// MARK: - Photos

/**
 * Picks a photo from the library, or takes one with the camera. Where no camera
 * exists (such as the iOS Simulator) the library opens instead.
 */
export async function pickPhoto(source: 'library' | 'camera'): Promise<AIChatImage | null> {
  const options: ImagePicker.ImagePickerOptions = { mediaTypes: ['images'], quality: 0.8 };
  if (source === 'camera') {
    try {
      const permission = await ImagePicker.requestCameraPermissionsAsync();
      if (!permission.granted) return null;
      const result = await ImagePicker.launchCameraAsync(options);
      return toImage(result);
    } catch {
      // Camera unavailable: use the library instead.
    }
  }
  try {
    return toImage(await ImagePicker.launchImageLibraryAsync(options));
  } catch {
    return null;
  }
}

function toImage(result: ImagePicker.ImagePickerResult): AIChatImage | null {
  const asset = result.canceled ? undefined : result.assets[0];
  return asset ? { uri: asset.uri, width: asset.width, height: asset.height } : null;
}

// MARK: - Composer

/** 48pt elevated circle holding a 16pt kit icon. */
export function AICircleButton({
  icon,
  label,
  onPress,
  fill,
  iconColor,
}: {
  icon: string;
  label: string;
  onPress: () => void;
  fill?: string;
  iconColor?: string;
}) {
  const colors = useColors();
  return (
    <PressableScale
      onPress={onPress}
      accessibilityRole="button"
      accessibilityLabel={label}
      style={{
        width: 48,
        height: 48,
        borderRadius: 24,
        backgroundColor: fill ?? colors.elevated,
        alignItems: 'center',
        justifyContent: 'center',
      }}>
      <KitIcon name={icon} size={16} color={iconColor ?? colors.fg(0.7)} />
    </PressableScale>
  );
}

/** True while the software keyboard is on screen. */
export function useKeyboardVisible(): boolean {
  const [visible, setVisible] = useState(false);
  useEffect(() => {
    const show = Keyboard.addListener(Platform.OS === 'ios' ? 'keyboardWillShow' : 'keyboardDidShow', () => setVisible(true));
    const hide = Keyboard.addListener(Platform.OS === 'ios' ? 'keyboardWillHide' : 'keyboardDidHide', () => setVisible(false));
    return () => {
      show.remove();
      hide.remove();
    };
  }, []);
  return visible;
}

/**
 * "+", camera, message field and voice buttons shared by the chat screens.
 * "+" opens the photo library and the camera button takes a photo.
 */
export function AIComposer({
  text,
  onChangeText,
  onSubmit,
  onVoice,
  onPhoto,
  onFocus,
}: {
  text: string;
  onChangeText: (text: string) => void;
  onSubmit: () => void;
  onVoice: () => void;
  onPhoto: (image: AIChatImage) => void;
  onFocus?: () => void;
}) {
  const colors = useColors();
  const insets = useSafeAreaInsets();
  const keyboard = useKeyboardVisible();

  const pick = async (source: 'library' | 'camera') => {
    Keyboard.dismiss();
    const image = await pickPhoto(source);
    if (image) onPhoto(image);
  };

  return (
    <View
      style={{
        flexDirection: 'row',
        alignItems: 'center',
        gap: Spacing.xs,
        paddingHorizontal: Spacing.md,
        paddingTop: Spacing.xs,
        paddingBottom: Spacing.xs + (keyboard ? 0 : insets.bottom),
        backgroundColor: colors.background,
      }}>
      <AICircleButton icon="icon-plus" label="Add photo" onPress={() => pick('library')} />
      <AICircleButton icon="icon-camera" label="Camera" onPress={() => pick('camera')} />
      <TextInput
        value={text}
        onChangeText={onChangeText}
        onSubmitEditing={onSubmit}
        onFocus={onFocus}
        submitBehavior="submit"
        returnKeyType="send"
        placeholder="Message..."
        placeholderTextColor={colors.foregroundMuted}
        selectionColor={colors.foreground}
        style={[
          fonts.base,
          {
            flex: 1,
            height: 48,
            borderRadius: 24,
            paddingHorizontal: Spacing.md + Spacing.xxs,
            backgroundColor: colors.elevated,
            color: colors.foreground,
          },
        ]}
      />
      <AICircleButton icon="icon-audio-lines" label="Voice mode" onPress={onVoice} />
    </View>
  );
}

// MARK: - Bubbles

/** Small pill separating days in a conversation. */
export function AIDaySeparator({ text }: { text: string }) {
  const colors = useColors();
  return (
    <View
      style={{
        alignSelf: 'center',
        marginVertical: Spacing.xs,
        paddingHorizontal: Spacing.xs,
        paddingVertical: Spacing.xxs,
        borderRadius: Radius.sm,
        backgroundColor: colors.elevated,
      }}>
      <AppText variant="xs" color={colors.foregroundMuted}>
        {text}
      </AppText>
    </View>
  );
}

/** A chat bubble. Assistant bubbles carry the portrait when they end a group of replies. */
export function AIChatBubble({
  message,
  persona,
  showsAvatar,
}: {
  message: AIChatMessage;
  persona: AIPersona;
  showsAvatar: boolean;
}) {
  const colors = useColors();
  const isUser = message.role === 'user';
  const image = message.image;

  let content;
  if (message.isStreaming && !message.text) {
    content = <AITypingIndicator />;
  } else if (image) {
    const ratio = Math.min(Math.max(image.height / Math.max(image.width, 1), 0.6), 1.4);
    content = (
      <Image
        source={{ uri: image.uri }}
        accessibilityLabel="Photo"
        contentFit="cover"
        style={{ width: 200, height: 200 * ratio, borderRadius: 16 }}
      />
    );
  } else {
    content = (
      <AppText variant="base" color={isUser ? '#FFFFFF' : colors.foreground} leading>
        {message.text}
      </AppText>
    );
  }

  return (
    <View style={{ flexDirection: 'row', alignItems: 'flex-end', gap: Spacing.sm, justifyContent: isUser ? 'flex-end' : 'flex-start' }}>
      {isUser ? null : (
        <View style={{ width: 28, height: 28 }}>{showsAvatar ? <AIPortrait persona={persona} size={28} /> : null}</View>
      )}
      <View
        style={{
          flexShrink: 1,
          marginLeft: isUser ? 56 : 0,
          marginRight: isUser ? 0 : 56,
          paddingHorizontal: image ? 4 : Spacing.md,
          paddingVertical: image ? 4 : Spacing.sm,
          backgroundColor: isUser ? aiBubble : colors.elevated,
          borderRadius: 20,
          borderBottomLeftRadius: showsAvatar ? 4 : 20,
        }}>
        {content}
      </View>
    </View>
  );
}

/** One bouncing dot of the typing indicator. */
function TypingDot({ t, index, still }: { t: SharedValue<number>; index: number; still: boolean }) {
  const colors = useColors();
  const style = useAnimatedStyle(() => ({
    transform: [{ translateY: still ? 0 : -Math.max(0, Math.sin(t.value - index * 0.7)) * 4 }],
  }));
  return <Animated.View style={[{ width: 7, height: 7, borderRadius: 3.5, backgroundColor: colors.foregroundMuted }, style]} />;
}

/** Three bouncing dots. */
export function AITypingIndicator() {
  const reduce = useReducedMotion();
  const t = useSharedValue(0);
  useEffect(() => {
    if (reduce) return;
    // One sine period at 5 rad/s.
    t.value = withRepeat(withTiming(Math.PI * 2, { duration: (Math.PI * 2 * 1000) / 5, easing: Easing.linear }), -1, false);
  }, [reduce, t]);
  return (
    <View accessibilityLabel="Typing" style={{ height: 20, flexDirection: 'row', alignItems: 'center', gap: 5 }}>
      {[0, 1, 2].map((i) => (
        <TypingDot key={i} t={t} index={i} still={reduce} />
      ))}
    </View>
  );
}
