import * as Clipboard from 'expo-clipboard';
import { Image } from 'expo-image';
import * as Haptics from 'expo-haptics';
import { memo } from 'react';
import { Alert, Pressable, Share, StyleSheet, Text, View } from 'react-native';
import Animated, { Easing, useAnimatedStyle, useSharedValue, withTiming } from 'react-native-reanimated';

import { repo } from '@/core/repository';
import { nav } from '@/navigation/nav';
import { Radius, Spacing, useColors } from '@/theme';
import { Appear, AppText, Avatar, BookCover, Format, KitIcon, KitImage, PressableScale, ProgressBar, SegmentedControl, useBottomBarInset } from '@/ui';

import { useShowMenu } from './ActionMenu';
import { feedActions, useFeedStore } from './feedStore';
import { feedPlain, feedSegments, type FeedAttachment, type FeedPost } from './feedModels';

// MARK: Helpers

/** Copies text and confirms with a short alert. */
export async function copyText(text: string) {
  await Clipboard.setStringAsync(text);
  void Haptics.notificationAsync(Haptics.NotificationFeedbackType.Success);
  Alert.alert('Copied');
}

/** Opens the native share sheet for a post. */
export function sharePost(post: FeedPost) {
  void Share.share({ message: post.text ? feedPlain(post.text) : post.author.name });
}

// MARK: Avatar

/** Round avatar with an optional online dot. */
export function ProfileAvatar({
  symbol,
  image,
  size = 32,
  showsOnlineDot = false,
}: {
  symbol: string;
  image?: string | null;
  size?: number;
  showsOnlineDot?: boolean;
}) {
  const colors = useColors();
  return (
    <View style={{ width: size, height: size }}>
      <Avatar image={image} symbol={symbol} size={size} />
      {showsOnlineDot ? (
        <View
          style={{
            position: 'absolute',
            right: size * 0.06,
            bottom: size * 0.06,
            width: size * 0.16,
            height: size * 0.16,
            borderRadius: size * 0.08,
            backgroundColor: colors.successBright,
            borderWidth: 2,
            borderColor: colors.background,
          }}
        />
      ) : null}
    </View>
  );
}

// MARK: Compose button

/** Round primary button that opens the post composer, floating at the bottom trailing corner. */
export function FeedComposeButton({ onPress }: { onPress: () => void }) {
  const colors = useColors();
  const bottomBar = useBottomBarInset(0);
  return (
    <View
      pointerEvents="box-none"
      style={{ position: 'absolute', right: Spacing.md, bottom: Spacing.md + bottomBar }}>
      <Appear delay={400} scale={0.5}>
        <PressableScale
          onPress={onPress}
          accessibilityRole="button"
          accessibilityLabel="New post"
          style={{ width: 48, height: 48, borderRadius: 24, backgroundColor: colors.primary, alignItems: 'center', justifyContent: 'center' }}>
          <KitIcon name="icon-feather-plus" size={16} color={colors.primaryForeground} />
        </PressableScale>
      </Appear>
    </View>
  );
}

// MARK: Count buttons

function BurstParticle({ index, burst, color }: { index: number; burst: { value: number }; color: string }) {
  const angle = (index / 7) * 2 * Math.PI;
  const style = useAnimatedStyle(() => {
    const t = burst.value;
    return {
      opacity: t < 1 ? 1 - t : 0,
      transform: [
        { translateX: Math.cos(angle) * 18 * t },
        { translateY: Math.sin(angle) * 18 * t },
        { scale: 1 - t * 0.5 },
      ],
    };
  });
  return <Animated.View style={[{ position: 'absolute', width: 4, height: 4, borderRadius: 2, backgroundColor: color }, style]} />;
}

