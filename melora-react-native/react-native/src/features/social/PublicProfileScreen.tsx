import * as Clipboard from 'expo-clipboard';
import * as Haptics from 'expo-haptics';
import { useMemo, useState } from 'react';
import { Alert, RefreshControl, Share, StyleSheet, View } from 'react-native';

import { repo } from '@/core/repository';
import { nav } from '@/navigation/nav';
import { Radius, Spacing, useColors } from '@/theme';
import {
  Appear,
  AppText,
  FullScreenCover,
  KitIcon,
  PressableScale,
  RatingLabel,
  ScreenHeader,
  ScreenScroll,
  BookCover,
  Motion,
} from '@/ui';

import { ActionMenuHost, useShowMenu } from './ActionMenu';
import { FeedDivider, FeedPostRow, FeedSegmented, FeedVerifiedBadge, ProfileAvatar } from './FeedComponents';
import { FeedMock, type FeedPost } from './feedModels';
import { useFeedStore } from './feedStore';
import { ListenTogetherFlow } from './ListenTogetherFlow';

export type PublicProfileScreenProps = {
  userId: string;
  /** Overrides the "Listen Together" action (defaults to presenting a session with this user). */
  onListenTogether?: () => void;
};

type Tab = 'timeline' | 'bookshelf' | 'reviews';
const tabs: Tab[] = ['timeline', 'bookshelf', 'reviews'];

/** Another reader's profile: header, follow button and timeline / bookshelf / reviews. */
export function PublicProfileScreen({ userId, onListenTogether }: PublicProfileScreenProps) {
  return (
    <ActionMenuHost>
      <ProfileContent userId={userId} onListenTogether={onListenTogether} />
    </ActionMenuHost>
  );
}

