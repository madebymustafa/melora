import { useState } from 'react';
import { RefreshControl, StyleSheet, View } from 'react-native';

import { nav } from '@/navigation/nav';
import { Spacing, useColors } from '@/theme';
import { Appear, AppText, HeaderIconButton, ScreenHeader, ScreenScroll, Sheet } from '@/ui';

import { ActionMenuHost } from './ActionMenu';
import { FeedComposeButton, FeedPostRow } from './FeedComponents';
import { feedActions, useFeedStore } from './feedStore';
import { NewPostComposer } from './NewPostScreen';

export type FeedScreenProps = { startEmpty?: boolean };

/** Feed tab root: a timeline of posts with a floating compose button. */
export function FeedScreen({ startEmpty = false }: FeedScreenProps) {
  const colors = useColors();
  const allPosts = useFeedStore((s) => s.posts);
  const muted = useFeedStore((s) => s.muted);
  const [loaded, setLoaded] = useState(!startEmpty);
  const [refreshing, setRefreshing] = useState(false);
  const [composing, setComposing] = useState(false);

  const posts = loaded ? allPosts.filter((p) => !muted.includes(p.author.id)) : [];

  const refresh = () => {
    setRefreshing(true);
    setTimeout(() => {
      setLoaded(true);
      setRefreshing(false);
    }, 1000);
  };

  return (
    <ActionMenuHost>
      <View style={{ flex: 1, backgroundColor: colors.background }}>
        <ScreenHeader
          title=""
          left={
            <AppText variant="xlSemibold" numberOfLines={1}>
              Feed
            </AppText>
          }
          right={
            <View style={{ flexDirection: 'row', alignItems: 'center' }}>
              <HeaderIconButton icon="envelope" accessibilityLabel="Messages" onPress={() => nav.messages()} />
              <View>
                <HeaderIconButton icon="bell" accessibilityLabel="Notifications" onPress={() => nav.notifications()} />
                <View
                  pointerEvents="none"
                  style={{ position: 'absolute', top: 8, right: 8, width: 4, height: 4, borderRadius: 2, backgroundColor: colors.destructive }}
                />
              </View>
            </View>
          }
        />
        <ScreenScroll
          refreshControl={<RefreshControl refreshing={refreshing} onRefresh={refresh} tintColor={colors.foregroundMuted} />}
          keyboardShouldPersistTaps="handled"
          contentContainerStyle={{ paddingHorizontal: Spacing.md, paddingTop: Spacing.sm, paddingBottom: 96, flexGrow: 1 }}>
          {posts.length === 0 ? (
            <View style={{ alignItems: 'center', gap: Spacing.xs, paddingHorizontal: Spacing.lg, paddingTop: 160 }}>
              <Appear>
                <AppText variant="lgMedium">Nothing here yet</AppText>
              </Appear>
              <Appear delay={80}>
                <AppText variant="base" color={colors.foregroundMuted} style={{ textAlign: 'center' }}>
                  Pull down to see what readers are saying.
                </AppText>
              </Appear>
            </View>
          ) : (
            <View style={{ gap: Spacing.md + Spacing.xxs }}>
              {posts.map((post, index) => (
                <Appear key={post.id} delay={Math.min(index, 5) * 80} style={{ gap: Spacing.md + Spacing.xxs }}>
                  <FeedPostRow post={post} />
                  {index < posts.length - 1 ? (
                    <View style={{ height: StyleSheet.hairlineWidth, marginLeft: 48, backgroundColor: colors.border }} />
                  ) : null}
                </Appear>
              ))}
            </View>
          )}
        </ScreenScroll>
        <FeedComposeButton onPress={() => setComposing(true)} />
        <Sheet visible={composing} onClose={() => setComposing(false)} detents={['large']}>
          <NewPostComposer
            onClose={() => setComposing(false)}
            onPost={(post) => {
              feedActions.add(post);
              setLoaded(true);
            }}
          />
        </Sheet>
      </View>
    </ActionMenuHost>
  );
}