/** Icon + count action (like, save) with an optional heart burst. */
export function FeedCountButton({
  symbol,
  activeSymbol,
  count,
  isActive = false,
  activeColor,
  bursts = false,
  onPress,
}: {
  symbol: string;
  activeSymbol?: string;
  count: number;
  isActive?: boolean;
  activeColor?: string;
  bursts?: boolean;
  onPress: () => void;
}) {
  const colors = useColors();
  const burst = useSharedValue(1);
  const press = () => {
    onPress();
    void Haptics.impactAsync(Haptics.ImpactFeedbackStyle.Light);
    if (bursts && !isActive) {
      burst.value = 0;
      burst.value = withTiming(1, { duration: 550, easing: Easing.out(Easing.cubic) });
    }
  };
  return (
    <PressableScale onPress={press} accessibilityRole="button" style={{ flexDirection: 'row', alignItems: 'center', gap: Spacing.xxs, minHeight: 24 }}>
      <View style={{ width: 16, height: 16, alignItems: 'center', justifyContent: 'center' }}>
        <KitIcon
          name={isActive ? (activeSymbol ?? symbol) : symbol}
          size={16}
          color={isActive ? (activeColor ?? colors.foreground) : colors.fg(0.6)}
        />
        {bursts ? (
          <View pointerEvents="none" style={{ position: 'absolute', alignItems: 'center', justifyContent: 'center' }}>
            {Array.from({ length: 7 }, (_, i) => (
              <BurstParticle key={i} index={i} burst={burst} color={colors.destructive} />
            ))}
          </View>
        ) : null}
      </View>
      <Text style={{ fontSize: 11, fontWeight: '500', color: colors.fg(0.6), fontVariant: ['tabular-nums'] }}>{count}</Text>
    </PressableScale>
  );
}

/** Icon + count pair for the comment action. */
export function FeedCountLabel({ symbol, count, onPress }: { symbol: string; count: number; onPress?: () => void }) {
  const colors = useColors();
  const content = (
    <View style={{ flexDirection: 'row', alignItems: 'center', gap: Spacing.xxs, minHeight: 24 }}>
      <KitIcon name={symbol} size={16} color={colors.fg(0.6)} />
      <Text style={{ fontSize: 11, fontWeight: '500', color: colors.fg(0.6), fontVariant: ['tabular-nums'] }}>{count}</Text>
    </View>
  );
  return onPress ? (
    <PressableScale onPress={onPress} accessibilityRole="button" accessibilityLabel="Comments">
      {content}
    </PressableScale>
  ) : (
    content
  );
}

/** Verified badge-check next to a name. */
export function FeedVerifiedBadge() {
  const colors = useColors();
  return (
    <View accessibilityLabel="Verified" style={{ width: 18, height: 18 }}>
      <KitIcon name="icon-badge-check" size={18} color={colors.foreground} style={StyleSheet.absoluteFill} />
      <KitIcon name="icon-badge-check-mark" size={18} color={colors.background} style={StyleSheet.absoluteFill} />
    </View>
  );
}

/** Hairline separator inset to align with the text column. */
export function FeedDivider({ inset = 44 }: { inset?: number }) {
  const colors = useColors();
  return <View style={{ height: StyleSheet.hairlineWidth, marginLeft: inset, backgroundColor: colors.border }} />;
}

// MARK: Post row

