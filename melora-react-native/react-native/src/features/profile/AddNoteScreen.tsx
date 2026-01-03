import * as Haptics from 'expo-haptics';
import { useState } from 'react';
import { Pressable, TextInput, View } from 'react-native';
import Animated, { LinearTransition } from 'react-native-reanimated';

import { Radius, Spacing, fonts, useColors } from '@/theme';
import { AppText } from '@/ui';

import { makeNoteId, noteSwatches, swatchById, type NoteSwatchId, type ProfileNote } from './models';

export type AddNoteScreenProps = {
  onClose: () => void;
  /** Called with the finished note when the user taps Done. */
  onSave?: (note: ProfileNote) => void;
  /** The note being edited; omit to write a new one. */
  initialNote?: ProfileNote;
};

/** Note editor with a color picker, shown inside a sheet. */
export function AddNoteScreen({ onClose, onSave, initialNote }: AddNoteScreenProps) {
  const colors = useColors();
  const [text, setText] = useState(initialNote?.text ?? '');
  const [swatchId, setSwatchId] = useState<NoteSwatchId>(initialNote?.swatch ?? 'yellow');
  const swatch = swatchById(swatchId);
  const trimmed = text.trim();

  const save = () => {
    if (!trimmed) return;
    onSave?.({
      id: initialNote?.id ?? makeNoteId(),
      text: trimmed,
      date: initialNote?.date ?? Date.now(),
      swatch: swatchId,
      isStarred: initialNote?.isStarred ?? false,
    });
    onClose();
  };

  return (
    <View style={{ flex: 1, backgroundColor: colors.background, paddingHorizontal: Spacing.md }}>
      <View style={{ height: 56, flexDirection: 'row', alignItems: 'center', justifyContent: 'space-between' }}>
        <Pressable onPress={onClose} hitSlop={12} accessibilityRole="button">
          <AppText variant="lg">Cancel</AppText>
        </Pressable>
        <Pressable onPress={save} disabled={!trimmed} hitSlop={12} accessibilityRole="button" style={{ opacity: trimmed ? 1 : 0.4 }}>
          <AppText variant="lg" style={{ fontWeight: '600' }}>
            Done
          </AppText>
        </Pressable>
      </View>

      <View style={{ backgroundColor: swatch.fill, borderRadius: Radius.xl, padding: Spacing.md, gap: Spacing.sm }}>
        <TextInput
          value={text}
          onChangeText={setText}
          autoFocus
          multiline
          placeholder="What's on your mind?"
          placeholderTextColor={swatch.ink + '8C'}
          selectionColor={swatch.ink}
          cursorColor={swatch.ink}
          textAlignVertical="top"
          style={[fonts.lg, { color: swatch.ink, minHeight: 240, maxHeight: 320, padding: 0 }]}
        />
        <View style={{ flexDirection: 'row' }}>
          {noteSwatches.map((option) => {
            const selected = option.id === swatchId;
            return (
              <Pressable
                key={option.id}
                accessibilityRole="button"
                accessibilityLabel={option.id}
                accessibilityState={{ selected }}
                onPress={() => {
                  setSwatchId(option.id);
                  Haptics.selectionAsync().catch(() => undefined);
                }}
                style={{ flex: 1, alignItems: 'center' }}>
                <Animated.View
                  layout={LinearTransition}
                  style={{
                    width: 32,
                    height: 32,
                    borderRadius: 16,
                    backgroundColor: option.dot,
                    borderWidth: 1.5,
                    borderColor: selected ? swatch.ink + '99' : 'transparent',
                  }}
                />
              </Pressable>
            );
          })}
        </View>
      </View>
    </View>
  );
}