function ProfileContent({ userId, onListenTogether }: PublicProfileScreenProps) {
  const colors = useColors();
  const showMenu = useShowMenu();
  const user = FeedMock.user(userId) ?? FeedMock.enzo;
  const [tab, setTab] = useState<Tab>('timeline');
  const [isFollowing, setIsFollowing] = useState(false);
  const [covered, setCovered] = useState(false);
  const [refreshing, setRefreshing] = useState(false);

  const allPosts = useFeedStore((s) => s.posts);
  const posts = useMemo<FeedPost[]>(
    () =>
      allPosts
        .filter((p) => p.author.id === user.id)
        .map((p) => ({ ...p, author: { ...user, avatarImage: user.profileImage ?? user.avatarImage, showsBadgeOnPosts: false } })),
    [allPosts, user],
  );

  const firstName = user.name.split(' ')[0] || 'Anna';
  const nowListening = repo.book(user.nowListeningBookId);

  const toggleFollow = () => {
    setIsFollowing((v) => !v);
    void Haptics.notificationAsync(Haptics.NotificationFeedbackType.Success);
  };

  return (
    <View style={{ flex: 1, backgroundColor: colors.background }}>
      <ScreenHeader
        title="Feed"
        right={
          <View style={{ flexDirection: 'row', alignItems: 'center', gap: Spacing.xs }}>
            <PressableScale
              accessibilityRole="button"
              accessibilityLabel="More"
              hitSlop={8}
              onPress={() =>
                showMenu(
                  [
                    { label: 'Share profile', icon: 'square.and.arrow.up', onPress: () => void Share.share({ message: `${user.name} (${user.handle})` }) },
                    {
                      label: 'Copy handle',
                      icon: 'doc.on.doc',
                      onPress: () => {
                        void Clipboard.setStringAsync(user.handle);
                        Alert.alert('Copied');
                      },
                    },
                  ],
                  user.name,
                )
              }
              style={{ width: 36, height: 36, alignItems: 'center', justifyContent: 'center' }}>
              <View style={{ transform: [{ rotate: '90deg' }] }}>
                <KitIcon name="ellipsis" size={14} color={colors.foreground} />
              </View>
            </PressableScale>
            <PressableScale
              onPress={toggleFollow}
              accessibilityRole="button"
              style={{
                height: 34,
                paddingHorizontal: Spacing.md,
                borderRadius: 17,
                backgroundColor: colors.primary,
                flexDirection: 'row',
                alignItems: 'center',
                gap: Spacing.xs,
              }}>
              <KitIcon name={isFollowing ? 'checkmark' : 'plus'} size={14} color={colors.primaryForeground} />
              <AppText variant="smMedium" color={colors.primaryForeground}>
                {isFollowing ? 'Following' : 'Follow'}
              </AppText>
            </PressableScale>
          </View>
        }
      />
      <ScreenScroll
        refreshControl={
          <RefreshControl
            refreshing={refreshing}
            tintColor={colors.foregroundMuted}
            onRefresh={() => {
              setRefreshing(true);
              setTimeout(() => setRefreshing(false), 1000);
            }}
          />
        }
        contentContainerStyle={{ paddingHorizontal: Spacing.md, paddingTop: Spacing.sm, paddingBottom: Spacing.xl, gap: Spacing.lg }}>
        <View style={{ alignItems: 'center', gap: Spacing.xs }}>
          <Appear scale={0.6} spring={Motion.pop}>
            <ProfileAvatar symbol={user.avatarSymbol} image={user.profileImage ?? user.avatarImage} size={64} showsOnlineDot />
          </Appear>
          <Appear delay={80} style={{ alignItems: 'center', gap: Spacing.xxs }}>
            <View style={{ flexDirection: 'row', alignItems: 'center', gap: Spacing.xxs }}>
              <AppText variant="xlSemibold">{user.name}</AppText>
              {user.isVerified ? <FeedVerifiedBadge /> : null}
            </View>
            <AppText variant="sm" color={colors.fg(0.7)} style={{ textAlign: 'center' }}>
              {user.bio}
            </AppText>
            <View style={{ flexDirection: 'row', gap: Spacing.sm }}>
              <Detail icon="icon-map-pin" text={user.location} />
              <Detail icon="icon-calendar" text={`Joined ${user.joined}`} />
            </View>
          </Appear>
          <Appear delay={160} style={{ flexDirection: 'row', gap: Spacing.xs }}>
            <Tag value={user.followers + (isFollowing ? 1 : 0)} title="Followers" />
            <Tag value={user.following} title="Following" />
          </Appear>
        </View>

        {nowListening ? (
          <Appear delay={240}>
            <PressableScale
              onPress={() => nav.book(nowListening.id)}
              accessibilityRole="button"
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
              <KitIcon name="headphones" size={12} color={colors.fg(0.7)} />
              <AppText variant="xs" color={colors.fg(0.7)} numberOfLines={1} style={{ flex: 1 }}>
                {`Now Listening: “${nowListening.title}” by ${repo.author(nowListening.authorId)?.name ?? ''}`}
              </AppText>
              <KitIcon name="chevron.right" size={14} color={colors.fg(0.7)} />
            </PressableScale>
          </Appear>
        ) : null}

        <Appear delay={400} style={{ alignItems: 'center' }}>
          <PressableScale
            onPress={() => (onListenTogether ? onListenTogether() : setCovered(true))}
            accessibilityRole="button"
            style={{
              height: 34,
              paddingHorizontal: Spacing.md,
              borderRadius: 17,
              backgroundColor: colors.primary,
              flexDirection: 'row',
              alignItems: 'center',
              gap: Spacing.xs,
            }}>
            <KitIcon name="icon-users" size={14} color={colors.primaryForeground} />
            <AppText variant="smMedium" color={colors.primaryForeground}>
              Listen Together
            </AppText>
          </PressableScale>
        </Appear>

        <Appear delay={480}>
          <View
            style={{
              padding: Spacing.md,
              gap: Spacing.lg,
              borderRadius: Radius.xl,
              backgroundColor: colors.elevated,
              borderWidth: StyleSheet.hairlineWidth,
              borderColor: colors.border,
            }}>
            <FeedSegmented
              options={tabs}
              title={(t) => (t === 'timeline' ? 'Timeline' : t === 'bookshelf' ? `Bookshelf (${user.bookshelfCount})` : 'Reviews')}
              selection={tab}
              onChange={setTab}
            />
            {tab === 'timeline' ? (
              <Timeline posts={posts} />
            ) : tab === 'bookshelf' ? (
              <Bookshelf />
            ) : (
              <Reviews />
            )}
          </View>
        </Appear>
      </ScreenScroll>

      <FullScreenCover visible={covered} onClose={() => setCovered(false)}>
        <ListenTogetherFlow friendName={firstName} closesWhenCancelled onClose={() => setCovered(false)} />
      </FullScreenCover>
    </View>
  );
}

