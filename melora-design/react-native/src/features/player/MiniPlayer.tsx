import { Platform, Pressable, View } from 'react-native';
import Animated, { FadeIn } from 'react-native-reanimated';

import { chapterProgress, player, usePlayer } from '@/core/player';
import { nav } from '@/navigation/nav';
import { AppText, BookCover, Format, Glass, KitIcon, PressableScale, ProgressBar } from '@/ui';
import { Spacing, useColors } from '@/theme';

import { impactHaptic } from './shared';

export type MiniPlayerProps = { placement: 'regular' | 'inline' };

/**
 * Compact player shown in the tab bar's bottom accessory. Tapping it opens the
 * full player. The inline placement (minimized tab bar) hides the time and +15.
 * On iOS the system container draws the glass; Android gets its own capsule.
 */
export function MiniPlayer({ placement }: MiniPlayerProps) {
  const colors = useColors();
  const book = usePlayer((s) => s.book);
  const isPlaying = usePlayer((s) => s.isPlaying);
  const remaining = usePlayer((s) => s.duration - s.currentTime);
  const progress = usePlayer(chapterProgress);
  const inline = placement === 'inline';
  if (!book) return null;

  const content = (
    <Pressable
      onPress={nav.player}
      accessibilityRole="button"
      accessibilityLabel={`Now playing: ${book.title}. Open player`}
      style={{ flex: 1, justifyContent: 'center' }}>
      <View style={{ flexDirection: 'row', alignItems: 'center', gap: Spacing.sm, paddingHorizontal: Spacing.sm }}>
        <BookCover book={book} width={36} cornerRadius={6} />
        <View style={{ flex: 1, gap: 2 }}>
          <AppText variant="smMedium" numberOfLines={1}>
            {book.title}
          </AppText>
          {!inline ? (
            <AppText variant="xs" color={colors.fg(0.6)} style={{ fontVariant: ['tabular-nums'] }}>
              {Format.clock(remaining)} left
            </AppText>
          ) : null}
        </View>
        <PressableScale
          onPress={() => {
            impactHaptic();
            player.togglePlayPause();
          }}
          accessibilityRole="button"
          accessibilityLabel={isPlaying ? 'Pause' : 'Play'}
          style={{ width: 36, height: 36, alignItems: 'center', justifyContent: 'center' }}>
          <Animated.View key={String(isPlaying)} entering={FadeIn.duration(150)}>
            <KitIcon name={isPlaying ? 'pause.fill' : 'play.fill'} size={18} color={colors.foreground} />
          </Animated.View>
        </PressableScale>
        {!inline ? (
          <PressableScale
            onPress={() => player.skip(15)}
            accessibilityRole="button"
            accessibilityLabel="Forward 15 seconds"
            style={{ width: 36, height: 36, alignItems: 'center', justifyContent: 'center' }}>
            <KitIcon name="goforward.15" size={18} color={colors.foreground} />
          </PressableScale>
        ) : null}
      </View>
      <View pointerEvents="none" style={{ position: 'absolute', left: Spacing.md, right: Spacing.md, bottom: Platform.OS === 'android' ? 4 : 0 }}>
        <ProgressBar progress={progress} tint={colors.fg(0.8)} trackColor={colors.fg(0.12)} />
      </View>
    </Pressable>
  );

  if (Platform.OS === 'android') {
    return (
      <View style={{ paddingHorizontal: Spacing.md, paddingVertical: Spacing.xxs }}>
        <Glass style={{ height: 64, borderRadius: 32, overflow: 'hidden' }}>{content}</Glass>
      </View>
    );
  }
  return <View style={{ flex: 1 }}>{content}</View>;
}
