import * as Haptics from 'expo-haptics';
import { forwardRef, useEffect, useRef, useState, type ComponentRef, type ReactNode } from 'react';
import {
  Platform,
  Pressable,
  ScrollView,
  StyleSheet,
  Text,
  TextInput,
  View,
  type ReturnKeyTypeOptions,
  type TextInputProps,
} from 'react-native';
import Animated, {
  FadeIn,
  FadeOut,
  useAnimatedStyle,
  useSharedValue,
  withSequence,
  withSpring,
  withTiming,
} from 'react-native-reanimated';
import Svg, { Path } from 'react-native-svg';

import { Radius, Spacing, useColors } from '@/theme';
import { AppText, KitIcon, Motion, PressableScale, Sheet } from '@/ui';

import { AuthValidation } from './authValidation';
import { scaleIn } from './motion';

// MARK: - Card

/** Rounded surface that hosts every auth step (56 pt top inset, 16 pt sides and bottom, 28 pt corners). */
export function AuthCard({ children }: { children: ReactNode }) {
  const colors = useColors();
  return (
    <View style={[styles.card, { backgroundColor: colors.elevated, borderColor: colors.border }]}>{children}</View>
  );
}

/** Centered title and subtitle pair at the top of a card. */
export function AuthHeader({ title, message }: { title: string; message: string }) {
  const colors = useColors();
  return (
    <View style={styles.header}>
      <Text style={[styles.headerTitle, { color: colors.foreground }]}>{title}</Text>
      <Text style={[styles.headerMessage, { color: colors.fg(0.7) }]}>{message}</Text>
    </View>
  );
}

/** 48 pt capsule action used for the main action of every step. */
export function AuthPrimaryButton({ title, onPress }: { title: string; onPress: () => void }) {
  const colors = useColors();
  return (
    <PressableScale onPress={onPress} accessibilityRole="button" style={[styles.primary, { backgroundColor: colors.primary }]}>
      <Text style={[styles.primaryLabel, { color: colors.primaryForeground }]}>{title}</Text>
    </PressableScale>
  );
}

/** 40 pt borderless text button ("Back", "Cancel"). */
export function AuthTextButton({ title, onPress }: { title: string; onPress: () => void }) {
  const colors = useColors();
  return (
    <PressableScale onPress={onPress} accessibilityRole="button" style={styles.textButton}>
      <Text style={[styles.textButtonLabel, { color: colors.foreground }]}>{title}</Text>
    </PressableScale>
  );
}

// MARK: - Social sign-in

/**
 * Platform sign-in capsule: "Sign in with Apple" on iOS, "Continue with Google"
 * on Android. Both complete a mock sign-in; connect the platform SDK
 * (Sign in with Apple / Credential Manager) in your own app.
 */
export function SocialSignInButton({ onSuccess }: { onSuccess: () => void }) {
  const colors = useColors();
  const isIOS = Platform.OS === 'ios';
  const label = isIOS ? 'Sign in with Apple' : 'Continue with Google';
  return (
    <PressableScale
      onPress={onSuccess}
      accessibilityRole="button"
      accessibilityLabel={label}
      style={[styles.social, { backgroundColor: colors.primary }]}>
      {isIOS ? <KitIcon name="apple.logo" size={16} color={colors.primaryForeground} /> : <GoogleLogo size={16} />}
      <Text style={[styles.primaryLabel, { color: colors.primaryForeground }]}>{label}</Text>
    </PressableScale>
  );
}

