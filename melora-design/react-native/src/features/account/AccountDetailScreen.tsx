import * as Haptics from 'expo-haptics';
import { router } from 'expo-router';
import { useRef, useState, type ComponentRef } from 'react';
import { Alert, TextInput, View } from 'react-native';

import { repo } from '@/core/repository';
import { setFlag } from '@/core/settings';
import { Appear, AppText, KitIcon, Motion, PressableScale, ScreenHeader, ScreenScroll, textStyle } from '@/ui';
import { Spacing, p3, useColors } from '@/theme';

import { AccountCard, Hairline } from './components';

export type AccountDetailScreenProps = Record<string, never>;

/** Edit name and email, change password, delete account. */
export function AccountDetailScreen(_props: AccountDetailScreenProps) {
  const colors = useColors();
  const [name, setName] = useState(repo.user.name);
  const [email, setEmail] = useState('hello@example.com');
  const nameRef = useRef<ComponentRef<typeof TextInput>>(null);
  const emailRef = useRef<ComponentRef<typeof TextInput>>(null);
  const destructiveTint = colors.isDark ? p3(1, 0.27, 0.25, 0.14) : p3(0.9, 0.16, 0.16, 0.14);

  const confirmDelete = () => {
    Haptics.notificationAsync(Haptics.NotificationFeedbackType.Warning).catch(() => {});
    Alert.alert('Delete your account?', 'All your data will be permanently removed.', [
      {
        text: 'Delete Account',
        style: 'destructive',
        onPress: () => {
          setFlag('isSignedIn', false);
          router.replace('/');
        },
      },
      { text: 'Cancel', style: 'cancel' },
    ]);
  };

  const field = (title: string, value: string, onChange: (v: string) => void, ref: typeof nameRef, isEmail: boolean) => (
    <PressableScale onPress={() => ref.current?.focus()} pressedScale={1} style={{ flexDirection: 'row', alignItems: 'center', gap: Spacing.sm, minHeight: 48 }}>
      <AppText variant="base" color={colors.fg(0.7)}>
        {title}
      </AppText>
      <TextInput
        ref={ref}
        value={value}
        onChangeText={onChange}
        textAlign="right"
        placeholderTextColor={colors.fg(0.4)}
        selectionColor={colors.foreground}
        textContentType={isEmail ? 'emailAddress' : 'name'}
        keyboardType={isEmail ? 'email-address' : 'default'}
        autoCapitalize={isEmail ? 'none' : 'words'}
        autoCorrect={!isEmail}
        returnKeyType="done"
        style={[textStyle.base, { flex: 1, color: colors.foregroundMuted, paddingVertical: 0 }]}
      />
    </PressableScale>
  );

  return (
    <>
      <ScreenHeader title="Account" />
      <ScreenScroll keyboardShouldPersistTaps="handled" contentContainerStyle={{ paddingHorizontal: Spacing.md, paddingVertical: Spacing.sm, gap: 48 }}>
        <Appear delay={0}>
          <AccountCard>
            <View style={{ paddingHorizontal: Spacing.md }}>
              {field('Name', name, setName, nameRef, false)}
              <Hairline />
              {field('Email', email, setEmail, emailRef, true)}
              <Hairline />
              <PressableScale
                onPress={() => router.push('/account-change-password')}
                accessibilityRole="button"
                pressedScale={0.98}
                style={{ flexDirection: 'row', alignItems: 'center', justifyContent: 'space-between', minHeight: 48 }}>
                <AppText variant="base" color={colors.fg(0.7)}>
                  Change Password
                </AppText>
                <KitIcon name="lucide-chevron-right" size={20} color={colors.fg(0.7)} />
              </PressableScale>
            </View>
          </AccountCard>
        </Appear>

        <Appear delay={Motion.stagger}>
          <AccountCard>
            <View style={{ padding: Spacing.md, gap: Spacing.sm, alignItems: 'flex-start' }}>
              <AppText variant="xs" color={colors.foregroundMuted}>
                Permanently remove your account and all data. This action cannot be undone.
              </AppText>
              <PressableScale
                onPress={confirmDelete}
                accessibilityRole="button"
                style={{ height: 36, paddingHorizontal: Spacing.md, borderRadius: 18, backgroundColor: destructiveTint, justifyContent: 'center' }}>
                <AppText variant="smMedium" color={colors.destructive}>
                  Delete Account
                </AppText>
              </PressableScale>
            </View>
          </AccountCard>
        </Appear>
      </ScreenScroll>
    </>
  );
}
