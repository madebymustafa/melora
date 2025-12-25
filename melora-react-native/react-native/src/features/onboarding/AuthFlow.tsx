import * as Haptics from 'expo-haptics';
import { useRef, useState } from 'react';
import { KeyboardAvoidingView, Platform, StyleSheet, Text, View } from 'react-native';
import Animated, { LinearTransition } from 'react-native-reanimated';
import { useSafeAreaInsets } from 'react-native-safe-area-context';

import { Spacing, useColors } from '@/theme';
import { Appear, KitIcon, Motion, PressableScale } from '@/ui';

import {
  AuthCard,
  AuthField,
  AuthHeader,
  AuthPrimaryButton,
  AuthTextButton,
  CodeInput,
  SocialSignInButton,
  TermsNotice,
  TermsSheet,
  type TextInputRef,
} from './authComponents';
import { AuthValidation } from './authValidation';
import { scaleIn } from './motion';
import { SplashScreen } from './SplashScreen';

export type AuthFlowProps = { onFinish: () => void };

/** Steps of the sign-in flow, in navigation order. */
type AuthStep = 'welcome' | 'signIn' | 'forgotPassword' | 'enterCode' | 'newPassword';

const SIGN_IN_MESSAGE = 'Listen, read, and share, all in one place, with your books, badges, and friends.';

const errorHaptic = () => Haptics.notificationAsync(Haptics.NotificationFeedbackType.Error).catch(() => {});

/**
 * Entry point of the authentication flow.
 *
 * The splash artwork sits dimmed behind a card whose content morphs between
 * steps: welcome, email sign-in, forgot password, code verification and new
 * password. All validation is local; `onFinish` is called after a successful sign-in.
 */
export function AuthFlow({ onFinish }: AuthFlowProps) {
  const colors = useColors();
  const insets = useSafeAreaInsets();
  const [step, setStep] = useState<AuthStep>('welcome');
  const [email, setEmail] = useState('');
  const [showTerms, setShowTerms] = useState(false);
  const [notice, setNotice] = useState<string | null>(null);

  const go = (next: AuthStep) => {
    Haptics.selectionAsync().catch(() => {});
    setStep(next);
  };
  const openTerms = () => setShowTerms(true);
  const bottom = Platform.OS === 'android' ? insets.bottom + Spacing.md : Spacing.md;

  return (
    <View style={[styles.screen, { backgroundColor: colors.background }]}>
      {/* The splash artwork, dimmed behind the card as in the design. */}
      <SplashScreen style={[StyleSheet.absoluteFill, { transform: [{ translateY: -20 }] }]} />
      <View
        pointerEvents="none"
        style={[StyleSheet.absoluteFill, { backgroundColor: 'rgb(10,10,10)', opacity: colors.isDark ? 0.8 : 0.5 }]}
      />

      <KeyboardAvoidingView behavior="padding" style={styles.keyboard} pointerEvents="box-none">
        <Appear delay={100} scale={0.96} offset={40} style={{ paddingHorizontal: Spacing.md, paddingBottom: bottom }}>
          <Animated.View layout={LinearTransition.springify().dampingRatio(Motion.spring.dampingRatio).duration(Motion.spring.duration)}>
            <AuthCard>
              <Animated.View key={step} entering={scaleIn(0.96)}>
                {step === 'welcome' && <WelcomeStep onEmail={() => go('signIn')} onFinish={onFinish} onTerms={openTerms} />}
                {step === 'signIn' && (
                  <SignInStep
                    email={email}
                    setEmail={setEmail}
                    notice={notice}
                    onForgot={() => go('forgotPassword')}
                    onBack={() => go('welcome')}
                    onFinish={onFinish}
                    onTerms={openTerms}
                  />
                )}
                {step === 'forgotPassword' && (
                  <ForgotPasswordStep email={email} setEmail={setEmail} onSend={() => go('enterCode')} onCancel={() => go('signIn')} />
                )}
                {step === 'enterCode' && <EnterCodeStep onVerify={() => go('newPassword')} onCancel={() => go('signIn')} />}
                {step === 'newPassword' && (
                  <NewPasswordStep
                    onDone={() => {
                      setNotice('Password updated. Sign in with your new password.');
                      go('signIn');
                    }}
                    onBack={() => go('enterCode')}
                  />
                )}
              </Animated.View>
            </AuthCard>
          </Animated.View>
        </Appear>
      </KeyboardAvoidingView>

      <TermsSheet visible={showTerms} onClose={() => setShowTerms(false)} />
    </View>
  );
}

// MARK: - Welcome

