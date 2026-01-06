import { useCallback, useState } from 'react';
import { Pressable, StyleSheet, View } from 'react-native';
import Animated, { FadeIn, LinearTransition } from 'react-native-reanimated';

import { repo } from '@/core/repository';
import { usePlayer } from '@/core/player';
import { nav } from '@/navigation/nav';
import { Radius, Spacing, useColors } from '@/theme';
import { Appear, AppText, Glass, KitIcon, Motion, PressableScale, ScreenHeader, ScreenScroll, SegmentedControl, Sheet, useBottomBarInset } from '@/ui';

import { AddNoteScreen } from './AddNoteScreen';
import { sampleNotes, type ProfileNote } from './models';
import { ProfileBookshelf, ProfileNotes, ProfileReviewsList, ProfileTimeline } from './ProfileTabs';
import { CountText, ProfileAvatar } from './shared';

export type ProfileScreenProps = Record<string, never>;

const tabs = ['Timeline', 'Bookshelf', 'Notes', 'Reviews'];

type NoteSheet = { kind: 'new' } | { kind: 'edit'; note: ProfileNote };

/** The signed-in user's profile: identity header, a "now listening" bar and a card with four tabs. */
export function ProfileScreen(_props: ProfileScreenProps) {
  const colors = useColors();
  const bottomBar = useBottomBarInset(0);
  const [tab, setTab] = useState(0);
  const [notes, setNotes] = useState<ProfileNote[]>(sampleNotes);
  const [noteSheet, setNoteSheet] = useState<NoteSheet | null>(null);
  const closeSheet = useCallback(() => setNoteSheet(null), []);

  const saveNote = (note: ProfileNote) =>
    setNotes((current) => (current.some((n) => n.id === note.id) ? current.map((n) => (n.id === note.id ? note : n)) : [note, ...current]));
  const toggleStar = (note: ProfileNote) => setNotes((current) => current.map((n) => (n.id === note.id ? { ...n, isStarred: !n.isStarred } : n)));
  const deleteNote = (note: ProfileNote) => setNotes((current) => current.filter((n) => n.id !== note.id));

  return (
    <View style={{ flex: 1, backgroundColor: colors.background }}>
      <ScreenHeader
        title="Profile"
        right={
          <Pressable onPress={nav.accountDetail} hitSlop={8} accessibilityRole="button">
            <AppText variant="smMedium">Edit Profile</AppText>
          </Pressable>
        }
      />
      <ScreenScroll contentContainerStyle={{ paddingHorizontal: Spacing.md, paddingBottom: Spacing.xl + (tab === 2 ? 60 : 0), gap: Spacing.md }}>
        <Appear>
          <Header />
        </Appear>
        <Appear delay={Motion.stagger}>
          <NowListening />
        </Appear>
        <Appear delay={Motion.stagger * 2}>
          <View
            style={{
              gap: Spacing.lg,
              padding: Spacing.md,
              borderRadius: Radius.lg,
              backgroundColor: colors.card,
              borderWidth: StyleSheet.hairlineWidth,
              borderColor: colors.border,
            }}>
            <SegmentedControl options={tabs} selectedIndex={tab} onChange={setTab} style={{ height: 40 }} />
            <Animated.View key={tab} entering={FadeIn.duration(Motion.smooth)} layout={LinearTransition}>
              {tab === 0 ? <ProfileTimeline /> : null}
              {tab === 1 ? <ProfileBookshelf /> : null}
              {tab === 2 ? <ProfileNotes notes={notes} onEdit={(note) => setNoteSheet({ kind: 'edit', note })} onToggleStar={toggleStar} onDelete={deleteNote} /> : null}
              {tab === 3 ? <ProfileReviewsList /> : null}
            </Animated.View>
          </View>
        </Appear>
      </ScreenScroll>

      {tab === 2 ? (
        <Animated.View
          entering={FadeIn.duration(Motion.smooth)}
          pointerEvents="box-none"
          style={{ position: 'absolute', left: 0, right: 0, bottom: bottomBar + Spacing.xs, alignItems: 'center' }}>
          <PressableScale onPress={() => setNoteSheet({ kind: 'new' })} accessibilityRole="button">
            <Glass
              interactive
              style={{ height: 44, borderRadius: 22, paddingHorizontal: Spacing.lg, flexDirection: 'row', alignItems: 'center', gap: Spacing.xs }}>
              <KitIcon name="lucide-pen-line" size={16} color={colors.foreground} />
              <AppText variant="smMedium">Add Note</AppText>
            </Glass>
          </PressableScale>
        </Animated.View>
      ) : null}

      <Sheet visible={noteSheet != null} onClose={closeSheet} detents={['large']}>
        {noteSheet ? (
          <AddNoteScreen
            key={noteSheet.kind === 'edit' ? noteSheet.note.id : 'new'}
            onClose={closeSheet}
            onSave={saveNote}
            initialNote={noteSheet.kind === 'edit' ? noteSheet.note : undefined}
          />
        ) : null}
      </Sheet>
    </View>
  );
}