/** One post in the timeline: avatar, header, text, attachment and actions. */
export const FeedPostRow = memo(function FeedPostRow({
  post,
  isDetail = false,
  avatarSize = 32,
  onComment,
}: {
  post: FeedPost;
  isDetail?: boolean;
  avatarSize?: number;
  /** Overrides the comment action (the detail screen opens the composer). */
  onComment?: () => void;
}) {
  const colors = useColors();
  const showMenu = useShowMenu();
  const muted = useFeedStore((s) => s.muted.includes(post.author.id));

  const report = () => Alert.alert('Report sent', 'Thanks for letting us know. We will review this post.');
  const menu = () =>
    showMenu(
      [
        { label: muted ? `Unmute ${post.author.name}` : `Mute ${post.author.name}`, icon: 'speaker.slash', onPress: () => feedActions.toggleMute(post.author.id) },
        { label: 'Report', icon: 'flag', destructive: true, onPress: report },
      ],
      post.author.name,
    );
  const contextMenu = () =>
    showMenu([
      { label: 'Share', icon: 'square.and.arrow.up', onPress: () => sharePost(post) },
      { label: 'Copy text', icon: 'doc.on.doc', onPress: () => void copyText(feedPlain(post.text)) },
      { label: post.isSaved ? 'Remove bookmark' : 'Bookmark', icon: 'bookmark', onPress: () => feedActions.toggleSave(post.id) },
      { label: 'Report', icon: 'flag', destructive: true, onPress: report },
    ]);

  const openPost = () => nav.post(post.id);
  const content = (
    <View style={{ gap: Spacing.xs }}>
      {post.text ? <PostText post={post} /> : null}
      {post.attachment ? (
        <View style={{ marginTop: post.text ? Spacing.xs : 0 }}>
          <FeedAttachmentView attachment={post.attachment} />
        </View>
      ) : null}
    </View>
  );

  return (
    <Pressable onLongPress={contextMenu} delayLongPress={350} style={{ flexDirection: 'row', alignItems: 'flex-start', gap: Spacing.md }}>
      <PressableScale
        onPress={() => nav.publicProfile(post.author.id)}
        accessibilityRole="button"
        accessibilityLabel={post.author.name}>
        <ProfileAvatar symbol={post.author.avatarSymbol} image={post.author.avatarImage} size={isDetail ? 28 : avatarSize} />
      </PressableScale>

      <View style={{ flex: 1, gap: Spacing.sm }}>
        <View style={{ gap: Spacing.xs }}>
          <View style={{ flexDirection: 'row', alignItems: 'center', gap: Spacing.xs, minHeight: 16 }}>
            <View style={{ flex: 1, flexDirection: 'row', alignItems: 'center', gap: Spacing.xxs }}>
              <AppText variant="smMedium" color={colors.fg(0.7)} numberOfLines={1} style={{ flexShrink: 1 }}>
                {post.author.name}
              </AppText>
              {post.author.showsBadgeOnPosts && !isDetail ? <FeedVerifiedBadge /> : null}
            </View>
            <AppText variant="xs" color={colors.fg(0.7)}>
              {post.dateText}
            </AppText>
            <Pressable onPress={menu} hitSlop={10} accessibilityRole="button" accessibilityLabel="More">
              <KitIcon name="ellipsis" size={14} color={colors.fg(0.7)} />
            </Pressable>
          </View>
          {isDetail ? content : <PressableScale onPress={openPost} pressedScale={0.98}>{content}</PressableScale>}
        </View>

        <View style={{ flexDirection: 'row', alignItems: 'center' }}>
          <View style={{ flex: 1, alignItems: 'flex-start' }}>
            <FeedCountLabel symbol="bubble.left" count={post.comments} onPress={onComment ?? (isDetail ? undefined : openPost)} />
          </View>
          <View style={{ flex: 1, alignItems: 'flex-start' }}>
            <FeedCountButton
              symbol="heart"
              activeSymbol="heart.fill"
              count={post.likes}
              isActive={post.isLiked}
              activeColor={colors.destructive}
              bursts
              onPress={() => feedActions.toggleLike(post.id)}
            />
          </View>
          <View style={{ flex: 1, alignItems: 'flex-start' }}>
            <FeedCountButton
              symbol="bookmark"
              activeSymbol="bookmark.fill"
              count={post.saves}
              isActive={post.isSaved}
              onPress={() => feedActions.toggleSave(post.id)}
            />
          </View>
          <PressableScale onPress={() => sharePost(post)} accessibilityRole="button" accessibilityLabel="Share" style={{ minHeight: 24, justifyContent: 'center' }}>
            <KitIcon name="square.and.arrow.up" size={16} color={colors.fg(0.6)} />
          </PressableScale>
        </View>
      </View>
    </Pressable>
  );
});

function PostText({ post }: { post: FeedPost }) {
  const colors = useColors();
  return (
    <Text
      style={{
        fontSize: 14,
        lineHeight: 23,
        color: colors.fg(0.7),
        fontWeight: post.isBold ? '600' : '400',
        fontStyle: post.isItalic ? 'italic' : 'normal',
        textDecorationLine: post.isUnderlined ? 'underline' : 'none',
      }}>
      {feedSegments(post.text).map((segment, i) => (
        <Text
          key={i}
          style={segment.strong ? { color: colors.foreground } : segment.hashtag ? { color: colors.info } : undefined}>
          {segment.text}
        </Text>
      ))}
    </Text>
  );
}

// MARK: Attachments