function WelcomeStep({ onEmail, onFinish, onTerms }: { onEmail: () => void; onFinish: () => void; onTerms: () => void }) {
  const colors = useColors();
  return (
    <View style={styles.stack}>
      <Appear delay={50}>
        <AuthHeader title="Sign in" message={SIGN_IN_MESSAGE} />
      </Appear>

      <Appear delay={130} style={styles.centerGroup}>
        <SocialSignInButton onSuccess={onFinish} />
        <TermsNotice onOpen={onTerms} />
      </Appear>

      <Appear delay={210} style={{ gap: 20, alignItems: 'center' }}>
        <View style={styles.orRow}>
          <View style={[styles.rule, { backgroundColor: colors.border }]} />
          <Text style={[styles.or, { color: colors.fg(0.7) }]}>or</Text>
          <View style={[styles.rule, { backgroundColor: colors.border }]} />
        </View>
        <PressableScale onPress={onEmail} accessibilityRole="button" style={{ alignSelf: 'stretch', alignItems: 'center' }}>
          <Text style={[styles.emailLink, { color: colors.fg(0.7) }]}>SIGN IN WITH EMAIL</Text>
        </PressableScale>
      </Appear>
    </View>
  );
}

// MARK: - Sign in with email

function SignInStep({
  email,
  setEmail,
  notice,
  onForgot,
  onBack,
  onFinish,
  onTerms,
}: {
  email: string;
  setEmail: (value: string) => void;
  notice: string | null;
  onForgot: () => void;
  onBack: () => void;
  onFinish: () => void;
  onTerms: () => void;
}) {
  const colors = useColors();
  const [password, setPassword] = useState('');
  const [emailError, setEmailError] = useState<string | null>(null);
  const [passwordError, setPasswordError] = useState<string | null>(null);
  const passwordRef = useRef<TextInputRef>(null);

  const submit = () => {
    const nextEmailError = AuthValidation.isValidEmail(email) ? null : 'Enter a valid email address.';
    const nextPasswordError = password.length === 0 ? 'Enter your password.' : null;
    setEmailError(nextEmailError);
    setPasswordError(nextPasswordError);
    if (!nextEmailError && !nextPasswordError) {
      passwordRef.current?.blur();
      onFinish();
    } else {
      errorHaptic();
    }
  };

  return (
    <View style={styles.stack}>
      <Appear delay={50}>
        <AuthHeader title="Sign in" message={SIGN_IN_MESSAGE} />
      </Appear>

      {notice ? (
        <Appear delay={80} spring={Motion.pop} style={styles.notice}>
          <KitIcon name="checkmark.circle.fill" size={14} color={colors.successBright} />
          <Text style={[styles.noticeText, { color: colors.successBright }]}>{notice}</Text>
        </Appear>
      ) : null}

      <Appear delay={130} style={{ gap: Spacing.lg }}>
        <AuthField
          placeholder="Email"
          value={email}
          onChangeText={setEmail}
          error={emailError}
          keyboardType="email-address"
          textContentType="username"
          autoComplete="email"
          onSubmit={() => passwordRef.current?.focus()}
        />
        <View style={{ gap: Spacing.sm }}>
          <AuthField
            ref={passwordRef}
            placeholder="Password"
            value={password}
            onChangeText={setPassword}
            secure
            error={passwordError}
            textContentType="password"
            autoComplete="current-password"
            returnKeyType="go"
            onSubmit={submit}
          />
          <PressableScale onPress={onForgot} accessibilityRole="button" style={{ alignSelf: 'flex-end' }}>
            <Text style={[styles.forgot, { color: colors.fg(0.8) }]}>Forgot password?</Text>
          </PressableScale>
        </View>
      </Appear>

      <Appear delay={210} style={styles.centerGroup}>
        <AuthPrimaryButton title="Sign in" onPress={submit} />
        <TermsNotice onOpen={onTerms} />
      </Appear>

      <Appear delay={290}>
        <AuthTextButton title="Back" onPress={onBack} />
      </Appear>
    </View>
  );
}

// MARK: - Forgot password

