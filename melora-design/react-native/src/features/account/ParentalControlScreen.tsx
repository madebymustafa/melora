import * as Haptics from 'expo-haptics';
import { useRef, useState, type ComponentRef } from 'react';
import { Text, TextInput, View } from 'react-native';

import { useStoredState } from '@/core/storage';
import { nav } from '@/navigation/nav';
import { AppSlider, AppText, PressableScale, ScreenHeader, ScreenScroll, textStyle } from '@/ui';
import { Radius, Spacing, useColors } from '@/theme';

import { CapsuleButton, Hairline } from './components';

/** Parental controls: set a four-digit PIN and a daily listening limit. */
export function ParentalControlScreen() {
  const colors = useColors();
  const [storedPin, setStoredPin] = useStoredState('kids.pin', '');
  const [storedMinutes, setStoredMinutes] = useStoredState('kids.minutesPerDay', 20);
  const [pin, setPin] = useState(storedPin);
  const [minutes, setMinutes] = useState(storedMinutes);
  const inputRef = useRef<ComponentRef<typeof TextInput>>(null);
  const lastTick = useRef(minutes);

  return (
    <>
      <ScreenHeader title="Parental Controls" />
      <ScreenScroll keyboardShouldPersistTaps="handled" contentContainerStyle={{ padding: Spacing.md, gap: Spacing.lg }}>
        <View style={{ alignItems: 'center', gap: Spacing.md }}>
          <AppText variant="sm" color={colors.fg(0.7)}>
            Set PIN
          </AppText>
          <PressableScale onPress={() => inputRef.current?.focus()} pressedScale={1} accessibilityLabel="Set PIN">
            <View style={{ flexDirection: 'row', gap: Spacing.sm }}>
              {[0, 1, 2, 3].map((index) => (
                <View key={index} style={{ width: 48, height: 48, borderRadius: Radius.md, borderCurve: 'continuous', backgroundColor: colors.cardInner, alignItems: 'center', justifyContent: 'center' }}>
                  <AppText variant="lgMedium">{index < pin.length ? pin[index] : ''}</AppText>
                </View>
              ))}
            </View>
            <TextInput
              ref={inputRef}
              value={pin}
              onChangeText={(value) => setPin(value.replace(/\D/g, '').slice(0, 4))}
              keyboardType="number-pad"
              maxLength={4}
              caretHidden
              style={[textStyle.base, { position: 'absolute', left: 0, right: 0, top: 0, bottom: 0, opacity: 0.02 }]}
            />
          </PressableScale>
        </View>

        <Hairline />

        <View style={{ gap: Spacing.xs }}>
          <View style={{ flexDirection: 'row', justifyContent: 'space-between' }}>
            <AppText variant="sm" color={colors.fg(0.9)}>
              Minutes per Day
            </AppText>
            <AppText variant="sm" color={colors.fg(0.9)}>{`${Math.round(minutes)}min`}</AppText>
          </View>
          <AppSlider
            value={minutes}
            min={5}
            max={180}
            step={5}
            onValueChange={(value) => {
              setMinutes(value);
              if (Math.round(value) !== lastTick.current) {
                lastTick.current = Math.round(value);
                Haptics.selectionAsync().catch(() => {});
              }
            }}
          />
          <View style={{ flexDirection: 'row', justifyContent: 'space-between' }}>
            <Text style={{ fontSize: 14 }}>{'\u{1F40C}'}</Text>
            <Text style={{ fontSize: 14 }}>{'\u{1F9E0}'}</Text>
          </View>
        </View>

        <View style={{ gap: Spacing.sm, alignItems: 'center' }}>
          <CapsuleButton
            title="Done"
            onPress={() => {
              setStoredPin(pin);
              setStoredMinutes(Math.round(minutes));
              nav.back();
            }}
          />
          <PressableScale onPress={nav.back} accessibilityRole="button" style={{ height: 40, justifyContent: 'center', paddingHorizontal: Spacing.md }}>
            <AppText variant="smMedium">Cancel</AppText>
          </PressableScale>
        </View>
      </ScreenScroll>
    </>
  );
}
