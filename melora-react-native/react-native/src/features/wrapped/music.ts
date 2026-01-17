import { createAudioPlayer, setAudioModeAsync, type AudioPlayer } from 'expo-audio';

const track = require('../../../assets/kit/audio/wrapped-music.m4a');

/**
 * Looping background music for the Wrapped story (Satie's Gymnopédie No. 1, CC0).
 * Fades in and out, pauses while the story is held.
 */
export class WrappedMusic {
  isMuted = false;
  private player: AudioPlayer | null = null;
  private fade: ReturnType<typeof setInterval> | null = null;
  private readonly volume = 0.6;

  start() {
    if (this.player) return;
    void setAudioModeAsync({ playsInSilentMode: true, shouldPlayInBackground: true, interruptionMode: 'doNotMix' });
    const audio = createAudioPlayer(track);
    audio.loop = true;
    audio.volume = 0;
    audio.play();
    this.player = audio;
    this.fadeTo(this.isMuted ? 0 : this.volume, 1500);
  }

  stop() {
    const audio = this.player;
    if (!audio) return;
    this.player = null;
    this.fadeTo(0, 400, audio, () => {
      audio.pause();
      audio.remove();
    });
  }

  setPaused(paused: boolean) {
    if (!this.player) return;
    if (paused) this.player.pause();
    else this.player.play();
  }

  toggleMute() {
    this.isMuted = !this.isMuted;
    this.fadeTo(this.isMuted ? 0 : this.volume, 250);
  }

  private fadeTo(target: number, duration: number, audio = this.player, done?: () => void) {
    if (!audio) return;
    if (this.fade) clearInterval(this.fade);
    const steps = Math.max(1, Math.round(duration / 50));
    const from = audio.volume;
    let step = 0;
    const timer = setInterval(() => {
      step += 1;
      try {
        audio.volume = from + ((target - from) * step) / steps;
      } catch {
        // The player was released.
      }
      if (step >= steps) {
        clearInterval(timer);
        if (this.fade === timer) this.fade = null;
        done?.();
      }
    }, 50);
    this.fade = timer;
  }
}
