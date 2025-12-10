import { Image } from 'expo-image';
import { router } from 'expo-router';
import { useState } from 'react';
import { ScrollView, View } from 'react-native';

import { Appear, AppText, GlassButton, KitIcon, KitImage, Motion, PrimaryButton, ScreenHeader, Sheet, useBottomBarInset } from '@/ui';
import { Radius, Spacing, useColors } from '@/theme';

import { CreateKidProfileSheet } from './CreateKidProfileSheet';
import type { KidProfile } from './kidsModels';

export type KidsModeScreenProps = Record<string, never>;

function StackedCards() {
  const colors = useColors();
  return (
    <View style={{ height: 170, alignItems: 'center', justifyContent: 'center' }}>
      {[0, 1, 2].map((index) => (
        <View
          key={index}
          style={{
            position: 'absolute',
            width: 260 - index * 30,
            height: 64,
            borderRadius: Radius.lg,
            borderCurve: 'continuous',
            backgroundColor: colors.card,
            borderWidth: 0.5,
            borderColor: colors.border,
            opacity: 1 - index * 0.25,
            transform: [{ translateY: (index - 2) * 30 + 30 }],
          }}
        />
      ))}
      <View
        style={{
          position: 'absolute',
          width: 280,
          height: 72,
          borderRadius: Radius.lg,
          borderCurve: 'continuous',
          backgroundColor: colors.elevated,
          borderWidth: 0.5,
          borderColor: colors.border,
          paddingHorizontal: Spacing.md,
          flexDirection: 'row',
          alignItems: 'center',
          gap: Spacing.sm,
        }}>
        <KitIcon name="lucide-baby" size={20} color={colors.fg(0.7)} />
        <View style={{ gap: Spacing.xs }}>
          <View style={{ width: 90, height: 6, borderRadius: 3, backgroundColor: colors.fg(0.4) }} />
          <View style={{ width: 140, height: 6, borderRadius: 3, backgroundColor: colors.fg(0.2) }} />
        </View>
      </View>
    </View>
  );
}

/** Kids Mode: an empty state that leads to profile creation, then a list of profiles with parental controls. */
export function KidsModeScreen(_props: KidsModeScreenProps) {
  const colors = useColors();
  const [profiles, setProfiles] = useState<KidProfile[]>([]);
  const [showCreate, setShowCreate] = useState(false);
  const bottom = useBottomBarInset();

  return (
    <View style={{ flex: 1, backgroundColor: colors.background }}>
      <ScreenHeader title="Kids Mode" />
      {profiles.length === 0 ? (
        <View style={{ flex: 1, paddingHorizontal: Spacing.lg, paddingBottom: bottom, paddingTop: 100 }}>
          <View style={{ flex: 1, alignItems: 'center', justifyContent: 'center', gap: Spacing.lg }}>
            <Appear>
              <StackedCards />
            </Appear>
            <Appear delay={100}>
              <View style={{ gap: Spacing.xs, alignItems: 'center' }}>
                <AppText variant="baseMedium">No profiles yet</AppText>
                <AppText variant="xs" color={colors.foregroundMuted} style={{ textAlign: 'center' }}>
                  {"Set a PIN and create your child's profile to use Kids Mode."}
                </AppText>
              </View>
            </Appear>
          </View>
          <Appear delay={200}>
            <PrimaryButton title="Add Profile" onPress={() => setShowCreate(true)} />
          </Appear>
        </View>
      ) : (
        <View style={{ flex: 1, paddingHorizontal: Spacing.lg, paddingBottom: bottom, gap: Spacing.md }}>
          <ScrollView contentInsetAdjustmentBehavior="automatic" showsVerticalScrollIndicator={false} contentContainerStyle={{ paddingTop: Spacing.md, gap: Spacing.sm }}>
            {profiles.map((profile, index) => (
              <Appear key={profile.id} delay={index * Motion.stagger}>
                <View
                  style={{
                    flexDirection: 'row',
                    alignItems: 'center',
                    gap: Spacing.md,
                    padding: Spacing.md,
                    backgroundColor: colors.card,
                    borderRadius: Radius.lg,
                    borderCurve: 'continuous',
                  }}>
                  {profile.photoUri ? (
                    <Image source={{ uri: profile.photoUri }} style={{ width: 56, height: 56, borderRadius: 28 }} contentFit="cover" />
                  ) : (
                    <KitImage name="kid-avatar-ghost" contentFit="contain" style={{ width: 56, height: 56 }} />
                  )}
                  <View style={{ gap: 2 }}>
                    <AppText variant="lgMedium">{profile.name}</AppText>
                    <AppText variant="sm" color={colors.foregroundMuted}>
                      {`Ages ${profile.ageRange}`}
                    </AppText>
                  </View>
                </View>
              </Appear>
            ))}
          </ScrollView>
          <GlassButton title="Parental Controls" onPress={() => router.push('/account-kids-parental')} />
          <PrimaryButton title="Add Profile" onPress={() => setShowCreate(true)} />
        </View>
      )}

      <Sheet visible={showCreate} onClose={() => setShowCreate(false)} detents={['medium', 'large']}>
        <CreateKidProfileSheet onCreate={(profile) => setProfiles((list) => [...list, profile])} onClose={() => setShowCreate(false)} />
      </Sheet>
    </View>
  );
}