/** The multicolor Google "G" mark. */
export function GoogleLogo({ size = 16 }: { size?: number }) {
  return (
    <Svg width={size} height={size} viewBox="0 0 48 48">
      <Path
        fill="#EA4335"
        d="M24 9.5c3.54 0 6.71 1.22 9.21 3.6l6.85-6.85C35.9 2.38 30.47 0 24 0 14.62 0 6.51 5.38 2.56 13.22l7.98 6.19C12.43 13.72 17.74 9.5 24 9.5z"
      />
      <Path
        fill="#4285F4"
        d="M46.98 24.55c0-1.57-.15-3.09-.38-4.55H24v9.02h12.94c-.58 2.96-2.26 5.48-4.78 7.18l7.73 6c4.51-4.18 7.09-10.36 7.09-17.65z"
      />
      <Path
        fill="#FBBC05"
        d="M10.53 28.59c-.48-1.45-.76-2.99-.76-4.59s.27-3.14.76-4.59l-7.98-6.19C.92 16.46 0 20.12 0 24c0 3.88.92 7.54 2.56 10.78l7.97-6.19z"
      />
      <Path
        fill="#34A853"
        d="M24 48c6.48 0 11.93-2.13 15.89-5.81l-7.73-6c-2.15 1.45-4.92 2.3-8.16 2.3-6.26 0-11.57-4.22-13.47-9.91l-7.98 6.19C6.51 42.62 14.62 48 24 48z"
      />
    </Svg>
  );
}

// MARK: - Text field

/** Handle of a native text input (focus / blur). */
export type TextInputRef = ComponentRef<typeof TextInput>;

export type AuthFieldProps = {
  placeholder: string;
  value: string;
  onChangeText: (value: string) => void;
  secure?: boolean;
  error?: string | null;
  returnKeyType?: ReturnKeyTypeOptions;
  onSubmit?: () => void;
  keyboardType?: TextInputProps['keyboardType'];
  textContentType?: TextInputProps['textContentType'];
  autoComplete?: TextInputProps['autoComplete'];
};

/** Inset text field with focus ring, optional password reveal and inline error. */
export const AuthField = forwardRef<TextInputRef, AuthFieldProps>(function AuthField(
  { placeholder, value, onChangeText, secure, error, returnKeyType = 'next', onSubmit, keyboardType, textContentType, autoComplete },
  ref,
) {
  const colors = useColors();
  const [focused, setFocused] = useState(false);
  const [revealed, setRevealed] = useState(false);
  const borderColor = error ? colors.destructive : focused ? colors.fg(0.45) : 'transparent';

  return (
    <View style={{ gap: Spacing.xs }}>
      <View style={[styles.field, { backgroundColor: colors.layout, borderColor }]}>
        <TextInput
          ref={ref}
          value={value}
          onChangeText={onChangeText}
          placeholder={placeholder}
          placeholderTextColor={colors.foregroundMuted}
          secureTextEntry={secure && !revealed}
          autoCapitalize="none"
          autoCorrect={false}
          keyboardType={keyboardType}
          textContentType={textContentType}
          autoComplete={autoComplete}
          returnKeyType={returnKeyType}
          submitBehavior={returnKeyType === 'next' ? 'submit' : 'blurAndSubmit'}
          onSubmitEditing={onSubmit}
          onFocus={() => setFocused(true)}
          onBlur={() => setFocused(false)}
          selectionColor={colors.foreground}
          cursorColor={colors.foreground}
          style={[styles.input, { color: colors.foreground }]}
        />
        {secure ? (
          <PressableScale
            onPress={() => setRevealed((v) => !v)}
            accessibilityRole="button"
            accessibilityLabel={revealed ? 'Hide password' : 'Show password'}
            hitSlop={6}
            style={styles.reveal}>
            <KitIcon name={revealed ? 'eye' : 'icon-eye-off'} size={16} color={colors.foregroundMuted} />
          </PressableScale>
        ) : null}
      </View>
      {error ? (
        <Animated.View entering={FadeIn.duration(220)} exiting={FadeOut.duration(160)}>
          <AppText variant="xs" color={colors.destructive} style={{ paddingHorizontal: Spacing.xs }}>
            {error}
          </AppText>
        </Animated.View>
      ) : null}
    </View>
  );
});

// MARK: - Code input

/**
 * Row of single-digit boxes backed by one hidden text field.
 *
 * Typing fills boxes left to right (auto-advance), backspace walks back and
 * pasted codes are filtered to digits and trimmed to `length`.
 */
