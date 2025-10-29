import * as Haptics from 'expo-haptics';
import { StatusBar } from 'expo-status-bar';
import { useEffect, useRef, useState, type ReactNode } from 'react';
import { ActionSheetIOS, ActivityIndicator, Linking, Platform, StyleSheet, useWindowDimensions, View } from 'react-native';
import Animated, { FadeIn, FadeOut, useAnimatedStyle, useSharedValue, withSpring } from 'react-native-reanimated';
import { useSafeAreaInsets } from 'react-native-safe-area-context';
import Svg, { Defs, RadialGradient, Rect, Stop } from 'react-native-svg';

import type { Book } from '@/core/models';
import { player, usePlayer, currentChapter } from '@/core/player';
import { repo } from '@/core/repository';
import { nav } from '@/navigation/nav';
import { AppSlider, AppText, BookCover, Format, Glass, KitIcon, PressableScale, Sheet, Appear } from '@/ui';
import { darkColors, Radius, Spacing } from '@/theme';

import { BookmarksSheet } from './BookmarksSheet';
import { ChaptersSheet, SleepTimerSheet } from './PlayerSheets';
import { ShareBookSheet } from './ShareBookSheet';
import { impactHaptic, selectionHaptic, successHaptic } from './shared';

export type PlayerScreenProps = { onClose: () => void };

type PlayerSheet = 'chapters' | 'sleep' | 'bookmarks' | 'share';
type DownloadState = 'idle' | 'downloading' | 'done';

/** Foreground of the player: it always sits on a dark, cover-tinted backdrop. */
const ink = darkColors.foreground;
const inkAlpha = darkColors.fg;

/**
 * Full-screen player ("Listening"). A radial glow in the cover color sits
 * behind plain light controls: toolbar, cover with title, chapter row,
 * scrubber, transport controls and a footer with the output and sleep timer.
 * Skipping shows a short "+15 sec" confirmation pill.
 */
export function PlayerScreen({ onClose }: PlayerScreenProps) {
  const book = usePlayer((s) => s.book);
  if (!book) return <View style={{ flex: 1, backgroundColor: '#000' }} />;
  return <PlayerContent book={book} onClose={onClose} />;
}

