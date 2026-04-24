import 'dart:async';
import 'dart:io';

import 'package:audio_session/audio_session.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:just_audio/just_audio.dart';
import 'package:just_audio_background/just_audio_background.dart';
import 'package:path_provider/path_provider.dart';

import 'asset_names.g.dart';
import 'models.dart';

/// Single source of playback state for the whole app (phone UI, mini player,
/// lock screen and notification controls).
///
/// Built on `just_audio` + `just_audio_background`: audio keeps playing in
/// the background with media controls on the lock screen / notification.
/// Every book plays the bundled sample clip; add `assets/audio/<book id>.m4a`
/// for a book-specific file, or return a streaming URL from [_sourceFor].
class PlayerController extends ChangeNotifier {
  PlayerController() {
    _player.positionStream.listen((p) {
      currentTime = p.inMilliseconds / 1000;
      notifyListeners();
    });
    _player.durationStream.listen((d) {
      duration = (d?.inMilliseconds ?? 0) / 1000;
      notifyListeners();
    });
    _player.playerStateStream.listen((s) {
      final playing = s.playing && s.processingState != ProcessingState.completed;
      if (playing != isPlaying) {
        isPlaying = playing;
        notifyListeners();
      }
      if (s.processingState == ProcessingState.completed) _handleEnded();
    });
  }

  final AudioPlayer _player = AudioPlayer();

  Book? book;
  int chapterIndex = 0;
  bool isPlaying = false;
  double currentTime = 0;
  double duration = 0;
  double rate = 1.0;
  DateTime? sleepDeadline;

  /// Full-screen player is showing.
  bool isExpanded = false;

  /// Screens that hide the tab bar and mini player (chats, full-height flows)
  /// increment this while visible.
  int miniPlayerSuppressionCount = 0;
  bool get isMiniPlayerSuppressed => miniPlayerSuppressionCount > 0;

  Chapter? get chapter {
    final b = book;
    if (b == null || chapterIndex < 0 || chapterIndex >= b.chapters.length) return null;
    return b.chapters[chapterIndex];
  }

  double get progress => duration > 0 ? (currentTime / duration).clamp(0, 1) : 0;

  Timer? _sleepTimer;
  String _loadedKey = '';

  static Future<void> configure() async {
    // Web has no background session or lock-screen controls.
    if (kIsWeb) return;
    try {
      await JustAudioBackground.init(
        androidNotificationChannelId: 'com.example.audiobook.playback',
        androidNotificationChannelName: 'Playback',
        androidNotificationOngoing: true,
      );
      final session = await AudioSession.instance;
      await session.configure(const AudioSessionConfiguration.speech());
    } catch (e) {
      debugPrint('Audio setup failed: $e');
    }
  }

  // MARK: Transport

  Future<void> play(Book b, {int chapter = 0}) async {
    if (book?.id != b.id || chapterIndex != chapter) await _load(b, chapter);
    await resume();
  }

  Future<void> prepare(Book b, {int chapter = 0}) => _load(b, chapter);

  void togglePlayPause() => isPlaying ? pause() : resume();

  Future<void> resume() async {
    if (book == null) return;
    isPlaying = true;
    notifyListeners();
    unawaited(_player.play());
  }

  Future<void> pause() async {
    isPlaying = false;
    notifyListeners();
    await _player.pause();
  }

  Future<void> seek(double seconds) async {
    final clamped = seconds.clamp(0, duration > 0 ? duration : 0).toDouble();
    currentTime = clamped;
    notifyListeners();
    await _player.seek(Duration(milliseconds: (clamped * 1000).round()));
  }

  void skip(double seconds) => seek(currentTime + seconds);

  Future<void> nextChapter() async {
    final b = book;
    if (b == null || chapterIndex + 1 >= b.chapters.length) return;
    final wasPlaying = isPlaying;
    await _load(b, chapterIndex + 1);
    if (wasPlaying) await resume();
  }

  Future<void> previousChapter() async {
    final b = book;
    if (b == null) return;
    if (currentTime > 3 || chapterIndex == 0) {
      await seek(0);
      return;
    }
    final wasPlaying = isPlaying;
    await _load(b, chapterIndex - 1);
    if (wasPlaying) await resume();
  }

  Future<void> selectChapter(int index) async {
    final b = book;
    if (b == null) return;
    await _load(b, index);
    await resume();
  }

  void setRate(double value) {
    rate = value;
    _player.setSpeed(value);
    notifyListeners();
  }

  // MARK: Sleep timer

  /// Pauses playback after [minutes]; `null` turns the timer off.
  void setSleepTimer(int? minutes) {
    _sleepTimer?.cancel();
    if (minutes == null) {
      sleepDeadline = null;
      notifyListeners();
      return;
    }
    sleepDeadline = DateTime.now().add(Duration(minutes: minutes));
    _sleepTimer = Timer(Duration(minutes: minutes), () {
      pause();
      sleepDeadline = null;
      notifyListeners();
    });
    notifyListeners();
  }

  // MARK: Mini player suppression

  void suppressMiniPlayer() {
    miniPlayerSuppressionCount++;
    notifyListeners();
  }

  void releaseMiniPlayer() {
    if (miniPlayerSuppressionCount > 0) miniPlayerSuppressionCount--;
    notifyListeners();
  }

  void setExpanded(bool value) {
    isExpanded = value;
    notifyListeners();
  }

  // MARK: Loading

  Future<void> _load(Book b, int chapter) async {
    book = b;
    chapterIndex = chapter;
    currentTime = 0;
    notifyListeners();
    final key = '${b.id}|$chapter';
    if (key == _loadedKey) {
      await _player.seek(Duration.zero);
      return;
    }
    _loadedKey = key;
    try {
      await _player.setAudioSource(await _sourceFor(b, chapter), preload: true);
    } catch (e) {
      debugPrint('Could not load audio: $e');
    }
  }

  Future<AudioSource> _sourceFor(Book b, int chapter) async {
    final chapterTitle = (chapter < b.chapters.length) ? b.chapters[chapter].title : b.title;
    final tag = MediaItem(
      id: '${b.id}-$chapter',
      title: chapterTitle,
      album: b.title,
      artUri: await _artworkUri(b.coverImage),
    );
    final specific = 'assets/audio/${b.id}.m4a';
    final hasSpecific = await rootBundle.load(specific).then((_) => true, onError: (_) => false);
    return AudioSource.asset(hasSpecific ? specific : 'assets/audio/sample.m4a', tag: tag);
  }

  /// Lock-screen artwork needs a file URI, so the cover is copied once to the cache.
  Future<Uri?> _artworkUri(String image) async {
    final path = kitImages[image];
    if (path == null || kIsWeb) return null;
    try {
      final dir = await getTemporaryDirectory();
      final file = File('${dir.path}/artwork-$image${path.substring(path.lastIndexOf('.'))}');
      if (!file.existsSync()) {
        final data = await rootBundle.load(path);
        await file.writeAsBytes(data.buffer.asUint8List());
      }
      return file.uri;
    } catch (_) {
      return null;
    }
  }

  void _handleEnded() {
    final b = book;
    if (b == null) return;
    if (chapterIndex + 1 < b.chapters.length) {
      _load(b, chapterIndex + 1).then((_) => resume());
    } else {
      isPlaying = false;
      _player.pause();
      seek(0);
    }
  }
}
