import { useState } from 'react';
import { Alert, Pressable, RefreshControl, StyleSheet, View } from 'react-native';
import Svg, { Path } from 'react-native-svg';

import { nav } from '@/navigation/nav';
import { Spacing, useColors } from '@/theme';
import { Appear, AppText, KitIcon, PressableScale, ScreenHeader, ScreenScroll, Sheet } from '@/ui';

import { ActionMenuHost, useShowMenu } from './ActionMenu';
import {
  copyText,
  FeedComposeButton,
  FeedCountButton,
  FeedCountLabel,
  FeedDivider,
  FeedPostRow,
  FeedVerifiedBadge,
  ProfileAvatar,
} from './FeedComponents';
import { FeedMock, type FeedComment } from './feedModels';
import { feedActions, useFeedStore } from './feedStore';
import { NewPostComposer } from './NewPostScreen';

export type PostDetailScreenProps = { postId: string };

/** A post with its comment thread. */
export function PostDetailScreen({ postId }: PostDetailScreenProps) {
  const colors = useColors();
  const post = useFeedStore((s) => s.posts.find((p) => p.id === postId));
  const [comments, setComments] = useState<FeedComment[]>(() => FeedMock.comments());
  const [composing, setComposing] = useState(false);
  const [refreshing, setRefreshing] = useState(false);

  const update = (id: string, change: (c: FeedComment) => FeedComment) => {
    const walk = (list: FeedComment[]): FeedComment[] =>
      list.map((c) => (c.id === id ? change(c) : { ...c, replies: walk(c.replies) }));
    setComments((list) => walk(list));
  };

  return (
    <ActionMenuHost>
      <View style={{ flex: 1, backgroundColor: colors.background }}>
        <ScreenHeader title="Post" />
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
          contentContainerStyle={{ paddingHorizontal: Spacing.md, paddingTop: Spacing.sm, paddingBottom: 96 }}>
          <View style={{ gap: Spacing.md + Spacing.xxs }}>
            {post ? (
              <Appear>
                <FeedPostRow post={post} isDetail onComment={() => setComposing(true)} />
              </Appear>
            ) : null}
            <FeedDivider />
            {comments.map((comment) => (
              <Appear key={comment.id} delay={80}>
                <CommentThread comment={comment} onUpdate={update} onComment={() => setComposing(true)} />
              </Appear>
            ))}
          </View>
        </ScreenScroll>
        <FeedComposeButton onPress={() => setComposing(true)} />
        <Sheet visible={composing} onClose={() => setComposing(false)} detents={['large']}>
          <NewPostComposer onClose={() => setComposing(false)} onPost={feedActions.add} />
        </Sheet>
      </View>
    </ActionMenuHost>
  );
}

// MARK: Comment thread

/** A top-level comment followed by its replies, joined by curved connector lines. */
function CommentThread({
  comment,
  onUpdate,
  onComment,
}: {
  comment: FeedComment;
  onUpdate: (id: string, change: (c: FeedComment) => FeedComment) => void;
  onComment: () => void;
}) {
  const colors = useColors();
  const [midYs, setMidYs] = useState<Record<string, number>>({});
  const [height, setHeight] = useState(0);
  const ends = comment.replies.map((r) => midYs[r.id]).filter((y): y is number => y != null).sort((a, b) => a - b);

  return (
    <View style={{ gap: Spacing.md + Spacing.xxs }} onLayout={(e) => setHeight(e.nativeEvent.layout.height)}>
      {ends.length > 0 ? (
        <Svg pointerEvents="none" width={48} height={height} style={StyleSheet.absoluteFill}>
          <Path d={threadPath(ends)} stroke={colors.border} strokeWidth={1} fill="none" />
        </Svg>
      ) : null}
      <CommentRow comment={comment} onUpdate={onUpdate} onComment={onComment} />
      {comment.replies.map((reply) => (
        <View key={reply.id} style={{ gap: Spacing.md + Spacing.xxs }}>
          <FeedDivider />
          <View
            style={{ paddingLeft: 40 }}
            onLayout={(e) => {
              const y = e.nativeEvent.layout.y + 16;
              setMidYs((prev) => (prev[reply.id] === y ? prev : { ...prev, [reply.id]: y }));
            }}>
            <CommentRow comment={reply} onUpdate={onUpdate} onComment={onComment} />
          </View>
        </View>
      ))}
      <FeedDivider />
    </View>
  );
}

