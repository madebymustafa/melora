import * as Haptics from 'expo-haptics';
import { useState } from 'react';
import { TextInput, View } from 'react-native';

import { nav } from '@/navigation/nav';
import { AppText, PrimaryButton, ScreenHeader, ScreenScroll, textStyle } from '@/ui';
import { Spacing, useColors } from '@/theme';

import { AccountCard, AccountFootnote, Hairline } from './components';

/** Change-password form (mock). */
export function ChangePasswordScreen() {
  const colors = useColors();
  const [current, setCurrent] = useState('');
  const [next, setNext] = useState('');
  const [confirm, setConfirm] = useState('');
  const isValid = current.length > 0 && next.length >= 8 && next === confirm;

  const secure = (title: string, value: string, onChange: (v: string) => void) => (
    <View style={{ flexDirection: 'row', alignItems: 'center', minHeight: 52, paddingHorizontal: Spacing.md, gap: Spacing.sm }}>
      <AppText variant="base">{title}</AppText>
      <TextInput
        value={value}
        onChangeText={onChange}
        secureTextEntry
        textAlign="right"
        textContentType="password"
        autoCapitalize="none"
        autoCorrect={false}
        selectionColor={colors.foreground}
        style={[textStyle.base, { flex: 1, color: colors.foreground, paddingVertical: 0 }]}
      />
    </View>
  );

  return (
    <>
      <ScreenHeader title="Change Password" />
      <ScreenScroll keyboardShouldPersistTaps="handled" contentContainerStyle={{ padding: Spacing.md, gap: Spacing.md }}>
        <AccountCard>
          {secure('Current', current, setCurrent)}
          <Hairline inset={Spacing.md} />
          {secure('New', next, setNext)}
          <Hairline inset={Spacing.md} />
          {secure('Confirm', confirm, setConfirm)}
        </AccountCard>
        <AccountFootnote>Use at least 8 characters.</AccountFootnote>
        <View style={{ opacity: isValid ? 1 : 0.4 }}>
          <PrimaryButton
            title="Update Password"
            disabled={!isValid}
            onPress={() => {
              Haptics.notificationAsync(Haptics.NotificationFeedbackType.Success).catch(() => {});
              nav.back();
            }}
          />
        </View>
      </ScreenScroll>
    </>
  );
}