export function CodeInput({
  code,
  onChange,
  length = AuthValidation.codeLength,
  hasError = false,
  shakeKey = 0,
}: {
  code: string;
  onChange: (code: string) => void;
  length?: number;
  hasError?: boolean;
  /** Changing this value plays the error shake. */
  shakeKey?: number;
}) {
  const input = useRef<TextInputRef>(null);
  const [focused, setFocused] = useState(false);
  const shake = useSharedValue(0);

  useEffect(() => {
    const timer = setTimeout(() => input.current?.focus(), 450);
    return () => clearTimeout(timer);
  }, []);

  useEffect(() => {
    if (shakeKey === 0) return;
    shake.value = withSequence(
      withTiming(8, { duration: 50 }),
      withTiming(-8, { duration: 50 }),
      withTiming(8, { duration: 50 }),
      withTiming(-8, { duration: 50 }),
      withTiming(8, { duration: 50 }),
      withSpring(0, Motion.spring),
    );
  }, [shakeKey, shake]);

  const shakeStyle = useAnimatedStyle(() => ({ transform: [{ translateX: shake.value }] }));

  const handleChange = (value: string) => {
    const digits = value.replace(/[^0-9]/g, '').slice(0, length);
    if (digits.length !== code.length) Haptics.selectionAsync().catch(() => {});
    onChange(digits);
  };

  return (
    <Pressable onPress={() => input.current?.focus()} accessibilityLabel="Verification code">
      <Animated.View style={[styles.codeRow, shakeStyle]}>
        <TextInput
          ref={input}
          value={code}
          onChangeText={handleChange}
          keyboardType="number-pad"
          textContentType="oneTimeCode"
          autoComplete={Platform.OS === 'android' ? 'sms-otp' : 'one-time-code'}
          maxLength={length}
          caretHidden
          onFocus={() => setFocused(true)}
          onBlur={() => setFocused(false)}
          style={styles.hiddenInput}
        />
        {Array.from({ length }, (_, i) => (
          <CodeBox
            key={i}
            digit={code[i]}
            active={focused && i === Math.min(code.length, length - 1)}
            hasError={hasError}
          />
        ))}
      </Animated.View>
    </Pressable>
  );
}

function CodeBox({ digit, active, hasError }: { digit?: string; active: boolean; hasError: boolean }) {
  const colors = useColors();
  const scale = useSharedValue(1);
  useEffect(() => {
    scale.value = withSpring(active ? 1.06 : 1, Motion.spring);
  }, [active, scale]);
  const animated = useAnimatedStyle(() => ({ transform: [{ scale: scale.value }] }));
  const borderColor = hasError ? colors.destructive : active ? colors.fg(0.6) : 'transparent';
  return (
    <Animated.View style={[styles.codeBox, { backgroundColor: colors.layout, borderColor }, animated]}>
      {digit ? (
        <Animated.Text key={digit} entering={scaleIn(0.5, Motion.pop)} style={[styles.codeDigit, { color: colors.foreground }]}>
          {digit}
        </Animated.Text>
      ) : null}
    </Animated.View>
  );
}

// MARK: - Terms

/** "By signing up you'll be accepted our terms and policies." with a tappable link. */
export function TermsNotice({ onOpen }: { onOpen: () => void }) {
  const colors = useColors();
  return (
    <Text style={[styles.terms, { color: colors.fg(0.5) }]}>
      {"By signing up you'll be accepted\nour "}
      <Text onPress={onOpen} accessibilityRole="link" style={{ textDecorationLine: 'underline' }}>
        terms and policies.
      </Text>
    </Text>
  );
}

const termsSections = [
  { title: 'Terms of use', body: 'Replace this text with your terms of use. It is shown from the sign-in screens.' },
  { title: 'Privacy policy', body: 'Replace this text with your privacy policy. Describe what data the app collects and why.' },
  { title: 'Content', body: 'Describe how audiobooks, subscriptions and user-generated content are handled.' },
];

