import { Image } from 'expo-image';
import * as ImagePicker from 'expo-image-picker';
import { useState } from 'react';
import { ScrollView, TextInput, View } from 'react-native';

import { AppText, GlassIconButton, KitImage, PressableScale, textStyle } from '@/ui';
import { Radius, Spacing, useColors } from '@/theme';

import { CapsuleButton, OptionField } from './components';
import { KID_AGE_RANGES, type KidAgeRange, type KidProfile } from './kidsModels';

/** Content of the sheet that creates a child profile: picture, name and age range. */
export function CreateKidProfileSheet({ onCreate, onClose }: { onCreate: (profile: KidProfile) => void; onClose: () => void }) {
  const colors = useColors();
  const [name, setName] = useState('');
  const [age, setAge] = useState<KidAgeRange | null>(null);
  const [ageOpen, setAgeOpen] = useState(false);
  const [photo, setPhoto] = useState<string | null>(null);

  const canCreate = name.trim().length > 0 && age != null;

  const pickPhoto = async () => {
    const result = await ImagePicker.launchImageLibraryAsync({ mediaTypes: ['images'], allowsEditing: true, aspect: [1, 1], quality: 0.8 });
    if (!result.canceled && result.assets[0]) setPhoto(result.assets[0].uri);
  };

  return (
    <View style={{ flex: 1, backgroundColor: colors.elevated }}>
      <ScrollView keyboardShouldPersistTaps="handled" contentContainerStyle={{ padding: Spacing.md, gap: Spacing.lg }}>
        <View style={{ height: 40, alignItems: 'center', justifyContent: 'center' }}>
          <AppText variant="baseMedium">Create Profile</AppText>
          <GlassIconButton icon="xmark" accessibilityLabel="Close" onPress={onClose} style={{ position: 'absolute', right: 0 }} />
        </View>

        <PressableScale onPress={pickPhoto} accessibilityRole="button" accessibilityLabel="Add Profile Picture" style={{ alignItems: 'center', gap: Spacing.xs }}>
          {photo ? (
            <Image source={{ uri: photo }} style={{ width: 64, height: 64, borderRadius: 32 }} contentFit="cover" />
          ) : (
            <KitImage name="kid-avatar-ghost" contentFit="contain" style={{ width: 64, height: 64 }} />
          )}
          <AppText variant="xs" color={colors.fg(0.7)}>
            Add Profile Picture
          </AppText>
        </PressableScale>

        <View style={{ gap: Spacing.md }}>
          <TextInput
            value={name}
            onChangeText={setName}
            placeholder="Name"
            placeholderTextColor={colors.fg(0.7)}
            selectionColor={colors.foreground}
            returnKeyType="done"
            autoCapitalize="words"
            style={[
              textStyle.sm,
              { height: 40, paddingHorizontal: Spacing.md, color: colors.foreground, backgroundColor: colors.cardInner, borderRadius: Radius.md, borderCurve: 'continuous' },
            ]}
          />
          <OptionField
            placeholder="Age"
            title="Age"
            value={age}
            options={KID_AGE_RANGES}
            onChange={setAge}
            visible={ageOpen}
            onOpen={() => setAgeOpen(true)}
            onClose={() => setAgeOpen(false)}
          />
        </View>

        <View style={{ gap: Spacing.sm, alignItems: 'center' }}>
          <CapsuleButton
            title="Create Profile"
            disabled={!canCreate}
            onPress={() => {
              onCreate({ id: `kid-${Date.now()}`, name: name.trim(), ageRange: age ?? '6–8', photoUri: photo });
              onClose();
            }}
          />
          <PressableScale onPress={onClose} accessibilityRole="button" style={{ height: 40, justifyContent: 'center', paddingHorizontal: Spacing.md }}>
            <AppText variant="smMedium">Cancel</AppText>
          </PressableScale>
        </View>
      </ScrollView>
    </View>
  );
}