/** Vertical line from the parent avatar with an elbow into each reply avatar. */
function threadPath(ends: number[]): string {
  const x = 16;
  const radius = 14;
  const reach = 36;
  const last = ends[ends.length - 1];
  let d = `M ${x} 36 L ${x} ${last - radius}`;
  for (const y of ends) {
    d += ` M ${x} ${y - radius} Q ${x} ${y} ${x + radius} ${y} L ${reach} ${y}`;
  }
  return d;
}

function CommentRow({
  comment,
  onUpdate,
  onComment,
}: {
  comment: FeedComment;
  onUpdate: (id: string, change: (c: FeedComment) => FeedComment) => void;
  onComment: () => void;
}) {
  const colors = useColors();
  const showMenu = useShowMenu();
  return (
    <View style={{ flexDirection: 'row', alignItems: 'flex-start', gap: Spacing.sm }}>
      <PressableScale onPress={() => nav.publicProfile(comment.author.id)} accessibilityRole="button" accessibilityLabel={comment.author.name}>
        <ProfileAvatar symbol={comment.author.avatarSymbol} image={comment.author.avatarImage} size={32} />
      </PressableScale>
      <View style={{ flex: 1, gap: Spacing.xs }}>
        <View style={{ flexDirection: 'row', alignItems: 'center', gap: Spacing.xxs, minHeight: 20 }}>
          <AppText variant="baseMedium" numberOfLines={1} style={{ flexShrink: 1 }}>
            {comment.author.name}
          </AppText>
          {comment.author.isVerified ? <FeedVerifiedBadge /> : null}
          <View style={{ flex: 1 }} />
          <Pressable
            hitSlop={10}
            accessibilityRole="button"
            accessibilityLabel="More"
            onPress={() =>
              showMenu(
                [
                  { label: 'Copy text', icon: 'doc.on.doc', onPress: () => void copyText(comment.text) },
                  {
                    label: 'Report',
                    icon: 'flag',
                    destructive: true,
                    onPress: () => Alert.alert('Report sent', 'Thanks for letting us know. We will review this comment.'),
                  },
                ],
                comment.author.name,
              )
            }>
            <KitIcon name="ellipsis" size={14} color={colors.fg(0.7)} />
          </Pressable>
        </View>
        <AppText variant="sm" color={colors.fg(0.7)}>
          {comment.text}
        </AppText>
        <View style={{ flexDirection: 'row', alignItems: 'center' }}>
          <View style={{ flex: 1, alignItems: 'flex-start' }}>
            <FeedCountLabel symbol="bubble.left" count={comment.commentCount} onPress={onComment} />
          </View>
          <View style={{ flex: 1, alignItems: 'flex-start' }}>
            <FeedCountButton
              symbol="heart"
              activeSymbol="heart.fill"
              count={comment.likes}
              isActive={comment.isLiked}
              activeColor={colors.destructive}
              bursts
              onPress={() =>
                onUpdate(comment.id, (c) => ({ ...c, isLiked: !c.isLiked, likes: c.likes + (c.isLiked ? -1 : 1) }))
              }
            />
          </View>
          <View style={{ flex: 1, alignItems: 'flex-start' }}>
            <FeedCountButton
              symbol="bookmark"
              activeSymbol="bookmark.fill"
              count={comment.saves}
              isActive={comment.isSaved}
              onPress={() =>
                onUpdate(comment.id, (c) => ({ ...c, isSaved: !c.isSaved, saves: c.saves + (c.isSaved ? -1 : 1) }))
              }
            />
          </View>
        </View>
      </View>
    </View>
  );
}
