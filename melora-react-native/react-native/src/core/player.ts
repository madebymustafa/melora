import { createAudioPlayer, setAudioModeAsync, type AudioPlayer } from 'expo-audio';
import { create } from 'zustand';

import type { Book, Chapter } from './models';
import { repo } from './repository';

/**
 * Single source of truth for audio playback.
 *
 * - Plays in the background and shows lock-screen / notification controls.
 * - Every book plays the bundled sample (`assets/kit/audio/sample.m4a`). To use
 *   real audio, return a URL or bundled file per book from `audioSource(book)`.
 * - The full player, the mini player and every screen read from this store:
 *
 * ```tsx
 * const book = usePlayer((s) => s.book);
 * const isPlaying = usePlayer((s) => s.isPlaying);
 * player.play(book);
 * ```
 */

type PlayerState = {
  book: Book | null;
  chapterIndex: number;
  isPlaying: boolean;
  currentTime: number;
  duration: number;
  rate: number;
  /** Sleep timer end time (ms since epoch), if set. */
  sleepDeadline: number | null;
  /** Number of visible full-height screens (chats) that hide the mini player. */
  miniPlayerSuppressionCount: number;
};

export const usePlayer = create<PlayerState>(() => ({
  book: null,
  chapterIndex: 0,
  isPlaying: false,
  currentTime: 0,
  duration: 0,
  rate: 1,
  sleepDeadline: null,
  miniPlayerSuppressionCount: 0,
}));

const sample = require('../../assets/kit/audio/sample.m4a');

/** Audio for a book: the shared sample clip. Replace with streaming URLs. */
function audioSource(_book: Book) {
  return sample;
}

let audio: AudioPlayer | null = null;
let sleepTimer: ReturnType<typeof setTimeout> | null = null;
let lockScreenActive = false;

function ensureAudio(): AudioPlayer {
  if (audio) return audio;
  void setAudioModeAsync({ playsInSilentMode: true, shouldPlayInBackground: true, interruptionMode: 'doNotMix' });
  audio = createAudioPlayer(null, { updateInterval: 250 });
  audio.addListener('playbackStatusUpdate', (status) => {
    const s = usePlayer.getState();
    const patch: Partial<PlayerState> = { currentTime: status.currentTime };
    if (status.duration > 0 && status.duration !== s.duration) patch.duration = status.duration;
    if (status.playing !== s.isPlaying && !status.isBuffering) patch.isPlaying = status.playing;
    usePlayer.setState(patch);
    if (status.didJustFinish) handleEnded();
  });
  return audio;
}

function load(book: Book, chapterIndex: number) {
  const a = ensureAudio();
  usePlayer.setState({ book, chapterIndex, currentTime: 0, duration: 0 });
  a.replace(audioSource(book));
  updateLockScreen();
}

function handleEnded() {
  const { book, chapterIndex } = usePlayer.getState();
  if (!book) return;
  if (chapterIndex + 1 < book.chapters.length) {
    load(book, chapterIndex + 1);
    player.resume();
  } else {
    usePlayer.setState({ isPlaying: false });
    player.seek(0);
  }
}

/** Shows the current book on the lock screen / media notification (activated once, then updated). */
function updateLockScreen() {
  const { book, chapterIndex, isPlaying } = usePlayer.getState();
  if (!audio || !book) return;
  const metadata = {
    title: book.chapters[chapterIndex]?.title ?? book.title,
    artist: repo.author(book.authorId)?.name,
    albumTitle: book.title,
  };
  try {
    if (lockScreenActive) {
      audio.updateLockScreenMetadata(metadata);
    } else if (isPlaying) {
      lockScreenActive = true;
      audio.setActiveForLockScreen(true, metadata, { showSeekForward: true, showSeekBackward: true });
    }
  } catch {
    // Lock screen controls are optional.
  }
}

export const player = {
  /** Loads a book (if different) and starts playing. */
  play(book: Book, chapter = 0) {
    const s = usePlayer.getState();
    if (s.book?.id !== book.id || s.chapterIndex !== chapter) load(book, chapter);
    player.resume();
  },
  /** Loads a book without starting playback (e.g. to restore the last session). */
  prepare(book: Book, chapter = 0) {
    load(book, chapter);
  },
  resume() {
    const { book, rate } = usePlayer.getState();
    if (!book || !audio) return;
    audio.play();
    audio.setPlaybackRate(rate);
    usePlayer.setState({ isPlaying: true });
    updateLockScreen();
  },
  pause() {
    audio?.pause();
    usePlayer.setState({ isPlaying: false });
  },
  togglePlayPause() {
    if (usePlayer.getState().isPlaying) player.pause();
    else player.resume();
  },
  seek(seconds: number) {
    const { duration } = usePlayer.getState();
    const clamped = Math.min(Math.max(0, seconds), duration || seconds);
    usePlayer.setState({ currentTime: clamped });
    void audio?.seekTo(clamped);
  },
  skip(by: number) {
    player.seek(usePlayer.getState().currentTime + by);
  },
  nextChapter() {
    const { book, chapterIndex, isPlaying } = usePlayer.getState();
    if (!book || chapterIndex + 1 >= book.chapters.length) return;
    load(book, chapterIndex + 1);
    if (isPlaying) player.resume();
  },
  previousChapter() {
    const { book, chapterIndex, currentTime, isPlaying } = usePlayer.getState();
    if (!book) return;
    if (currentTime > 3 || chapterIndex === 0) {
      player.seek(0);
      return;
    }
    load(book, chapterIndex - 1);
    if (isPlaying) player.resume();
  },
  selectChapter(index: number) {
    const { book } = usePlayer.getState();
    if (!book) return;
    load(book, index);
    player.resume();
  },
  setRate(rate: number) {
    usePlayer.setState({ rate });
    if (usePlayer.getState().isPlaying) audio?.setPlaybackRate(rate);
  },
  /** Pauses playback after `minutes`. Pass `null` to cancel. */
  setSleepTimer(minutes: number | null) {
    if (sleepTimer) clearTimeout(sleepTimer);
    sleepTimer = null;
    if (minutes == null) {
      usePlayer.setState({ sleepDeadline: null });
      return;
    }
    usePlayer.setState({ sleepDeadline: Date.now() + minutes * 60_000 });
    sleepTimer = setTimeout(() => {
      player.pause();
      usePlayer.setState({ sleepDeadline: null });
    }, minutes * 60_000);
  },
  /** True when a book is loaded. */
  isLoaded() {
    return usePlayer.getState().book != null;
  },
  /** Shows the most recently listened book in the mini player (mock). */
  restoreLastBook() {
    if (usePlayer.getState().book) return;
    const id = Object.keys(repo.user.progress).sort()[0];
    const book = repo.book(id);
    if (book) player.prepare(book);
  },
  /** Hide the mini player while a full-height screen (chat) is visible. Returns the undo function. */
  suppressMiniPlayer(): () => void {
    usePlayer.setState((s) => ({ miniPlayerSuppressionCount: s.miniPlayerSuppressionCount + 1 }));
    return () => usePlayer.setState((s) => ({ miniPlayerSuppressionCount: s.miniPlayerSuppressionCount - 1 }));
  },
};

/** The current chapter, if any. */
export function currentChapter(s: PlayerState): Chapter | undefined {
  return s.book?.chapters[s.chapterIndex];
}

/** 0…1 progress within the current chapter. */
export function chapterProgress(s: PlayerState): number {
  return s.duration > 0 ? Math.min(1, s.currentTime / s.duration) : 0;
}