/** Sheet with placeholder legal copy. Replace the text with your own policies. */
export function TermsSheet({ visible, onClose }: { visible: boolean; onClose: () => void }) {
  const colors = useColors();
  return (
    <Sheet visible={visible} onClose={onClose} detents={['medium', 'large']}>
      <View style={{ flex: 1 }}>
        <View style={styles.sheetBar}>
          <AppText variant="lgMedium" style={{ fontWeight: '600' }}>
            Terms and policies
          </AppText>
          <Pressable onPress={onClose} accessibilityRole="button" hitSlop={8} style={styles.sheetDone}>
            {({ pressed }) => (
              <AppText variant="lgMedium" style={{ opacity: pressed ? 0.5 : 1 }}>
                Done
              </AppText>
            )}
          </Pressable>
        </View>
        <ScrollView contentContainerStyle={{ padding: Spacing.md, gap: Spacing.md }}>
          {termsSections.map((section) => (
            <View key={section.title} style={{ gap: Spacing.xs }}>
              <AppText variant="xlSemibold">{section.title}</AppText>
              <AppText variant="base" color={colors.foregroundMuted}>
                {section.body}
              </AppText>
            </View>
          ))}
        </ScrollView>
      </View>
    </Sheet>
  );
}

const styles = StyleSheet.create({
  card: {
    paddingTop: 56,
    paddingHorizontal: Spacing.md,
    paddingBottom: Spacing.md,
    borderRadius: 28,
    borderCurve: 'continuous',
    borderWidth: 0.5,
    overflow: 'hidden',
  },
  header: { gap: Spacing.sm, alignItems: 'center' },
  headerTitle: { fontSize: 20, fontWeight: '500', textAlign: 'center' },
  headerMessage: { fontSize: 13, lineHeight: 17, textAlign: 'center' },
  primary: {
    height: 48,
    borderRadius: 24,
    paddingHorizontal: 28,
    alignSelf: 'stretch',
    alignItems: 'center',
    justifyContent: 'center',
  },
  primaryLabel: { fontSize: 14, fontWeight: '500' },
  textButton: { height: 40, alignSelf: 'stretch', alignItems: 'center', justifyContent: 'center' },
  textButtonLabel: { fontSize: 13, fontWeight: '500' },
  social: {
    height: 48,
    borderRadius: 24,
    paddingHorizontal: 28,
    flexDirection: 'row',
    alignItems: 'center',
    justifyContent: 'center',
    gap: Spacing.xs,
  },
  field: {
    height: 40,
    flexDirection: 'row',
    alignItems: 'center',
    gap: Spacing.xs,
    paddingHorizontal: Spacing.sm,
    borderRadius: Radius.md,
    borderCurve: 'continuous',
    borderWidth: 1,
    shadowColor: '#0B0C0E',
    shadowOpacity: 0.02,
    shadowRadius: 2,
    shadowOffset: { width: 0, height: 1 },
  },
  input: { flex: 1, fontSize: 14, height: 40, paddingVertical: 0 },
  reveal: { width: 28, height: 28, alignItems: 'center', justifyContent: 'center' },
  codeRow: { flexDirection: 'row', justifyContent: 'center', gap: Spacing.md },
  hiddenInput: { position: 'absolute', width: 1, height: 1, opacity: 0.01, left: 0, top: 0 },
  codeBox: {
    width: 48,
    height: 48,
    borderRadius: Radius.md,
    borderCurve: 'continuous',
    borderWidth: 1.5,
    alignItems: 'center',
    justifyContent: 'center',
  },
  codeDigit: { fontSize: 18, fontWeight: '500' },
  terms: { fontSize: 12, lineHeight: 16, textAlign: 'center' },
  sheetBar: { height: 56, alignItems: 'center', justifyContent: 'center', paddingHorizontal: Spacing.md },
  sheetDone: { position: 'absolute', right: Spacing.md, top: 0, bottom: 0, justifyContent: 'center' },
});