function Detail({ icon, text }: { icon: string; text: string }) {
  const colors = useColors();
  return (
    <View style={{ flexDirection: 'row', alignItems: 'center', gap: Spacing.xxs }}>
      <KitIcon name={icon} size={12} color={colors.fg(0.7)} />
      <AppText variant="xs" color={colors.fg(0.7)}>
        {text}
      </AppText>
    </View>
  );
}

function Tag({ value, title }: { value: number; title: string }) {
  const colors = useColors();
  return (
    <View
      style={{
        flexDirection: 'row',
        alignItems: 'center',
        gap: Spacing.xxs,
        height: 24,
        paddingHorizontal: Spacing.xs,
        borderRadius: 12,
        borderWidth: StyleSheet.hairlineWidth,
        borderColor: colors.border,
      }}>
      <AppText variant="xs" color={colors.fg(0.7)} style={{ fontVariant: ['tabular-nums'] }}>
        {value}
      </AppText>
      <AppText variant="xs">{title}</AppText>
    </View>
  );
}

function Timeline({ posts }: { posts: FeedPost[] }) {
  const colors = useColors();
  if (posts.length === 0) {
    return (
      <AppText variant="base" color={colors.foregroundMuted} style={{ textAlign: 'center', paddingVertical: Spacing.lg }}>
        No posts yet.
      </AppText>
    );
  }
  return (
    <View style={{ gap: Spacing.md + Spacing.xxs }}>
      {posts.map((post, index) => (
        <View key={post.id} style={{ gap: Spacing.md + Spacing.xxs }}>
          <FeedPostRow post={post} avatarSize={28} />
          {index < posts.length - 1 ? <FeedDivider /> : null}
        </View>
      ))}
    </View>
  );
}

function Bookshelf() {
  const [width, setWidth] = useState(0);
  const gap = Spacing.sm;
  const cell = width > 0 ? Math.floor((width - gap * 2) / 3) : 0;
  return (
    <View onLayout={(e) => setWidth(e.nativeEvent.layout.width)} style={{ flexDirection: 'row', flexWrap: 'wrap', gap }}>
      {cell > 0
        ? repo.books.map((book) => (
            <PressableScale key={book.id} onPress={() => nav.book(book.id)} accessibilityRole="button" accessibilityLabel={book.title}>
              <BookCover book={book} width={cell} />
            </PressableScale>
          ))
        : null}
    </View>
  );
}

function Reviews() {
  const colors = useColors();
  return (
    <View>
      {repo.reviews.slice(0, 4).map((review) => {
        const book = repo.book(review.bookId);
        return (
          <PressableScale key={review.id} onPress={() => nav.reviews(review.bookId)} pressedScale={0.99}>
            <View style={{ gap: Spacing.xs, padding: Spacing.md }}>
              {book ? <AppText variant="baseMedium">{book.title}</AppText> : null}
              <RatingLabel rating={review.rating} count={review.likes} />
              <AppText variant="base" color={colors.fg(0.75)} numberOfLines={3}>
                {review.text}
              </AppText>
            </View>
            <View style={{ height: StyleSheet.hairlineWidth, backgroundColor: colors.border }} />
          </PressableScale>
        );
      })}
    </View>
  );
}