function PlayerContent({ book, onClose }: { book: Book; onClose: () => void }) {
  const insets = useSafeAreaInsets();
  const [sheet, setSheet] = useState<PlayerSheet | null>(null);
  const [skipLabel, setSkipLabel] = useState<string | null>(null);
  const [download, setDownload] = useState<DownloadState>('idle');
  const skipTimer = useRef<ReturnType<typeof setTimeout> | null>(null);
  const closeSheet = () => setSheet(null);

  useEffect(() => () => {
    if (skipTimer.current) clearTimeout(skipTimer.current);
  }, []);

  useEffect(() => {
    if (download !== 'downloading') return;
    const t = setTimeout(() => {
      setDownload('done');
      successHaptic();
    }, 1500);
    return () => clearTimeout(t);
  }, [download]);

  const skip = (seconds: number) => {
    player.skip(seconds);
    if (skipTimer.current) clearTimeout(skipTimer.current);
    setSkipLabel(seconds > 0 ? `+${seconds} sec` : `${seconds} sec`);
    skipTimer.current = setTimeout(() => setSkipLabel(null), 1000);
  };

  const openOutput = () => {
    if (Platform.OS === 'android') {
      Linking.sendIntent('android.settings.panel.action.VOLUME').catch(() => {});
      return;
    }
    ActionSheetIOS.showActionSheetWithOptions(
      { title: 'Play On', options: ['This iPhone', 'Cancel'], cancelButtonIndex: 1 },
      () => {},
    );
  };

  return (
    <View style={{ flex: 1, backgroundColor: '#000' }}>
      <StatusBar style="light" />
      <PlayerBackground tint={book.coverColor} />

      <View style={{ flex: 1, paddingTop: insets.top, paddingBottom: insets.bottom }}>
        {/* Toolbar */}
        <View style={styles.toolbar}>
          <ToolbarButton icon="chevron.down" size={24} onPress={onClose} label="Close" />
          <View style={{ flex: 1 }} />
          <ToolbarButton icon="gift" size={20} onPress={() => nav.gift(book.id)} label="Gift this book" />
          <ToolbarButton icon="square.and.arrow.up" size={20} onPress={() => setSheet('share')} label="Share" />
          <View pointerEvents="none" style={[StyleSheet.absoluteFill, { alignItems: 'center', justifyContent: 'center', paddingHorizontal: 64 }]}>
            <AppText numberOfLines={1} color={ink} style={{ fontSize: 16, fontWeight: '500' }}>
              {book.title}
            </AppText>
          </View>
        </View>

        <BookDetail book={book} />

        <View style={{ flex: 1, minHeight: Spacing.md }} />

        <Scrubber onChapters={() => setSheet('chapters')} />

        {/* Transport controls */}
        <View style={styles.controls}>
          <TransportButton
            label={download === 'done' ? 'Remove download' : 'Download'}
            onPress={() => setDownload((d) => (d === 'idle' ? 'downloading' : d === 'done' ? 'idle' : d))}>
            {download === 'downloading' ? (
              <ActivityIndicator color={ink} />
            ) : (
              <KitIcon name={download === 'done' ? 'checkmark.circle' : 'arrow.down.circle'} size={28} color={ink} />
            )}
          </TransportButton>
          <TransportButton label="Back 15 seconds" onPress={() => skip(-15)}>
            <SkipIcon asset="icon-rotate-ccw" />
          </TransportButton>
          <PlayButton />
          <TransportButton label="Forward 15 seconds" onPress={() => skip(15)}>
            <SkipIcon asset="icon-rotate-cw" />
          </TransportButton>
          <TransportButton label="Bookmarks" onPress={() => setSheet('bookmarks')}>
            <KitIcon name="bookmark" size={28} color={ink} />
          </TransportButton>
        </View>

        {/* Footer */}
        <View style={styles.footer}>
          <PressableScale onPress={openOutput} accessibilityLabel="Audio output" style={styles.footerButton}>
            <KitIcon name="icon-cast" size={16} color={ink} />
          </PressableScale>
          <View style={{ flex: 1 }} />
          <PressableScale onPress={() => setSheet('sleep')} accessibilityLabel="Sleep timer" style={styles.footerButton}>
            <KitIcon name="moon" size={16} color={ink} />
          </PressableScale>
        </View>
      </View>

      {skipLabel ? (
        <Animated.View
          pointerEvents="none"
          entering={FadeIn.duration(200)}
          exiting={FadeOut.duration(250)}
          style={[StyleSheet.absoluteFill, { backgroundColor: 'rgba(0,0,0,0.75)', alignItems: 'center', justifyContent: 'center' }]}>
          <Glass style={{ width: 188, height: 51, borderRadius: 25.5, alignItems: 'center', justifyContent: 'center' }}>
            <AppText variant="baseMedium" color={ink}>
              {skipLabel}
            </AppText>
          </Glass>
        </Animated.View>
      ) : null}

      <Sheet visible={sheet === 'chapters'} onClose={closeSheet} detents={['medium', 'large']}>
        <ChaptersSheet onClose={closeSheet} />
      </Sheet>
      <Sheet visible={sheet === 'sleep'} onClose={closeSheet}>
        <SleepTimerSheet onClose={closeSheet} />
      </Sheet>
      <Sheet visible={sheet === 'bookmarks'} onClose={closeSheet} detents={['medium', 'large']}>
        <BookmarksSheet onClose={closeSheet} />
      </Sheet>
      <Sheet visible={sheet === 'share'} onClose={closeSheet} detents={['large']}>
        <ShareBookSheet bookId={book.id} onClose={closeSheet} />
      </Sheet>
    </View>
  );
}

/** Radial glow in the cover color fading to black, as in the design. */
function PlayerBackground({ tint }: { tint: string }) {
  const { width, height } = useWindowDimensions();
  return (
    <Svg width={width} height={height} style={StyleSheet.absoluteFill} pointerEvents="none">
      <Defs>
        <RadialGradient id="playerGlow" cx={width / 2} cy={(height * 190) / 874} r={height * 0.58} gradientUnits="userSpaceOnUse">
          <Stop offset="0" stopColor={tint} />
          <Stop offset="1" stopColor="#000000" />
        </RadialGradient>
      </Defs>
      <Rect x={0} y={0} width={width} height={height} fill="url(#playerGlow)" />
    </Svg>
  );
}

function BookDetail({ book }: { book: Book }) {
  const isPlaying = usePlayer((s) => s.isPlaying);
  const scale = useSharedValue(isPlaying ? 1 : 0.92);
  useEffect(() => {
    scale.value = withSpring(isPlaying ? 1 : 0.92, { duration: 500, dampingRatio: 0.7 });
  }, [isPlaying, scale]);
  const coverStyle = useAnimatedStyle(() => ({ transform: [{ scale: scale.value }] }));
  const author = repo.author(book.authorId);

  return (
    <View style={{ alignItems: 'center', gap: Spacing.lg, paddingTop: Spacing.lg + Spacing.xxl }}>
      <Appear delay={50} scale={0.9} offset={20}>
        <Animated.View style={coverStyle}>
          <BookCover book={book} width={256} cornerRadius={Radius.sm} />
        </Animated.View>
      </Appear>
      <Appear delay={100} style={{ width: 296, maxWidth: '100%', alignItems: 'center', gap: Spacing.xs }}>
        <AppText numberOfLines={1} adjustsFontSizeToFit minimumFontScale={0.8} color={ink} style={{ fontSize: 22, fontWeight: '600', textAlign: 'center' }}>
          {book.title}
        </AppText>
        <AppText numberOfLines={1} adjustsFontSizeToFit minimumFontScale={0.8} color={inkAlpha(0.8)} style={{ fontSize: 16, textAlign: 'center' }}>
          {author?.name ?? ''}
        </AppText>
      </Appear>
    </View>
  );
}