function Header() {
  const colors = useColors();
  const user = repo.user;
  const chip = (value: number, label: string) => (
    <View
      key={label}
      style={{
        flexDirection: 'row',
        alignItems: 'center',
        gap: Spacing.xxs,
        height: 24,
        paddingHorizontal: Spacing.xs,
        borderRadius: 12,
        backgroundColor: colors.card,
        borderWidth: StyleSheet.hairlineWidth,
        borderColor: colors.border,
      }}>
      <CountText value={value} />
      <AppText variant="xsMedium">{label}</AppText>
    </View>
  );
  return (
    <View style={{ alignItems: 'center', gap: Spacing.xs, paddingTop: Spacing.xs }}>
      <ProfileAvatar symbol={user.avatarSymbol} image={user.avatarImage} size={64} showsOnlineDot />
      <View style={{ alignItems: 'center', gap: Spacing.xxs }}>
        <View style={{ flexDirection: 'row', alignItems: 'center', gap: Spacing.xxs }}>
          <AppText variant="lgMedium">{user.name}</AppText>
          <KitIcon name="checkmark.seal.fill" size={16} color={colors.foreground} />
        </View>
        <AppText variant="xs" color={colors.fg(0.9)}>
          Dostoevsky for depth, Gogol for grin.
        </AppText>
        <View style={{ flexDirection: 'row', gap: Spacing.sm }}>
          <View style={{ flexDirection: 'row', alignItems: 'center', gap: Spacing.xxs }}>
            <KitIcon name="lucide-map-pin" size={12} color={colors.foregroundMuted} />
            <AppText variant="xs" color={colors.foregroundMuted}>
              Italy
            </AppText>
          </View>
          <View style={{ flexDirection: 'row', alignItems: 'center', gap: Spacing.xxs }}>
            <KitIcon name="lucide-calendar" size={12} color={colors.foregroundMuted} />
            <AppText variant="xs" color={colors.foregroundMuted}>
              Joined July 2025
            </AppText>
          </View>
        </View>
      </View>
      <View style={{ flexDirection: 'row', gap: Spacing.xs, paddingTop: Spacing.xxs }}>
        {chip(149, 'Followers')}
        {chip(311, 'Following')}
      </View>
    </View>
  );
}

function NowListening() {
  const colors = useColors();
  const current = usePlayer((s) => s.book);
  const book = current ?? repo.book('book-oblomov') ?? repo.books[0];
  const author = book ? (repo.author(book.authorId)?.name ?? '') : '';
  const tint = colors.fg(0.7);
  return (
    <PressableScale onPress={() => book && nav.bookDetail(book.id)} accessibilityRole="button">
      <View
        style={{
          flexDirection: 'row',
          alignItems: 'center',
          gap: Spacing.xs,
          height: 32,
          paddingHorizontal: Spacing.md,
          borderRadius: 16,
          backgroundColor: colors.card,
          borderWidth: StyleSheet.hairlineWidth,
          borderColor: colors.border,
        }}>
        <KitIcon name="lucide-headphones" size={12} color={tint} />
        <AppText variant="xs" color={tint} numberOfLines={1} style={{ flex: 1 }}>
          {`Now Listening: “${book?.title ?? ''}” by ${author}`}
        </AppText>
        <KitIcon name="lucide-chevron-right" size={14} color={tint} />
      </View>
    </PressableScale>
  );
}