/** Media below a post's text: a book card, badge, photo or picked image. */
export function FeedAttachmentView({ attachment }: { attachment: FeedAttachment }) {
  switch (attachment.kind) {
    case 'book':
      return <FeedBookCard bookId={attachment.bookId} />;
    case 'badge':
      return <FeedBadgeCard title={attachment.title} image={attachment.image} />;
    case 'photo':
      return (
        <View style={{ width: '100%', maxWidth: 293, aspectRatio: 293 / 339, borderRadius: Radius.md, overflow: 'hidden' }}>
          <KitImage name={attachment.name} style={StyleSheet.absoluteFill} />
        </View>
      );
    case 'image':
      return (
        <Image
          source={{ uri: attachment.uri }}
          contentFit="cover"
          style={{ width: '100%', height: 280, borderRadius: Radius.md, overflow: 'hidden' }}
        />
      );
  }
}

function FeedBadgeCard({ title, image }: { title: string; image: string }) {
  const colors = useColors();
  return (
    <View style={{ flexDirection: 'row', alignItems: 'center', gap: Spacing.xs, padding: Spacing.xs, backgroundColor: colors.card, borderRadius: Radius.md }}>
      <KitImage name={image} contentFit="contain" style={{ width: 72, height: 72 }} />
      <AppText variant="sm" color={colors.fg(0.7)} style={{ flex: 1 }}>
        {`“Achieved the ${title} milestone for staying up late with a book.”`}
      </AppText>
    </View>
  );
}

/** Compact card for a book attached to a post or composer. */
export function FeedBookCard({ bookId, onRemove }: { bookId: string; onRemove?: () => void }) {
  const colors = useColors();
  const book = repo.book(bookId);
  if (!book) return null;
  const body = (
    <View style={{ flexDirection: 'row', alignItems: 'center', gap: Spacing.sm, padding: Spacing.xs, backgroundColor: colors.cardInner, borderRadius: Radius.md }}>
      <BookCover book={book} width={56} />
      <View style={{ flex: 1, gap: 2 }}>
        <Text numberOfLines={1} style={{ fontSize: 12, fontWeight: '500', color: colors.foreground }}>
          {book.title}
        </Text>
        <AppText variant="xs" color={colors.fg(0.7)} numberOfLines={1}>
          {repo.author(book.authorId)?.name ?? ''}
        </AppText>
        <FeedBookStatus bookId={book.id} />
      </View>
      {onRemove ? (
        <PressableScale onPress={onRemove} accessibilityRole="button" accessibilityLabel="Remove book" style={{ width: 28, height: 28, alignItems: 'center', justifyContent: 'center' }}>
          <KitIcon name="xmark" size={12} color={colors.foregroundMuted} />
        </PressableScale>
      ) : null}
    </View>
  );
  return onRemove ? body : <PressableScale onPress={() => nav.book(book.id)} pressedScale={0.98}>{body}</PressableScale>;
}

/** "Finished" or "Xh Ym left" label for a book, based on the user's progress. */
export function FeedBookStatus({ bookId }: { bookId: string }) {
  const colors = useColors();
  const book = repo.book(bookId);
  if (!book) return null;
  const listened = repo.user.progress[book.id] ?? 0;
  const label = { fontSize: 11, fontWeight: '500', color: colors.fg(0.6) } as const;
  if (listened >= book.durationSeconds) {
    return (
      <View style={{ flexDirection: 'row', alignItems: 'center', gap: Spacing.xxs }}>
        <KitIcon name="checkmark" size={12} color={colors.success} />
        <Text style={{ fontSize: 11, fontWeight: '500', color: colors.success }}>Finished</Text>
      </View>
    );
  }
  if (listened > 0) {
    return (
      <View style={{ gap: Spacing.xxs }}>
        <View style={{ width: 100 }}>
          <ProgressBar progress={listened / book.durationSeconds} tint={colors.primary} trackColor={colors.muted} />
        </View>
        <Text style={label}>{`${Format.duration(book.durationSeconds - listened)} left`}</Text>
      </View>
    );
  }
  return <Text style={label}>{Format.duration(book.durationSeconds)}</Text>;
}

// MARK: Segmented tabs

/** Native segmented control used for the profile tabs and the book picker scope. */
export function FeedSegmented<T>({
  options,
  title,
  selection,
  onChange,
}: {
  options: readonly T[];
  title: (value: T) => string;
  selection: T;
  onChange: (value: T) => void;
}) {
  return (
    <SegmentedControl
      options={options.map(title)}
      selectedIndex={Math.max(0, options.indexOf(selection))}
      onChange={(index) => {
        void Haptics.selectionAsync();
        onChange(options[index]);
      }}
    />
  );
}
