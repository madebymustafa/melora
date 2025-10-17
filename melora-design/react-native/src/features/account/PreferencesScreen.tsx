import * as Brightness from 'expo-brightness';
import * as Haptics from 'expo-haptics';
import { useEffect, useState } from 'react';
import { View } from 'react-native';

import { useAppearance, type AppearanceOption } from '@/core/settings';
import { useStoredState } from '@/core/storage';
import { Appear, AppSlider, AppSwitch, AppText, KitIcon, Motion, PressableScale, ScreenHeader, ScreenScroll, SegmentedControl, Sheet } from '@/ui';
import { Spacing, useColors } from '@/theme';

import { AccountCard, AccountToggleRow, Hairline, OptionList } from './components';

export type PreferencesScreenProps = Record<string, never>;

const APPEARANCES: AppearanceOption[] = ['dark', 'light', 'system'];
const APPEARANCE_TITLES = ['Dark', 'Light', 'System'];
const SKIPS = [10, 15, 30, 45, 60];
const LANGUAGES = ['English', 'Español', 'Deutsch', 'Français', 'Türkçe'];

/** Accent swatches (Tailwind 500 hues), two rows of eight. */
const ACCENTS = [
  '#F43F5E', '#F97316', '#F59E0B', '#EAB308', '#84CC16', '#22C55E', '#10B981', '#14B8A6',
  '#06B6D4', '#0EA5E9', '#3B82F6', '#8B5CF6', '#A855F7', '#D946EF', '#EC4899', '#EF4444',
];

type MenuKind = 'skipForward' | 'skipBackward' | 'language' | null;