function ForgotPasswordStep({
  email,
  setEmail,
  onSend,
  onCancel,
}: {
  email: string;
  setEmail: (value: string) => void;
  onSend: () => void;
  onCancel: () => void;
}) {
  const [emailError, setEmailError] = useState<string | null>(null);

  const submit = () => {
    if (!AuthValidation.isValidEmail(email)) {
      setEmailError('Enter a valid email address.');
      errorHaptic();
      return;
    }
    setEmailError(null);
    onSend();
  };

  return (
    <View style={styles.stack}>
      <Appear delay={50}>
        <AuthHeader title="Forgot password" message="Please enter your email and we'll send you a 4-digit code." />
      </Appear>

      <Appear delay={130}>
        <AuthField
          placeholder="Email"
          value={email}
          onChangeText={setEmail}
          error={emailError}
          keyboardType="email-address"
          textContentType="emailAddress"
          autoComplete="email"
          returnKeyType="send"
          onSubmit={submit}
        />
      </Appear>

      <Appear delay={210} style={{ gap: Spacing.lg }}>
        <AuthPrimaryButton title="Get 4-digit code" onPress={submit} />
        <AuthTextButton title="Cancel" onPress={onCancel} />
      </Appear>
    </View>
  );
}

// MARK: - Enter code

/** Any complete code is accepted in this mock flow. */
function EnterCodeStep({ onVerify, onCancel }: { onVerify: () => void; onCancel: () => void }) {
  const [code, setCode] = useState('');
  const [hasError, setHasError] = useState(false);
  const [shakeKey, setShakeKey] = useState(0);

  const verify = () => {
    if (code.length === AuthValidation.codeLength) {
      onVerify();
    } else {
      setHasError(true);
      setShakeKey((k) => k + 1);
      errorHaptic();
    }
  };

  return (
    <View style={styles.stack}>
      <Appear delay={50}>
        <AuthHeader title="Enter code" message="Check your email for the 4-digit code." />
      </Appear>

      <Appear delay={130}>
        <CodeInput
          code={code}
          onChange={(value) => {
            setCode(value);
            setHasError(false);
          }}
          hasError={hasError}
          shakeKey={shakeKey}
        />
      </Appear>

      <Appear delay={210} style={{ gap: Spacing.lg }}>
        <AuthPrimaryButton title="Verify" onPress={verify} />
        <AuthTextButton title="Cancel" onPress={onCancel} />
      </Appear>
    </View>
  );
}

// MARK: - New password

function NewPasswordStep({ onDone, onBack }: { onDone: () => void; onBack: () => void }) {
  const [password, setPassword] = useState('');
  const [confirmation, setConfirmation] = useState('');
  const [passwordError, setPasswordError] = useState<string | null>(null);
  const [confirmError, setConfirmError] = useState<string | null>(null);
  const confirmRef = useRef<TextInputRef>(null);

  const submit = () => {
    const nextPasswordError = AuthValidation.passwordIssue(password);
    const nextConfirmError = confirmation === password ? null : "Passwords don't match.";
    setPasswordError(nextPasswordError);
    setConfirmError(nextConfirmError);
    if (!nextPasswordError && !nextConfirmError) {
      confirmRef.current?.blur();
      onDone();
    } else {
      errorHaptic();
    }
  };

  return (
    <View style={styles.stack}>
      <Appear delay={50}>
        <AuthHeader title="Create password" message="Enter and confirm your new password." />
      </Appear>

      <View style={{ gap: Spacing.lg }}>
        <Appear delay={130}>
          <AuthField
            placeholder="New password"
            value={password}
            onChangeText={setPassword}
            secure
            error={passwordError}
            textContentType="newPassword"
            autoComplete="new-password"
            onSubmit={() => confirmRef.current?.focus()}
          />
        </Appear>
        <Appear delay={210}>
          <AuthField
            ref={confirmRef}
            placeholder="Confirm new password"
            value={confirmation}
            onChangeText={setConfirmation}
            secure
            error={confirmError}
            textContentType="newPassword"
            autoComplete="new-password"
            returnKeyType="done"
            onSubmit={submit}
          />
        </Appear>
      </View>

      <Appear delay={290} style={{ gap: Spacing.lg }}>
        <AuthPrimaryButton title="Change Password" onPress={submit} />
        <AuthTextButton title="Back" onPress={onBack} />
      </Appear>
    </View>
  );
}

const styles = StyleSheet.create({
  screen: { flex: 1 },
  keyboard: { flex: 1, justifyContent: 'flex-end' },
  stack: { gap: 36 },
  centerGroup: { gap: Spacing.lg, alignItems: 'center' },
  orRow: { width: 200, flexDirection: 'row', alignItems: 'center', gap: Spacing.sm },
  rule: { flex: 1, height: 0.5 },
  or: { fontSize: 12, fontWeight: '500' },
  emailLink: { fontSize: 11, fontWeight: '500' },
  notice: { flexDirection: 'row', alignItems: 'center', justifyContent: 'center', gap: 6 },
  noticeText: { fontSize: 13, textAlign: 'center', flexShrink: 1 },
  forgot: { fontSize: 12 },
});
