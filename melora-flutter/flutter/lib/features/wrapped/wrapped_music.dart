import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:just_audio/just_audio.dart';
// The book player owns the app's single background-audio player, so the
// story music runs on a plain (foreground-only) native player instead.
import 'package:just_audio_platform_interface/just_audio_platform_interface.dart';
import 'package:just_audio_platform_interface/method_channel_just_audio.dart';

/// Looping background music for the Wrapped story (`assets/audio/wrapped-music.m4a`,
/// Satie's Gymnopédie No. 1, CC0). Fades in and out, pauses while the story is held.
class WrappedMusic extends ChangeNotifier {
  static const _asset = 'assets/audio/wrapped-music.m4a';
  static const _volume = 0.6;

  AudioPlayer? _player;
  Timer? _fade;
  bool _stopped = false;

  bool isMuted = false;

  Future<void> start() async {
    if (_player != null || _stopped) return;
    final player = AudioPlayer();
    _player = player;
    try {
      await _onNativePlatform(() async {
        await player.setAsset(_asset);
      });
      if (_stopped) return;
      await player.setLoopMode(LoopMode.one);
      await player.setVolume(0);
      unawaited(player.play());
      _fadeTo(isMuted ? 0 : _volume, const Duration(milliseconds: 1500));
    } catch (e) {
      debugPrint('Wrapped music unavailable: $e');
    }
  }

  /// Fades out, then stops and releases the player.
  void stop() {
    _stopped = true;
    final player = _player;
    _player = null;
    if (player == null) return;
    _fadeTo(
      0,
      const Duration(milliseconds: 400),
      player: player,
      then: () async {
        try {
          await player.stop();
        } catch (_) {}
        await _onNativePlatform(player.dispose);
      },
    );
  }

  void setPaused(bool paused) {
    final player = _player;
    if (player == null) return;
    if (paused) {
      player.pause();
    } else {
      player.play();
    }
  }

  void toggleMute() {
    isMuted = !isMuted;
    _fadeTo(isMuted ? 0 : _volume, const Duration(milliseconds: 250));
    notifyListeners();
  }

  void _fadeTo(double target, Duration duration, {AudioPlayer? player, Future<void> Function()? then}) {
    final p = player ?? _player;
    if (p == null) return;
    _fade?.cancel();
    final from = p.volume;
    const tick = Duration(milliseconds: 30);
    final steps = (duration.inMilliseconds / tick.inMilliseconds).ceil().clamp(1, 1000);
    var step = 0;
    _fade = Timer.periodic(tick, (timer) {
      step++;
      final t = step / steps;
      p.setVolume(from + (target - from) * t).catchError((_) {});
      if (step >= steps) {
        timer.cancel();
        then?.call();
      }
    });
  }

  /// Runs [action] with just_audio's own platform so this player does not
  /// replace the book player's background session.
  static Future<void> _onNativePlatform(Future<void> Function() action) async {
    final previous = JustAudioPlatform.instance;
    if (kIsWeb || previous is MethodChannelJustAudio) return action();
    JustAudioPlatform.instance = MethodChannelJustAudio();
    try {
      await action();
    } finally {
      JustAudioPlatform.instance = previous;
    }
  }

  @override
  void dispose() {
    stop();
    super.dispose();
  }
}