/** Chapter title, list button and the native scrubber (seeks on release). */
function Scrubber({ onChapters }: { onChapters: () => void }) {
  const chapterTitle = usePlayer((s) => currentChapter(s)?.title ?? '');
  const chapterIndex = usePlayer((s) => s.chapterIndex);
  const currentTime = usePlayer((s) => s.currentTime);
  const duration = usePlayer((s) => s.duration);
  const [scrubValue, setScrubValue] = useState<number | null>(null);
  const total = Math.max(duration, 1);
  const value = Math.min(Math.max(scrubValue ?? currentTime, 0), total);

  return (
    <View style={{ paddingHorizontal: Spacing.lg, gap: Spacing.sm + Spacing.xs }}>
      <View style={{ flexDirection: 'row', alignItems: 'center' }}>
        <Animated.View key={chapterIndex} entering={FadeIn.duration(250)} style={{ flex: 1 }}>
          <AppText numberOfLines={1} color={ink} style={{ fontSize: 14, fontWeight: '600' }}>
            {chapterTitle}
          </AppText>
        </Animated.View>
        <PressableScale onPress={onChapters} hitSlop={8} accessibilityLabel="Chapters">
          <KitIcon name="list.bullet" size={24} color={ink} />
        </PressableScale>
      </View>
      <View style={{ gap: Spacing.sm }}>
        <AppSlider
          colorScheme="dark"
          value={value}
          min={0}
          max={total}
          tint={ink}
          onValueChange={(v) => {
            if (scrubValue == null) selectionHaptic();
            setScrubValue(v);
          }}
          onSlidingComplete={(v) => {
            player.seek(v);
            setScrubValue(null);
            selectionHaptic();
          }}
        />
        <View style={{ flexDirection: 'row', justifyContent: 'space-between' }}>
          <AppText color={inkAlpha(0.7)} style={styles.time}>
            {Format.clock(value)}
          </AppText>
          <AppText color={inkAlpha(0.7)} style={styles.time}>
            {Format.clock(total)}
          </AppText>
        </View>
      </View>
    </View>
  );
}

function PlayButton() {
  const isPlaying = usePlayer((s) => s.isPlaying);
  return (
    <PressableScale
      onPress={() => {
        impactHaptic(Haptics.ImpactFeedbackStyle.Medium);
        player.togglePlayPause();
      }}
      accessibilityRole="button"
      accessibilityLabel={isPlaying ? 'Pause' : 'Play'}
      style={{ width: 54, height: 54, borderRadius: 27, backgroundColor: ink, alignItems: 'center', justifyContent: 'center' }}>
      <Animated.View key={String(isPlaying)} entering={FadeIn.duration(150)}>
        <KitIcon name={isPlaying ? 'icon-pause-solid' : 'icon-play-solid'} size={24} color="#000000" />
      </Animated.View>
    </PressableScale>
  );
}

function ToolbarButton({ icon, size, onPress, label }: { icon: string; size: number; onPress: () => void; label: string }) {
  return (
    <PressableScale onPress={onPress} accessibilityRole="button" accessibilityLabel={label} style={{ width: 36, height: 40, alignItems: 'center', justifyContent: 'center' }}>
      <KitIcon name={icon} size={size} color={ink} />
    </PressableScale>
  );
}

function TransportButton({ onPress, label, children }: { onPress: () => void; label: string; children: ReactNode }) {
  return (
    <PressableScale onPress={onPress} accessibilityRole="button" accessibilityLabel={label} style={{ width: 44, height: 44, alignItems: 'center', justifyContent: 'center' }}>
      {children}
    </PressableScale>
  );
}

function SkipIcon({ asset }: { asset: string }) {
  return (
    <View style={{ width: 28, height: 28, alignItems: 'center', justifyContent: 'center' }}>
      <KitIcon name={asset} size={28} color={ink} style={StyleSheet.absoluteFill} />
      <AppText color={ink} style={{ fontSize: 11, fontWeight: '500' }}>
        15
      </AppText>
    </View>
  );
}

const styles = StyleSheet.create({
  toolbar: {
    height: 40,
    flexDirection: 'row',
    alignItems: 'center',
    paddingHorizontal: Spacing.md - 6,
  },
  controls: {
    flexDirection: 'row',
    alignItems: 'center',
    justifyContent: 'center',
    gap: Spacing.xl,
    paddingTop: Spacing.sm + Spacing.md,
    paddingBottom: Spacing.md,
  },
  footer: {
    flexDirection: 'row',
    alignItems: 'center',
    paddingHorizontal: Spacing.md,
    paddingTop: Spacing.md,
    paddingBottom: Spacing.md - Spacing.xs,
  },
  footerButton: { width: 44, height: 44, alignItems: 'center', justifyContent: 'center' },
  time: { fontSize: 13, fontVariant: ['tabular-nums'] },
});
