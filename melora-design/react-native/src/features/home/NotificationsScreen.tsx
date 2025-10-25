import * as Haptics from 'expo-haptics';
import { Image } from 'expo-image';
import { useState } from 'react';
import { Pressable, RefreshControl, StyleSheet, View } from 'react-native';
import Animated, { FadeIn, FadeOut, LinearTransition } from 'react-native-reanimated';

import type { Book } from '@/core/models';
import { repo } from '@/core/repository';
import { kitImages } from '@/generated/images';
import { nav } from '@/navigation/nav';
import { p3Hex, Radius, Spacing, useColors } from '@/theme';
import {
  Appear,
  AppText,
  HeaderIconButton,
  KitIcon,
  KitImage,
  PressableScale,
  ScreenHeader,
  ScreenScroll,
  SegmentedControl,
} from '@/ui';

import { likerImages, notificationFilters, sampleNotifications, type AppNotification } from './notificationsData';

export type NotificationsScreenProps = { onClose: () => void };

/**
 * Notification center: a filter control on top of one card listing the
 * notifications, with inline friend-request actions and a release banner.
 */
export function NotificationsScreen({ onClose }: NotificationsScreenProps) {
  const colors = useColors();
  const [items, setItems] = useState(sampleNotifications);
  const [filterIndex, setFilterIndex] = useState(0);
  const [refreshing, setRefreshing] = useState(false);
  const filter = notificationFilters[filterIndex].id;
  const visible = filter === 'all' ? items : items.filter((n) => n.group === filter);

  const remove = (id: string) => setItems((list) => list.filter((n) => n.id !== id));
  const markRead = (id: string) => setItems((list) => list.map((n) => (n.id === id && n.isUnread ? { ...n, isUnread: false } : n)));
  const markAllRead = () => setItems((list) => list.map((n) => ({ ...n, isUnread: false })));
  const openBook = (book: Book) => {
    onClose();
    nav.book(book.id);
  };

  return (
    <View style={{ flex: 1, backgroundColor: colors.background }}>
      <ScreenHeader
        title="Notifications"
        left={<HeaderIconButton icon="xmark" onPress={onClose} accessibilityLabel="Close" />}
        right={<HeaderIconButton icon="icon-settings-2" onPress={markAllRead} accessibilityLabel="Mark all as read" />}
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
        }>
        <View
          style={{
            marginHorizontal: Spacing.md,
            marginTop: Spacing.xs,
            marginBottom: Spacing.md,
            padding: Spacing.md,
            backgroundColor: colors.elevated,
            borderRadius: Radius.lg,
            borderCurve: 'continuous',
            borderWidth: 0.5,
            borderColor: colors.border,
          }}>
          <View style={{ paddingBottom: Spacing.xs }}>
            <SegmentedControl
              options={notificationFilters.map((f) => f.title)}
              selectedIndex={filterIndex}
              onChange={(i) => {
                setFilterIndex(i);
                void Haptics.selectionAsync();
              }}
            />
          </View>
          {visible.map((item, index) => (
            <Animated.View key={item.id} layout={LinearTransition.springify().dampingRatio(0.8)} exiting={FadeOut.duration(200)}>
              <Appear delay={Math.min(index * 50, 400)}>
                <Pressable onPress={() => markRead(item.id)}>
                  <NotificationRow
                    item={item}
                    book={item.bookId ? repo.book(item.bookId) : undefined}
                    onOpenBook={openBook}
                    onRespond={() => remove(item.id)}
                  />
                </Pressable>
              </Appear>
              {index < visible.length - 1 ? (
                <View style={{ height: 0.5, backgroundColor: colors.border, marginLeft: 48 }} />
              ) : null}
            </Animated.View>
          ))}
          {visible.length === 0 ? (
            <Animated.View entering={FadeIn} style={{ alignItems: 'center', gap: Spacing.xs, paddingVertical: Spacing.xxl }}>
              <KitIcon name="bell.slash" size={40} color={colors.foregroundMuted} />
              <AppText variant="lgMedium" color={colors.foregroundMuted}>
                No notifications
              </AppText>
              <AppText variant="sm" color={colors.foregroundMuted}>
                You&apos;re all caught up.
              </AppText>
            </Animated.View>
          ) : null}
        </View>
      </ScreenScroll>
    </View>
  );
}

function NotificationRow({
  item,
  book,
  onOpenBook,
  onRespond,
}: {
  item: AppNotification;
  book?: Book;
  onOpenBook: (book: Book) => void;
  onRespond: () => void;
}) {
  const colors = useColors();
  return (
    <View style={{ flexDirection: 'row', alignItems: 'flex-start', gap: Spacing.md, paddingVertical: Spacing.md }}>
      <LeadingVisual item={item} />
      <View style={{ flex: 1, gap: Spacing.xxs }}>
        <AppText style={{ fontSize: 14 }}>
          {item.actor ? (
            <>
              <AppText style={{ fontSize: 14, fontWeight: '500' }}>{item.actor}</AppText>
              <AppText style={{ fontSize: 14 }} color={colors.fg(0.6)}>
                {' → '}
              </AppText>
              <AppText style={{ fontSize: 14 }} color={colors.fg(0.8)}>
                {item.title}
              </AppText>
            </>
          ) : (
            <AppText style={{ fontSize: 14, fontWeight: '500' }}>{item.title}</AppText>
          )}
        </AppText>
        {item.subtitle ? <BoldText text={item.subtitle} color={colors.fg(0.8)} /> : null}
        {item.kind === 'release' && book ? <ReleaseCard book={book} onPress={() => onOpenBook(book)} /> : null}
        {item.kind === 'like' ? <LikerStack /> : null}
        <AppText style={{ fontSize: 12 }} color={colors.fg(0.6)}>
          {item.time}
        </AppText>
        {item.kind === 'friendRequest' ? (
          <View style={{ flexDirection: 'row', gap: Spacing.xs, paddingTop: Spacing.xs }}>
            <PressableScale
              onPress={onRespond}
              accessibilityRole="button"
              style={{ height: 36, paddingHorizontal: Spacing.lg, borderRadius: 18, backgroundColor: colors.primary, justifyContent: 'center' }}>
              <AppText style={{ fontSize: 14, fontWeight: '500' }} color={colors.primaryForeground}>
                Accept
              </AppText>
            </PressableScale>
            <PressableScale
              onPress={onRespond}
              accessibilityRole="button"
              style={{ height: 36, paddingHorizontal: Spacing.md, borderRadius: 18, borderWidth: 1, borderColor: colors.border, justifyContent: 'center' }}>
              <AppText style={{ fontSize: 14, fontWeight: '500' }} color={colors.fg(0.8)}>
                Decline
              </AppText>
            </PressableScale>
          </View>
        ) : null}
      </View>
      {item.isUnread ? (
        <Animated.View
          entering={FadeIn}
          exiting={FadeOut}
          style={{ width: 8, height: 8, borderRadius: 4, backgroundColor: colors.successBright, marginTop: Spacing.xs }}
        />
      ) : null}
    </View>
  );
}

