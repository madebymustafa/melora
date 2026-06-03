import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../app/routes.dart';
import '../../core/models.dart';
import '../../core/services.dart';
import '../../design/components.dart';
import '../../design/controls.dart';
import '../../design/glass.dart';
import '../../design/kit_icon.dart';
import '../../design/motion.dart';
import '../../design/theme.dart';
import '../player_extras/bookmarks_sheet.dart';
import '../player_extras/share_book_sheet.dart';
import 'player_sheets.dart';
import 'player_theme.dart';

/// Full-screen player ("Listening").
///
/// A radial glow in the cover color sits behind plain white controls: toolbar,
/// cover with title, chapter row, scrubber, transport controls and a footer
/// with the sleep timer. Skipping shows a short "+15 sec" confirmation pill.
class PlayerScreen extends StatelessWidget {
  const PlayerScreen({super.key});

  @override
  Widget build(BuildContext context) => const PlayerDark(child: _PlayerBody());
}

class _PlayerBody extends StatefulWidget {
  const _PlayerBody();

  @override
  State<_PlayerBody> createState() => _PlayerBodyState();
}

/// Foreground color of the player (it always sits on a dark backdrop).
const _ink = Color(0xFFFAFAFA);

class _PlayerBodyState extends State<_PlayerBody> {
  double? _scrubValue;
  String _skipLabel = '';
  bool _skipVisible = false;
  Timer? _skipTimer;

