import { Image } from 'expo-image';
import * as ImagePicker from 'expo-image-picker';
import { useState } from 'react';
import { KeyboardAvoidingView, Platform, StyleSheet, TextInput, View } from 'react-native';
import Animated, { FadeIn, FadeOut, LinearTransition } from 'react-native-reanimated';

import { fonts, Radius, Spacing, useColors } from '@/theme';
import { Appear, AppText, GlassIconButton, KitIcon, PressableScale, Sheet } from '@/ui';

import { AddBookToPost } from './AddBookToPost';
import { FeedBookCard, ProfileAvatar } from './FeedComponents';
import { FeedMock, type FeedPost } from './feedModels';

const AVATAR = 32;
const INSET = AVATAR + Spacing.sm + Spacing.xs;

/**
 * Post composer: growing text field, optional book or photo, Cancel / Post
 * bar. Render it inside a large `Sheet`; the add-book picker nests in its own sheet.
 */
export function NewPostComposer({ onPost, onClose }: { onPost?: (post: FeedPost) => void; onClose: () => void }) {
  const colors = useColors();
  const [text, setText] = useState('');
  const [bookId, setBookId] = useState<string | undefined>();
  const [photoUri, setPhotoUri] = useState<string | undefined>();
  const [bold, setBold] = useState(false);
  const [italic, setItalic] = useState(false);
  const [underline, setUnderline] = useState(false);
  const [addsLocation, setAddsLocation] = useState(false);
  const [pickingBook, setPickingBook] = useState(false);

  const me = FeedMock.me;
  const canPost = text.trim().length > 0 || !!bookId || !!photoUri;

  const post = () => {
    if (!canPost) return;
    onPost?.({
      id: `post-${Date.now()}`,
      author: me,
      text: text.trim(),
      dateText: addsLocation ? `Now · ${me.location}` : 'Now',
      attachment: bookId ? { kind: 'book', bookId } : photoUri ? { kind: 'image', uri: photoUri } : undefined,
      likes: 0,
      comments: 0,
      saves: 0,
      isLiked: false,
      isSaved: false,
      isBold: bold,
      isItalic: italic,
      isUnderlined: underline,
    });
    onClose();
  };

  const pickPhoto = async () => {
    const result = await ImagePicker.launchImageLibraryAsync({ mediaTypes: ['images'], quality: 0.9 });
    if (!result.canceled && result.assets[0]) {
      setPhotoUri(result.assets[0].uri);
      setBookId(undefined);
    }
  };

  const textStyle = {
    ...fonts.lg,
    color: colors.foreground,
    fontWeight: bold ? ('600' as const) : ('400' as const),
    fontStyle: italic ? ('italic' as const) : ('normal' as const),
    textDecorationLine: underline ? ('underline' as const) : ('none' as const),
  };

  return (
    <KeyboardAvoidingView behavior={Platform.OS === 'ios' ? 'padding' : undefined} style={{ flex: 1, backgroundColor: colors.background }}>
      <View style={{ flexDirection: 'row', alignItems: 'center', justifyContent: 'space-between', paddingHorizontal: Spacing.md, height: 56, marginTop: Platform.OS === 'ios' ? Spacing.xs : 0 }}>
        <PressableScale onPress={onClose} accessibilityRole="button" hitSlop={8}>
          <AppText variant="sm">Cancel</AppText>
        </PressableScale>
        <PressableScale
          onPress={post}
          disabled={!canPost}
          accessibilityRole="button"
          style={{ width: 68, height: 40, borderRadius: 20, alignItems: 'center', justifyContent: 'center', backgroundColor: colors.primary, opacity: canPost ? 1 : 0.4 }}>
          <AppText variant="smMedium" color={colors.primaryForeground}>
            Post
          </AppText>
        </PressableScale>
      </View>

      <Appear style={{ flex: 1, marginHorizontal: Spacing.md, marginBottom: Spacing.md }}>
        <View
          style={{
            flex: 1,
            padding: Spacing.md,
            gap: Spacing.sm,
            borderRadius: Radius.xl,
            backgroundColor: colors.elevated,
            borderWidth: StyleSheet.hairlineWidth,
            borderColor: colors.border,
          }}>
          <View style={{ flexDirection: 'row', alignItems: 'flex-start', gap: Spacing.sm + Spacing.xs }}>
            <ProfileAvatar symbol={me.avatarSymbol} image={me.avatarImage} size={AVATAR} />
            <TextInput
              value={text}
              onChangeText={setText}
              autoFocus
              multiline
              placeholder={'What’s on your mind?'}
              placeholderTextColor={colors.foregroundMuted}
              selectionColor={colors.foreground}
              scrollEnabled
              style={[textStyle, { flex: 1, maxHeight: 280, paddingTop: 4, paddingBottom: 0 }]}
            />
          </View>

          {addsLocation ? (
            <Animated.View entering={FadeIn} exiting={FadeOut} style={{ flexDirection: 'row', alignItems: 'center', gap: Spacing.xxs, marginLeft: INSET }}>
              <KitIcon name="icon-map-pin" size={12} color={colors.fg(0.7)} />
              <AppText variant="xs" color={colors.fg(0.7)}>
                {me.location}
              </AppText>
            </Animated.View>
          ) : null}

          {bookId ? (
            <Animated.View entering={FadeIn} exiting={FadeOut} layout={LinearTransition} style={{ marginLeft: INSET }}>
              <FeedBookCard bookId={bookId} onRemove={() => setBookId(undefined)} />
            </Animated.View>
          ) : photoUri ? (
            <Animated.View entering={FadeIn} exiting={FadeOut} layout={LinearTransition} style={{ marginLeft: INSET, height: 180, borderRadius: Radius.md, overflow: 'hidden' }}>
              <Image source={{ uri: photoUri }} contentFit="cover" style={StyleSheet.absoluteFill} />
              <GlassIconButton
                icon="xmark"
                size={30}
                accessibilityLabel="Remove photo"
                onPress={() => setPhotoUri(undefined)}
                style={{ position: 'absolute', top: Spacing.xs, right: Spacing.xs }}
              />
            </Animated.View>
          ) : null}

          <View style={{ flex: 1 }} />

          <View style={{ flexDirection: 'row', alignItems: 'center', gap: Spacing.xs }}>
            <FormatIcon name="icon-bold" label="Bold" active={bold} onPress={() => setBold((v) => !v)} />
            <FormatIcon name="icon-italic" label="Italic" active={italic} onPress={() => setItalic((v) => !v)} />
            <FormatIcon name="icon-underline" label="Underline" active={underline} onPress={() => setUnderline((v) => !v)} />
            <View style={{ flex: 1 }} />
            <FormatIcon name="icon-image" label="Add photo" onPress={() => void pickPhoto()} />
            <FormatIcon name="icon-book-open" label="Add book" onPress={() => setPickingBook(true)} />
            <FormatIcon name="icon-map-pin" label="Add location" active={addsLocation} onPress={() => setAddsLocation((v) => !v)} />
          </View>
        </View>
      </Appear>

      <Sheet visible={pickingBook} onClose={() => setPickingBook(false)} detents={['medium', 'large']}>
        <AddBookToPost
          selectedId={bookId}
          onClose={() => setPickingBook(false)}
          onSelect={(id) => {
            setBookId(id);
            setPhotoUri(undefined);
          }}
        />
      </Sheet>
    </KeyboardAvoidingView>
  );
}

/** 14pt format / attachment glyph inside a 40pt tap target. */
function FormatIcon({ name, label, active = false, onPress }: { name: string; label: string; active?: boolean; onPress: () => void }) {
  const colors = useColors();
  return (
    <PressableScale
      onPress={onPress}
      accessibilityRole="button"
      accessibilityLabel={label}
      accessibilityState={{ selected: active }}
      style={{ width: 40, height: 40, borderRadius: 20, alignItems: 'center', justifyContent: 'center', backgroundColor: active ? colors.fg(0.08) : 'transparent' }}>
      <KitIcon name={name} size={14} color={active ? colors.foreground : colors.fg(0.6)} />
    </PressableScale>
  );
}
