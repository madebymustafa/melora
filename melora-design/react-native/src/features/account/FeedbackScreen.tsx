import { Image } from 'expo-image';
import * as Haptics from 'expo-haptics';
import * as ImagePicker from 'expo-image-picker';
import { useState } from 'react';
import { Keyboard, Text, TextInput, View } from 'react-native';
import Animated, { FadeIn, FadeOut } from 'react-native-reanimated';

import { Appear, AppText, Glass, HeaderIconButton, KitIcon, Motion, PrimaryButton, PressableScale, ScreenHeader, ScreenScroll, textStyle } from '@/ui';
import { Radius, Spacing, p3, useColors } from '@/theme';

import { CapsuleButton, OptionField } from './components';

export type FeedbackScreenProps = { onClose: () => void };

const CATEGORIES = ['Idea', 'Bug', 'Content', 'Audio', 'Other'] as const;
type Category = (typeof CATEGORIES)[number];

const MOODS = [
  { emoji: '\u{1F621}', label: 'Terrible' },
  { emoji: '\u{1F615}', label: 'Bad' },
  { emoji: '\u{1F610}', label: 'Okay' },
  { emoji: '\u{1F642}', label: 'Good' },
  { emoji: '\u{1F60D}', label: 'Love it' },
];

/** Feedback sheet: mood, category, message and optional screenshot, with a success state. */
export function FeedbackScreen({ onClose }: FeedbackScreenProps) {
  const colors = useColors();
  const [category, setCategory] = useState<Category | null>(null);
  const [categoryOpen, setCategoryOpen] = useState(false);
  const [mood, setMood] = useState<number | null>(null);
  const [message, setMessage] = useState('');
  const [screenshot, setScreenshot] = useState<string | null>(null);
  const [isSent, setIsSent] = useState(false);
  const [editing, setEditing] = useState(false);

  const canSend = mood != null || message.trim().length > 0;

  const pickScreenshot = async () => {
    const result = await ImagePicker.launchImageLibraryAsync({ mediaTypes: ['images'], quality: 0.8 });
    if (!result.canceled && result.assets[0]) setScreenshot(result.assets[0].uri);
  };

  const send = () => {
    Keyboard.dismiss();
    Haptics.notificationAsync(Haptics.NotificationFeedbackType.Success).catch(() => {});
    setIsSent(true);
  };

  return (
    <View style={{ flex: 1, backgroundColor: colors.background }}>
      <ScreenHeader title="Help us improve" right={<HeaderIconButton icon="xmark" accessibilityLabel="Close" onPress={onClose} />} />
      {isSent ? (
        <Animated.View entering={FadeIn.duration(Motion.smooth)} exiting={FadeOut} style={{ flex: 1, padding: Spacing.md, alignItems: 'center', gap: Spacing.md }}>
          <View style={{ flex: 1, alignItems: 'center', justifyContent: 'center', gap: Spacing.md }}>
            <Appear spring={Motion.pop}>
              <View
                style={{
                  width: 96,
                  height: 96,
                  borderRadius: 48,
                  backgroundColor: colors.isDark ? p3(0.05, 0.45, 0.31) : p3(0, 0.62, 0.42),
                  borderWidth: 2,
                  borderColor: colors.success,
                  alignItems: 'center',
                  justifyContent: 'center',
                }}>
                <KitIcon name="lucide-check" size={40} color="#FFFFFF" />
              </View>
            </Appear>
            <Appear delay={Motion.stagger}>
              <AppText variant="title">Thank you!</AppText>
            </Appear>
            <Appear delay={Motion.stagger * 2}>
              <AppText variant="base" color={colors.foregroundMuted} style={{ textAlign: 'center' }}>
                Your feedback helps us make the app better.
              </AppText>
            </Appear>
          </View>
          <Appear delay={Motion.stagger * 3} style={{ width: '100%' }}>
            <PrimaryButton title="Done" onPress={onClose} />
          </Appear>
        </Animated.View>
      ) : (
        <ScreenScroll keyboardShouldPersistTaps="handled" contentContainerStyle={{ paddingHorizontal: Spacing.md, paddingVertical: Spacing.sm, gap: Spacing.lg }}>
          <Appear delay={0}>
            <View style={{ alignItems: 'center', gap: Spacing.md, paddingTop: Spacing.xs }}>
              <Glass tint={colors.isDark ? p3(0.2, 0.8, 0.5, 0.25) : p3(0.05, 0.65, 0.4, 0.25)} style={{ width: 96, height: 96, borderRadius: 48, alignItems: 'center', justifyContent: 'center' }}>
                <Text style={{ fontSize: 56 }}>{mood != null ? MOODS[mood].emoji : '\u{1F4AC}'}</Text>
              </Glass>
              <AppText variant="lgMedium">How was your experience?</AppText>
              <AppText variant="base" color={colors.fg(0.7)} style={{ textAlign: 'center' }}>
                {"Share your thoughts, ideas, or issues, we'd love to hear from you."}
              </AppText>
              <View style={{ flexDirection: 'row', gap: Spacing.xs }}>
                {MOODS.map((item, index) => {
                  const selected = mood === index;
                  const dim = mood != null && !selected;
                  return (
                    <PressableScale
                      key={item.label}
                      onPress={() => {
                        Haptics.selectionAsync().catch(() => {});
                        setMood(index);
                      }}
                      accessibilityRole="button"
                      accessibilityLabel={item.label}
                      accessibilityState={{ selected }}
                      pressedScale={0.96}
                      style={{
                        flex: 1,
                        alignItems: 'center',
                        gap: 4,
                        paddingVertical: Spacing.xs,
                        borderRadius: Radius.md,
                        borderCurve: 'continuous',
                        backgroundColor: selected ? colors.cardInner : 'transparent',
                      }}>
                      <Text style={{ fontSize: 30, opacity: dim ? 0.55 : 1, transform: [{ scale: selected ? 1.18 : 1 }] }}>{item.emoji}</Text>
                      <AppText variant="xs" color={selected ? colors.foreground : colors.fg(0.6)} numberOfLines={1} adjustsFontSizeToFit minimumFontScale={0.8}>
                        {item.label}
                      </AppText>
                    </PressableScale>
                  );
                })}
              </View>
            </View>
          </Appear>

          <Appear delay={Motion.stagger}>
            <View style={{ gap: Spacing.sm }}>
              <OptionField
                placeholder="Category"
                title="Category"
                value={category}
                options={CATEGORIES}
                onChange={setCategory}
                visible={categoryOpen}
                onOpen={() => setCategoryOpen(true)}
                onClose={() => setCategoryOpen(false)}
              />
              <View
                style={{
                  height: 100,
                  borderRadius: Radius.md,
                  borderCurve: 'continuous',
                  backgroundColor: colors.cardInner,
                  borderWidth: 0.5,
                  borderColor: editing ? colors.fg(0.4) : 'transparent',
                }}>
                <TextInput
                  value={message}
                  onChangeText={setMessage}
                  onFocus={() => setEditing(true)}
                  onBlur={() => setEditing(false)}
                  multiline
                  placeholder="Type your feedback here..."
                  placeholderTextColor={colors.fg(0.7)}
                  selectionColor={colors.foreground}
                  textAlignVertical="top"
                  style={[textStyle.sm, { flex: 1, color: colors.foreground, paddingHorizontal: Spacing.sm, paddingTop: Spacing.sm, paddingBottom: Spacing.xs }]}
                />
              </View>
              <PressableScale
                onPress={pickScreenshot}
                accessibilityRole="button"
                pressedScale={0.98}
                style={{
                  minHeight: 44,
                  borderRadius: Radius.md,
                  borderCurve: 'continuous',
                  borderWidth: 1,
                  borderStyle: 'dashed',
                  borderColor: colors.border,
                  flexDirection: 'row',
                  alignItems: 'center',
                  justifyContent: 'center',
                  gap: Spacing.xs,
                }}>
                {screenshot ? (
                  <Image source={{ uri: screenshot }} style={{ width: 28, height: 28, borderRadius: Radius.sm }} contentFit="cover" />
                ) : (
                  <KitIcon name="lucide-upload" size={16} color={colors.fg(0.9)} />
                )}
                <AppText variant="sm" color={colors.fg(0.9)}>
                  Screenshot upload
                </AppText>
              </PressableScale>
            </View>
          </Appear>

          <Appear delay={Motion.stagger * 2}>
            <CapsuleButton title="Send" height={44} disabled={!canSend} onPress={send} />
          </Appear>
        </ScreenScroll>
      )}
    </View>
  );
}
