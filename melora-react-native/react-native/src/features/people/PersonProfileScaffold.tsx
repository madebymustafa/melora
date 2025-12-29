import { useState } from 'react';
import { LayoutAnimation, Share, TextInput, View } from 'react-native';

import type { Book } from '@/core/models';
import { nav } from '@/navigation/nav';
import { fonts, p3Hex, Radius, Spacing, useColors } from '@/theme';
import { Appear, AppText, Avatar, Glass, HeaderIconButton, KitIcon, Motion, PressableScale, ScreenHeader, ScreenScroll } from '@/ui';

import { PersonVerifiedBadge } from '../explore/components';
import { compactCount } from '../explore/models';
import { FollowButton, ProfileBookList, ProfileTag, useSet } from './ProfileComponents';

/**
 * Shared layout for author and narrator profiles: photo with role tag, name, stat tags,
 * expandable bio, optional author extras and a searchable list of titles.
 */
export function PersonProfileScaffold({
  name,
  roleLabel,
  avatarSymbol,
  avatarImage,
  avatarSeed,
  bio,
  followers,
  books,
  caption,
  showsAskAI = false,
  releaseNote,
}: {
  name: string;
  roleLabel: string;
  avatarSymbol: string;
  avatarImage?: string | null;
  avatarSeed: string;
  bio: string;
  followers: number;
  books: Book[];
  caption: (book: Book) => string;
  /** Author-only extras: the "Ask the Author" pill and an upcoming-release banner. */
  showsAskAI?: boolean;
  releaseNote?: string;
}) {
  const colors = useColors();
  const [query, setQuery] = useState('');
  const [sortAscending, setSortAscending] = useState(false);
  const [favorites, toggleFavorite] = useSet<string>();
  const [isFollowing, setFollowing] = useState(false);
  const [isBioExpanded, setBioExpanded] = useState(false);

  const trimmed = query.trim().toLowerCase();
  const filtered = trimmed === '' ? books : books.filter((b) => b.title.toLowerCase().includes(trimmed));
  const visibleBooks = sortAscending ? [...filtered].sort((a, b) => a.title.localeCompare(b.title)) : filtered;
  const followerCount = followers + (isFollowing ? 1 : 0);

  return (
    <>
      <ScreenHeader
        title=""
        right={
          <View style={{ flexDirection: 'row', alignItems: 'center', gap: Spacing.xs }}>
            <HeaderIconButton
              icon="square.and.arrow.up"
              accessibilityLabel="Share"
              onPress={() => {
                void Share.share({ message: name });
              }}
            />
            <FollowButton isFollowing={isFollowing} onToggle={() => setFollowing((f) => !f)} />
          </View>
        }
      />
      <ScreenScroll keyboardShouldPersistTaps="handled" contentContainerStyle={{ paddingBottom: Spacing.xxl }}>
        <View style={{ gap: Spacing.lg }}>
          <View style={{ gap: Spacing.md, paddingHorizontal: Spacing.md }}>
            <View style={{ alignItems: 'center', gap: Spacing.sm }}>
              <Appear scale={0.8} offset={0} spring={Motion.pop} style={{ paddingBottom: Spacing.xs }}>
                <View style={{ width: 96, height: 96 }}>
                  <Avatar image={avatarImage} symbol={avatarSymbol} size={96} seed={avatarSeed} />
                  <View style={{ position: 'absolute', left: 0, right: 0, bottom: -12, alignItems: 'center' }}>
                    <Glass style={{ height: 24, borderRadius: 12, paddingHorizontal: Spacing.xs, justifyContent: 'center' }}>
                      <AppText variant="xsMedium">{roleLabel}</AppText>
                    </Glass>
                  </View>
                </View>
              </Appear>
              <Appear delay={100} style={{ alignItems: 'center', gap: Spacing.xs }}>
                <View style={{ flexDirection: 'row', alignItems: 'center', gap: Spacing.xxs }}>
                  <AppText variant="xlSemibold">{name}</AppText>
                  <PersonVerifiedBadge />
                </View>
                <View style={{ flexDirection: 'row', gap: Spacing.xs }}>
                  <ProfileTag>
                    <AppText variant="xsMedium" color={colors.fg(0.6)}>
                      {compactCount(followerCount)}
                    </AppText>
                    <AppText variant="xsMedium">Followers</AppText>
                  </ProfileTag>
                  <ProfileTag>
                    <AppText variant="xsMedium" color={colors.fg(0.6)}>
                      {books.length === 1 ? '1 Title' : `${books.length} Titles`}
                    </AppText>
                  </ProfileTag>
                </View>
              </Appear>
            </View>

            <View style={{ gap: Spacing.md }}>
              <Appear delay={200} style={{ gap: Spacing.xs }}>
                <AppText variant="sm" color={colors.fg(0.9)} leading numberOfLines={isBioExpanded ? undefined : 3}>
                  {bio}
                </AppText>
                <PressableScale
                  onPress={() => {
                    LayoutAnimation.configureNext(LayoutAnimation.Presets.easeInEaseOut);
                    setBioExpanded((e) => !e);
                  }}
                  hitSlop={8}
                  style={{ alignSelf: 'flex-start' }}>
                  <AppText variant="xsMedium">{isBioExpanded ? 'Show less' : 'See more'}</AppText>
                </PressableScale>
              </Appear>
              {showsAskAI && books[0] ? (
                <Appear delay={250} style={{ alignItems: 'center' }}>
                  <AskAuthorPill onPress={() => nav.askAuthor(books[0].id)} />
                </Appear>
              ) : null}
            </View>

            {releaseNote ? (
              <Appear delay={300}>
                <View
                  style={{
                    height: 32,
                    paddingLeft: Spacing.md,
                    borderRadius: Radius.lg,
                    borderCurve: 'continuous',
                    backgroundColor: colors.elevated,
                    borderWidth: 0.5,
                    borderColor: colors.border,
                    flexDirection: 'row',
                    alignItems: 'center',
                    gap: Spacing.xs,
                  }}>
                  <KitIcon name="icon-feather-plus" size={12} color={colors.fg(0.9)} />
                  <AppText variant="xs" color={colors.fg(0.9)} numberOfLines={1} style={{ flex: 1 }}>
                    {releaseNote}
                  </AppText>
                </View>
              </Appear>
            ) : null}
          </View>

          <View style={{ gap: Spacing.md }}>
            <View style={{ flexDirection: 'row', alignItems: 'center', gap: 10, paddingHorizontal: Spacing.md }}>
              <View
                style={{
                  flex: 1,
                  height: 40,
                  paddingHorizontal: Spacing.sm,
                  borderRadius: Radius.xl / 2,
                  borderCurve: 'continuous',
                  backgroundColor: colors.elevated,
                  flexDirection: 'row',
                  alignItems: 'center',
                  gap: Spacing.xs,
                }}>
                <KitIcon name="icon-search" size={16} color={colors.foregroundMuted} />
                <TextInput
                  value={query}
                  onChangeText={setQuery}
                  placeholder="Search"
                  placeholderTextColor={colors.foregroundMuted}
                  returnKeyType="search"
                  autoCorrect={false}
                  selectionColor={colors.foreground}
                  style={[fonts.base, { flex: 1, color: colors.foreground, padding: 0 }]}
                />
              </View>
              <PressableScale
                onPress={() => {
                  LayoutAnimation.configureNext(LayoutAnimation.Presets.easeInEaseOut);
                  setSortAscending((s) => !s);
                }}
                hitSlop={10}
                accessibilityRole="button"
                accessibilityLabel="Sort">
                <KitIcon name="icon-sort" size={16} color={sortAscending ? colors.foreground : colors.fg(0.7)} />
              </PressableScale>
            </View>
            <View style={{ paddingHorizontal: Spacing.md }}>
              <ProfileBookList books={visibleBooks} favorites={favorites} onToggleFavorite={toggleFavorite} caption={caption} />
            </View>
          </View>
        </View>
      </ScreenScroll>
    </>
  );
}

/** Outlined "Ask the Author  ✦ AI" pill. */
function AskAuthorPill({ onPress }: { onPress: () => void }) {
  const colors = useColors();
  return (
    <PressableScale
      onPress={onPress}
      accessibilityRole="button"
      style={{
        height: 40,
        paddingLeft: Spacing.lg - Spacing.xxs,
        paddingRight: Spacing.xs,
        borderRadius: 20,
        borderWidth: 2,
        borderColor: colors.border,
        flexDirection: 'row',
        alignItems: 'center',
        gap: Spacing.xs,
      }}>
      <AppText variant="smMedium" color={colors.fg(0.9)}>
        Ask the Author
      </AppText>
      <View
        style={{
          height: 24,
          paddingHorizontal: Spacing.xs,
          borderRadius: 12,
          backgroundColor: p3Hex('#4C2A9A'),
          borderWidth: 1,
          borderColor: p3Hex('#7C5CE0', 0.5),
          flexDirection: 'row',
          alignItems: 'center',
          gap: Spacing.xxs,
        }}>
        <KitIcon name="icon-sparkles" size={14} color="#FFFFFF" />
        <AppText variant="xsMedium" color="#FFFFFF">
          AI
        </AppText>
      </View>
    </PressableScale>
  );
}