  @override
  void dispose() {
    _skipTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        backgroundColor: Colors.black,
        body: ListenableBuilder(
          listenable: AppServices.player,
          builder: (context, _) {
            final book = AppServices.player.book;
            if (book == null) return const SizedBox.expand();
            return _content(context, book);
          },
        ),
      ),
    );
  }

  Widget _content(BuildContext context, Book book) {
    final tint = hexColor(book.coverColor);
    return Stack(
      fit: StackFit.expand,
      children: [
        _PlayerBackground(tint: tint),
        SafeArea(
          child: DefaultTextStyle.merge(
            style: const TextStyle(color: _ink),
            child: IconTheme.merge(
              data: const IconThemeData(color: _ink),
              child: Column(
                children: [
                  _toolbar(context, book),
                  Padding(
                    padding: const EdgeInsets.only(top: Spacing.lg + Spacing.xxl),
                    child: _bookDetail(book),
                  ),
                  const Spacer(),
                  const SizedBox(height: Spacing.md),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: Spacing.lg),
                    child: _info(context),
                  ),
                  Padding(
                    padding: const EdgeInsets.only(top: Spacing.sm),
                    child: _controls(context),
                  ),
                  _footer(context),
                ],
              ),
            ),
          ),
        ),
        _skipOverlay(),
      ],
    );
  }

  // MARK: Sheets

  void _showChapters() => showAppSheet(context, builder: (_) => const SizedBox(height: 560, child: ChaptersSheet()));

  void _showSleep() => showAppSheet(context, builder: (_) => const SizedBox(height: 340, child: SleepTimerSheet()));

  void _showBookmarks() => showAppSheet(context, builder: (_) => const BookmarksSheet());

  void _showShare(Book book) => showShareBookSheet(context, book);

  // MARK: Toolbar

  Widget _toolbar(BuildContext context, Book book) {
    return SizedBox(
      height: 40,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: Spacing.md),
        child: Stack(
          alignment: Alignment.center,
          children: [
            Row(
              children: [
                _PlainButton(
                  label: 'Close',
                  onTap: () => Navigator.of(context).pop(),
                  child: const KitIcon('chevron.down', size: 24, color: _ink),
                ),
                const Spacer(),
                _PlainButton(
                  label: 'Gift this book',
                  onTap: () => Routes.gift(context, book),
                  child: const KitIcon('gift', size: 20, color: _ink),
                ),
                const SizedBox(width: Spacing.md),
                _PlainButton(
                  label: 'Share',
                  onTap: () => _showShare(book),
                  child: const KitIcon('square.and.arrow.up', size: 20, color: _ink),
                ),
              ],
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 64),
              child: Text(
                book.title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w500, color: _ink),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // MARK: Cover

  Widget _bookDetail(Book book) {
    final player = AppServices.player;
    final author = AppServices.repo.author(book.authorId)?.name ?? '';
    return Column(
      children: [
        Appear(
          delay: const Duration(milliseconds: 50),
          scale: 0.9,
          offset: 20,
          child: AnimatedScale(
            scale: player.isPlaying ? 1 : 0.92,
            duration: const Duration(milliseconds: 500),
            curve: Motion.pop,
            child: BookCover.book(book, width: 256, radius: Radii.sm),
          ),
        ),
        const SizedBox(height: Spacing.lg),
        Appear(
          delay: const Duration(milliseconds: 100),
          child: SizedBox(
            width: 296,
            child: Column(
              children: [
                _ScaledLine(
                  book.title,
                  style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w600, color: _ink),
                ),
                const SizedBox(height: Spacing.xs),
                _ScaledLine(author, style: TextStyle(fontSize: 16, color: _ink.withValues(alpha: 0.8))),
              ],
            ),
          ),
        ),
      ],
    );
  }

  // MARK: Chapter + scrubber

  Widget _info(BuildContext context) {
    final player = AppServices.player;
    final value = _scrubValue ?? player.currentTime;
    final total = math.max(player.duration, 1.0);
    final labelStyle = TextStyle(
      fontSize: 13,
      color: _ink.withValues(alpha: 0.7),
      fontFeatures: const [FontFeature.tabularFigures()],
    );
    return Column(
      children: [
        Row(
          children: [
            Expanded(
              child: AnimatedSwitcher(
                duration: const Duration(milliseconds: 300),
                layoutBuilder: (current, previous) =>
                    Stack(alignment: Alignment.centerLeft, children: [...previous, ?current]),
                child: Text(
                  player.chapter?.title ?? '',
                  key: ValueKey(player.chapterIndex),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: _ink),
                ),
              ),
            ),
            _PlainButton(
              label: 'Chapters',
              onTap: _showChapters,
              child: const KitIcon('list.bullet', size: 24, color: _ink),
            ),
          ],
        ),
        const SizedBox(height: Spacing.sm + Spacing.xs),
        AppSlider(
          value: value.clamp(0, total).toDouble(),
          max: total,
          color: _ink,
          onChangeStart: (_) => HapticFeedback.selectionClick(),
          onChanged: (v) => setState(() => _scrubValue = v),
          onChangeEnd: (v) {
            AppServices.player.seek(v);
            HapticFeedback.selectionClick();
            setState(() => _scrubValue = null);
          },
        ),
        const SizedBox(height: Spacing.sm),
        Row(
          children: [
            Text(Format.clock(value), style: labelStyle),
            const Spacer(),
            Text(Format.clock(total), style: labelStyle),
          ],
        ),
      ],
    );
  }

  // MARK: Controls

  Widget _controls(BuildContext context) {
    final player = AppServices.player;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: Spacing.md),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          _transportButton(
            label: 'Download',
            onTap: () => showToast(context, 'Saved for offline listening'),
            child: const KitIcon('arrow.down.circle', size: 28, color: _ink),
          ),
          const SizedBox(width: Spacing.xl),
          _transportButton(
            label: 'Back 15 seconds',
            onTap: () => _skip(-15),
            child: const _SkipIcon(asset: 'icon-rotate-ccw', label: '15'),
          ),
          const SizedBox(width: Spacing.xl),
          Pressable(
            semanticLabel: player.isPlaying ? 'Pause' : 'Play',
            onTap: () {
              HapticFeedback.mediumImpact();
              player.togglePlayPause();
            },
            child: Container(
              width: 54,
              height: 54,
              decoration: const BoxDecoration(color: _ink, shape: BoxShape.circle),
              alignment: Alignment.center,
              child: AnimatedSwitcher(
                duration: const Duration(milliseconds: 200),
                transitionBuilder: (child, a) => ScaleTransition(
                  scale: a,
                  child: FadeTransition(opacity: a, child: child),
                ),
                child: KitIcon(
                  player.isPlaying ? 'icon-pause-solid' : 'icon-play-solid',
                  key: ValueKey(player.isPlaying),
                  size: 24,
                  color: Colors.black,
                ),
              ),
            ),
          ),
          const SizedBox(width: Spacing.xl),
          _transportButton(
            label: 'Forward 15 seconds',
            onTap: () => _skip(15),
            child: const _SkipIcon(asset: 'icon-rotate-cw', label: '15'),
          ),
          const SizedBox(width: Spacing.xl),
          _transportButton(
            label: 'Bookmarks',
            onTap: _showBookmarks,
            child: const KitIcon('bookmark', size: 28, color: _ink),
          ),
        ],
      ),
    );
  }

  Widget _transportButton({required String label, required VoidCallback onTap, required Widget child}) => Pressable(
    semanticLabel: label,
    onTap: onTap,
    child: SizedBox(width: 44, height: 44, child: Center(child: child)),
  );

  void _skip(double seconds) {
    AppServices.player.skip(seconds);
    _skipTimer?.cancel();
    setState(() {
      _skipLabel = seconds > 0 ? '+${seconds.toInt()} sec' : '${seconds.toInt()} sec';
      _skipVisible = true;
    });
    _skipTimer = Timer(const Duration(seconds: 1), () {
      if (mounted) setState(() => _skipVisible = false);
    });
  }

  /// Dimmed player with a centered confirmation pill while skipping.
  Widget _skipOverlay() {
    return IgnorePointer(
      child: AnimatedOpacity(
        opacity: _skipVisible ? 1 : 0,
        duration: Duration(milliseconds: _skipVisible ? 200 : 250),
        curve: _skipVisible ? Curves.easeOut : Curves.easeIn,
        child: ColoredBox(
          color: Colors.black.withValues(alpha: 0.75),
          child: Center(
            child: Glass(
              child: SizedBox(
                width: 188,
                height: 51,
                child: Center(
                  child: Text(
                    _skipLabel,
                    style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500, color: _ink),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  // MARK: Footer

  Widget _footer(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(Spacing.md, Spacing.md, Spacing.md, Spacing.md - Spacing.xs),
      child: Row(
        children: [
          _PlainButton(
            label: 'Play on another device',
            onTap: () => showToast(context, 'No nearby devices found'),
            child: const SizedBox(
              width: 44,
              height: 44,
              child: Center(child: KitIcon('icon-cast', size: 16, color: _ink)),
            ),
          ),
          const Spacer(),
          ListenableBuilder(
            listenable: AppServices.player,
            builder: (context, _) => _PlainButton(
              label: AppServices.player.sleepDeadline == null ? 'Sleep timer' : 'Sleep timer on',
              onTap: _showSleep,
              child: const SizedBox(
                width: 44,
                height: 44,
                child: Center(child: KitIcon('moon', size: 16, color: _ink)),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// MARK: - Background

/// Radial glow in the cover color fading to black.
class _PlayerBackground extends StatelessWidget {
  const _PlayerBackground({required this.tint});
  final Color tint;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) {
      final w = box.maxWidth, h = box.maxHeight;
      final shortest = math.max(1.0, math.min(w, h));
      return DecoratedBox(
        decoration: BoxDecoration(
          color: Colors.black,
          gradient: RadialGradient(
            center: Alignment(0, (190 / 874) * 2 - 1),
            radius: h * 0.58 / shortest,
            colors: [tint, Colors.black],
          ),
        ),
      );
    },
  );
}

// MARK: - Pieces

/// Borderless tappable icon or label.
class _PlainButton extends StatelessWidget {
  const _PlainButton({required this.label, required this.onTap, required this.child});
  final String label;
  final VoidCallback onTap;
  final Widget child;

  @override
  Widget build(BuildContext context) => Pressable(semanticLabel: label, scale: 0.9, onTap: onTap, child: child);
}

/// Circular arrow with the skip interval inside.
class _SkipIcon extends StatelessWidget {
  const _SkipIcon({required this.asset, required this.label});
  final String asset;
  final String label;

  @override
  Widget build(BuildContext context) => SizedBox(
    width: 28,
    height: 28,
    child: Stack(
      alignment: Alignment.center,
      children: [
        KitIcon(asset, size: 28, color: _ink),
        Text(
          label,
          style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w500, color: _ink),
        ),
      ],
    ),
  );
}

/// One line of text that shrinks down to 80 % before truncating.
class _ScaledLine extends StatelessWidget {
  const _ScaledLine(this.text, {required this.style});
  final String text;
  final TextStyle style;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) {
      final painter = TextPainter(
        text: TextSpan(text: text, style: style),
        maxLines: 1,
        textDirection: Directionality.of(context),
        textScaler: MediaQuery.textScalerOf(context),
      )..layout();
      final fit = painter.width <= 0 ? 1.0 : (box.maxWidth / painter.width).clamp(0.8, 1.0);
      painter.dispose();
      return Text(
        text,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        textAlign: TextAlign.center,
        style: style.copyWith(fontSize: (style.fontSize ?? 14) * fit),
      );
    },
  );
}