/** Renders `**bold**` spans in medium weight. */
function BoldText({ text, color }: { text: string; color: string }) {
  const parts = text.split('**');
  return (
    <AppText style={{ fontSize: 12 }} color={color}>
      {parts.map((part, i) =>
        i % 2 === 1 ? (
          <AppText key={i} style={{ fontSize: 12, fontWeight: '700' }} color={color}>
            {part}
          </AppText>
        ) : (
          part
        ),
      )}
    </AppText>
  );
}

function LeadingVisual({ item }: { item: AppNotification }) {
  const colors = useColors();
  const circle = { width: 32, height: 32, borderRadius: 16, alignItems: 'center', justifyContent: 'center' } as const;
  switch (item.kind) {
    case 'release':
      return (
        <View style={[circle, { backgroundColor: colors.isDark ? p3Hex('#FBCFE8') : p3Hex('#FCE7F3') }]}>
          <AppText style={{ fontSize: 16 }}>{'\u{1F389}'}</AppText>
        </View>
      );
    case 'goal':
      return (
        <View style={{ width: 32, height: 32, padding: 7, borderRadius: Radius.sm, backgroundColor: colors.muted }}>
          <KitImage name="logo-icon" contentFit="contain" style={{ width: 18, height: 18 }} />
        </View>
      );
    case 'like':
      return (
        <View style={[circle, { backgroundColor: colors.muted }]}>
          <KitIcon name="icon-thumbs-up" size={16} color={colors.foreground} />
        </View>
      );
    case 'download':
      return (
        <View style={[circle, { backgroundColor: colors.success }]}>
          <KitIcon name="icon-download" size={16} color="#FFFFFF" />
        </View>
      );
    default:
      return item.avatarImage ? <KitImage name={item.avatarImage} style={{ width: 32, height: 32, borderRadius: 16 }} /> : null;
  }
}

function LikerStack() {
  const colors = useColors();
  const ring = { width: 28, height: 28, borderRadius: 14, borderWidth: 2, borderColor: colors.elevated, overflow: 'hidden' } as const;
  return (
    <View style={{ flexDirection: 'row', paddingVertical: Spacing.xxs }}>
      {likerImages.map((name, i) => (
        <View key={name} style={[ring, { marginLeft: i === 0 ? 0 : -7 }]}>
          <KitImage name={name} style={StyleSheet.absoluteFill} />
        </View>
      ))}
      <View style={[ring, { marginLeft: -7, backgroundColor: colors.muted, alignItems: 'center', justifyContent: 'center' }]}>
        <AppText style={{ fontSize: 11, fontWeight: '500' }}>KL</AppText>
      </View>
    </View>
  );
}

function ReleaseCard({ book, onPress }: { book: Book; onPress: () => void }) {
  const source = kitImages[book.coverImage as keyof typeof kitImages];
  return (
    <PressableScale onPress={onPress} accessibilityRole="button" style={{ paddingVertical: Spacing.xxs }}>
      <View style={{ height: 183, borderRadius: Radius.md, borderCurve: 'continuous', overflow: 'hidden', justifyContent: 'center' }}>
        <Image source={source} style={StyleSheet.absoluteFill} contentFit="cover" blurRadius={6} />
        <View style={[StyleSheet.absoluteFill, { backgroundColor: 'rgba(0,0,0,0.35)' }]} />
        <View style={{ flexDirection: 'row', alignItems: 'center', gap: Spacing.md, paddingLeft: Spacing.lg }}>
          <View
            style={{
              borderRadius: Radius.sm,
              shadowColor: '#000',
              shadowOpacity: 0.4,
              shadowRadius: 8,
              shadowOffset: { width: 0, height: 4 },
              elevation: 6,
            }}>
            <KitImage name={book.coverImage} style={{ width: 110, height: 142, borderRadius: Radius.sm }} />
          </View>
          <View style={{ flexDirection: 'row', alignItems: 'center', gap: Spacing.xs }}>
            <View style={{ width: 36, height: 36, borderRadius: 18, backgroundColor: '#FAFAFA', alignItems: 'center', justifyContent: 'center' }}>
              <KitIcon name="icon-play-solid" size={16} color="#000000" />
            </View>
            <AppText style={{ fontSize: 14, fontWeight: '500' }} color="#FFFFFF">
              {'Listen\nNow'}
            </AppText>
          </View>
        </View>
      </View>
    </PressableScale>
  );
}