/** Appearance, accent, brightness, text size, playback skip, language and download preferences. */
export function PreferencesScreen(_props: PreferencesScreenProps) {
  const colors = useColors();
  const [appearance, setAppearance] = useAppearance();
  const [accentEnabled, setAccentEnabled] = useStoredState('preferences.accentEnabled', true);
  const [accentIndex, setAccentIndex] = useStoredState('preferences.accentIndex', 0);
  const [brightnessAuto, setBrightnessAuto] = useStoredState('preferences.brightnessAuto', true);
  const [brightness, setBrightness] = useStoredState('preferences.brightness', 0.5);
  const [textSize, setTextSize] = useStoredState('preferences.textSize', 0.25);
  const [skipForward, setSkipForward] = useStoredState('playback.skipForward', 15);
  const [skipBackward, setSkipBackward] = useStoredState('playback.skipBackward', 15);
  const [language, setLanguage] = useStoredState('preferences.language', 'English');
  const [mobileData, setMobileData] = useStoredState('downloads.mobileData', false);
  const [menu, setMenu] = useState<MenuKind>(null);

  useEffect(() => {
    if (brightnessAuto) return;
    Brightness.setBrightnessAsync(brightness).catch(() => {});
  }, [brightness, brightnessAuto]);

  const selection = () => Haptics.selectionAsync().catch(() => {});

  const menuRow = (title: string, value: string, kind: Exclude<MenuKind, null>, chevron = false) => (
    <PressableScale onPress={() => setMenu(kind)} accessibilityRole="button" pressedScale={0.98} style={{ minHeight: 48, flexDirection: 'row', alignItems: 'center', gap: Spacing.xs }}>
      <AppText variant="base" color={colors.fg(0.7)}>
        {title}
      </AppText>
      <View style={{ flex: 1 }} />
      <AppText variant="base" color={colors.foregroundMuted}>
        {value}
      </AppText>
      {chevron ? <KitIcon name="lucide-chevron-right" size={20} color={colors.fg(0.7)} /> : null}
    </PressableScale>
  );

  return (
    <>
      <ScreenHeader title="Preferences" />
      <ScreenScroll contentContainerStyle={{ paddingHorizontal: Spacing.md, paddingVertical: Spacing.sm, gap: Spacing.md }}>
        <Appear delay={0}>
          <AccountCard>
            <View style={{ paddingHorizontal: Spacing.md }}>
              {/* Theme */}
              <View style={{ minHeight: 60, flexDirection: 'row', alignItems: 'center', justifyContent: 'space-between' }}>
                <AppText variant="base" color={colors.fg(0.7)}>
                  Theme
                </AppText>
                <SegmentedControl
                  options={APPEARANCE_TITLES}
                  selectedIndex={Math.max(0, APPEARANCES.indexOf(appearance))}
                  onChange={(i) => {
                    selection();
                    setAppearance(APPEARANCES[i]);
                  }}
                  style={{ width: 190 }}
                />
              </View>
              <Hairline />

              {/* Accent */}
              <View style={{ paddingVertical: Spacing.sm, gap: Spacing.sm }}>
                <View style={{ flexDirection: 'row', alignItems: 'center', justifyContent: 'space-between' }}>
                  <AppText variant="base" color={colors.fg(0.7)}>
                    Accent
                  </AppText>
                  <AppSwitch
                    value={accentEnabled}
                    onValueChange={(v) => {
                      selection();
                      setAccentEnabled(v);
                    }}
                  />
                </View>
                <View style={{ gap: Spacing.sm, opacity: accentEnabled ? 1 : 0.4 }} pointerEvents={accentEnabled ? 'auto' : 'none'}>
                  {[0, 1].map((row) => (
                    <View key={row} style={{ flexDirection: 'row', justifyContent: 'space-between' }}>
                      {ACCENTS.slice(row * 8, row * 8 + 8).map((hex, col) => {
                        const index = row * 8 + col;
                        const selected = accentIndex === index;
                        return (
                          <PressableScale
                            key={hex}
                            onPress={() => {
                              selection();
                              setAccentIndex(index);
                            }}
                            accessibilityRole="button"
                            accessibilityState={{ selected }}
                            style={{ width: 28, height: 28, borderRadius: 14, backgroundColor: hex, alignItems: 'center', justifyContent: 'center' }}>
                            {selected ? (
                              <>
                                <KitIcon name="lucide-check" size={16} color="#FFFFFF" />
                                <View
                                  pointerEvents="none"
                                  style={{ position: 'absolute', left: -3, top: -3, right: -3, bottom: -3, borderRadius: 17, borderWidth: 1.5, borderColor: 'rgba(255,255,255,0.8)' }}
                                />
                              </>
                            ) : null}
                          </PressableScale>
                        );
                      })}
                    </View>
                  ))}
                </View>
              </View>
              <Hairline />

              {/* Brightness */}
              <View style={{ paddingVertical: Spacing.sm, gap: Spacing.xs }}>
                <View style={{ flexDirection: 'row', alignItems: 'center', justifyContent: 'space-between' }}>
                  <AppText variant="base" color={colors.fg(0.7)}>
                    Brightness
                  </AppText>
                  <View style={{ flexDirection: 'row', alignItems: 'center', gap: Spacing.xs }}>
                    <AppText variant="xs" color={colors.fg(0.7)}>
                      Auto
                    </AppText>
                    <AppSwitch value={brightnessAuto} onValueChange={setBrightnessAuto} />
                  </View>
                </View>
                <View style={{ flexDirection: 'row', alignItems: 'center', gap: Spacing.sm, opacity: brightnessAuto ? 0.6 : 1 }} pointerEvents={brightnessAuto ? 'none' : 'auto'}>
                  <KitIcon name="lucide-sun-dim" size={16} color={colors.fg(0.7)} />
                  <View style={{ flex: 1 }}>
                    <AppSlider value={brightness} onValueChange={setBrightness} min={0} max={1} />
                  </View>
                  <KitIcon name="lucide-sun" size={16} color={colors.fg(0.7)} />
                </View>
              </View>
              <Hairline />

              {/* Text size */}
              <View style={{ paddingVertical: Spacing.sm, gap: Spacing.xs }}>
                <AppText variant="base" color={colors.fg(0.7)}>
                  Text Size
                </AppText>
                <View style={{ flexDirection: 'row', alignItems: 'center', gap: Spacing.sm }}>
                  <KitIcon name="lucide-a-arrow-down" size={16} color={colors.fg(0.7)} />
                  <View style={{ flex: 1 }}>
                    <AppSlider value={textSize} onValueChange={setTextSize} min={0} max={1} />
                  </View>
                  <KitIcon name="lucide-a-arrow-up" size={16} color={colors.fg(0.7)} />
                </View>
              </View>
            </View>
          </AccountCard>
        </Appear>

        <Appear delay={Motion.stagger}>
          <AccountCard>
            <View style={{ paddingHorizontal: Spacing.md }}>
              {menuRow('Skip Forward', `${skipForward} Seconds`, 'skipForward')}
              <Hairline />
              {menuRow('Skip Backward', `${skipBackward} Seconds`, 'skipBackward')}
            </View>
          </AccountCard>
        </Appear>

        <Appear delay={Motion.stagger * 2}>
          <AccountCard>
            <View style={{ paddingHorizontal: Spacing.md }}>
              {menuRow('Language', language, 'language', true)}
              <Hairline />
              <AccountToggleRow
                title="Use Mobile Data for Downloads"
                subtitle="Allow downloads when not connected to Wi-Fi. May use mobile data and incur charges."
                value={mobileData}
                onValueChange={setMobileData}
              />
            </View>
          </AccountCard>
        </Appear>
      </ScreenScroll>

      <Sheet visible={menu === 'skipForward'} onClose={() => setMenu(null)}>
        <OptionList title="Skip Forward" value={skipForward} options={SKIPS} format={(v) => `${v} Seconds`} onSelect={(v) => { setSkipForward(v); setMenu(null); }} />
      </Sheet>
      <Sheet visible={menu === 'skipBackward'} onClose={() => setMenu(null)}>
        <OptionList title="Skip Backward" value={skipBackward} options={SKIPS} format={(v) => `${v} Seconds`} onSelect={(v) => { setSkipBackward(v); setMenu(null); }} />
      </Sheet>
      <Sheet visible={menu === 'language'} onClose={() => setMenu(null)}>
        <OptionList title="Language" value={language} options={LANGUAGES} onSelect={(v) => { setLanguage(v); setMenu(null); }} />
      </Sheet>
    </>
  );
}
