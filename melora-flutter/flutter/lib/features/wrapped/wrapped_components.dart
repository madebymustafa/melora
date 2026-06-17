import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:share_plus/share_plus.dart';

import '../../design/kit_icon.dart';
import '../../design/motion.dart';
import '../../design/theme.dart';

// MARK: - Slide palette

/// Flat colors of a Wrapped slide.
class WrappedPalette {
  const WrappedPalette(this.background, this.ink, this.accent, this.surface);
  final Color background;
  final Color ink;
  final Color accent;
  final Color surface;
}

/// Identity of each Wrapped slide, in playback order.
enum WrappedSlide {
  intro(WrappedPalette(Color(0xFF0F766E), Colors.white, Color(0xFFFACC15), Color(0x24FFFFFF))),
  topShelf(WrappedPalette(Color(0xFFFEF3C7), Color(0xFF7C2D12), Color(0xFFB45309), Color(0x147C2D12))),
  authors(WrappedPalette(Color(0xFFD8B4FE), Color(0xFF581C87), Color(0xFFFACC15), Color(0xFFFDE68A))),
  genres(WrappedPalette(Color(0xFF4C1D95), Colors.white, Color(0xFFE879F9), Color(0x1FFFFFFF))),
  narrators(WrappedPalette(Color(0xFF047857), Colors.white, Color(0xFFFBBF24), Color(0x1FFFFFFF))),
  badges(WrappedPalette(Color(0xFFFFEDD5), Color(0xFF7C2D12), Color(0xFFEA580C), Color(0x147C2D12)));

  const WrappedSlide(this.palette);
  final WrappedPalette palette;
}

// MARK: - Content

/// A ranked row (genre or narrator).
class WrappedRanked {
  const WrappedRanked(this.name, this.detail);
  final String name;
  final String detail;
}

/// A named image (author portrait or badge).
class WrappedPicture {
  const WrappedPicture(this.name, this.image);
  final String name;
  final String image;
}

/// Copy and artwork shown on the Wrapped slides.
class WrappedContent {
  static const covers = [
    'wrapped-cover-oblomov',
    'wrapped-cover-war-and-peace',
    'wrapped-cover-diary-of-a-madman',
    'wrapped-cover-crime-and-punishment',
    'wrapped-cover-war-and-peace-audio',
    'wrapped-cover-notes-from-underground',
  ];

  static const topAuthor = WrappedPicture('Fyodor Dostoevsky', 'wrapped-author-dostoevsky');

  static const authors = [
    WrappedPicture('Yuval Noah Harari', 'wrapped-author-harari'),
    WrappedPicture('Frank Herbert', 'wrapped-author-herbert'),
    WrappedPicture('George Orwell', 'wrapped-author-orwell'),
    WrappedPicture('Ivan Goncharov', 'wrapped-author-goncharov'),
    WrappedPicture('J.R.R. Tolkien', 'wrapped-author-tolkien'),
    WrappedPicture('Leo Tolstoy', 'wrapped-author-tolstoy'),
  ];

  static const genres = [
    WrappedRanked('Fantasy', '184 hours'),
    WrappedRanked('Classics', '49 hours'),
    WrappedRanked('Sci-Fi', '30 hours'),
    WrappedRanked('Non-Fiction', '18 hours'),
    WrappedRanked('Philosophy', '16 hours'),
    WrappedRanked('Adventure', '2 hours'),
  ];

  static const narrators = [
    WrappedRanked('Marisol Quinn', '8 Book'),
    WrappedRanked('Theo Harlan', '5 Book'),
    WrappedRanked('Priya Desai', '3 Book'),
    WrappedRanked('Gideon Ashford', '3 Book'),
    WrappedRanked('Lena Okafor', '2 Book'),
    WrappedRanked('AI Voice – Nova', '1 Book'),
  ];

  static const badges = [
    WrappedPicture('Page Turner', 'badge-page-turner'),
    WrappedPicture('Classics', 'badge-classics'),
    WrappedPicture('Russian Classics', 'badge-russian-classics'),
    WrappedPicture('The Historian', 'badge-the-historian'),
    WrappedPicture('100 Club', 'badge-100-club'),
  ];
}

// MARK: - Shared pieces

/// Title flanked by laurel branches.
class WrappedLaurelTitle extends StatelessWidget {
  const WrappedLaurelTitle({super.key, required this.title, required this.ink});
  final String title;
  final Color ink;

  @override
  Widget build(BuildContext context) {
    Widget laurel() => SvgPicture.asset(
      'assets/icons/wrapped-laurel.svg',
      width: 28.7,
      height: 51.3,
      colorFilter: ColorFilter.mode(ink, BlendMode.srcIn),
    );
    return Semantics(
      header: true,
      label: title,
      child: ExcludeSemantics(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 46),
          child: Row(
            children: [
              laurel(),
              const SizedBox(width: Spacing.sm),
              Expanded(
                child: Text(
                  title,
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.w600, color: ink),
                ),
              ),
              const SizedBox(width: Spacing.sm),
              Transform.flip(flipX: true, child: laurel()),
            ],
          ),
        ),
      ),
    );
  }
}

/// Scalloped rank seal such as "#1".
class WrappedRankSeal extends StatelessWidget {
  const WrappedRankSeal({super.key, required this.rank, required this.fill, required this.ink, this.size = 28});
  final int rank;
  final Color fill;
  final Color ink;
  final double size;

  @override
  Widget build(BuildContext context) => SizedBox(
    width: size,
    height: size,
    child: Stack(
      alignment: Alignment.center,
      children: [
        SvgPicture.asset(
          'assets/icons/wrapped-seal.svg',
          width: size,
          height: size,
          fit: BoxFit.fill,
          colorFilter: ColorFilter.mode(fill, BlendMode.srcIn),
        ),
        Text(
          '#$rank',
          style: TextStyle(fontSize: size * 0.4, fontWeight: FontWeight.w600, color: ink, height: 1),
        ),
      ],
    ),
  );
}

/// White capsule share button that sends the Wrapped summary.
class WrappedShareButton extends StatelessWidget {
  const WrappedShareButton({super.key, required this.text});
  final String text;

  @override
  Widget build(BuildContext context) => Pressable(
    onTap: () => SharePlus.instance.share(ShareParams(text: text)),
    semanticLabel: 'Share',
    child: Container(
      height: 40,
      decoration: const ShapeDecoration(color: Colors.white, shape: StadiumBorder()),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const KitIcon('square.and.arrow.up', size: 16, color: Colors.black),
          const SizedBox(width: Spacing.xs),
          Text('Share', style: AppType.smMedium.copyWith(color: Colors.black)),
        ],
      ),
    ),
  );
}

/// Ranked rows with dividers, used by genres and narrators.
class WrappedRankedList extends StatelessWidget {
  const WrappedRankedList({super.key, required this.rows, required this.palette});
  final List<WrappedRanked> rows;
  final WrappedPalette palette;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        for (var i = 0; i < rows.length; i++)
          Appear(
            delay: const Duration(milliseconds: 100) + Motion.stagger * i,
            child: Container(
              padding: const EdgeInsets.symmetric(vertical: Spacing.sm),
              foregroundDecoration: i < rows.length - 1
                  ? _DividerDecoration(palette.ink.withValues(alpha: 0.18))
                  : null,
              child: Row(
                children: [
                  WrappedRankSeal(
                    rank: i + 1,
                    fill: palette.accent,
                    ink: Colors.black.withValues(alpha: 0.8),
                    size: 32,
                  ),
                  const SizedBox(width: Spacing.sm),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(rows[i].name, style: AppType.baseMedium.copyWith(color: palette.ink)),
                        const SizedBox(height: Spacing.xxs),
                        Text(rows[i].detail, style: AppType.xs.copyWith(color: palette.ink.withValues(alpha: 0.6))),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
      ],
    );
  }
}

/// Hairline along the bottom edge, inset by the seal width.
class _DividerDecoration extends Decoration {
  const _DividerDecoration(this.color);
  final Color color;

  @override
  BoxPainter createBoxPainter([VoidCallback? onChanged]) => _DividerPainter(color);
}

class _DividerPainter extends BoxPainter {
  _DividerPainter(this.color);
  final Color color;

  @override
  void paint(Canvas canvas, Offset offset, ImageConfiguration configuration) {
    final size = configuration.size ?? Size.zero;
    canvas.drawRect(
      Rect.fromLTWH(offset.dx + 44, offset.dy + size.height - 0.5, size.width - 44, 0.5),
      Paint()..color = color,
    );
  }
}

/// A horizontal wavy line used as a decorative underline.
class WrappedWave extends StatelessWidget {
  const WrappedWave({super.key, required this.color, this.lineWidth = 2, this.wavelength = 8});
  final Color color;
  final double lineWidth;
  final double wavelength;

  @override
  Widget build(BuildContext context) =>
      CustomPaint(painter: _WavePainter(color, lineWidth, wavelength), size: const Size(double.infinity, 6));
}

class _WavePainter extends CustomPainter {
  _WavePainter(this.color, this.lineWidth, this.wavelength);
  final Color color;
  final double lineWidth;
  final double wavelength;

  @override
  void paint(Canvas canvas, Size size) {
    final mid = size.height / 2, amp = size.height / 2;
    final path = Path()..moveTo(0, mid);
    var x = 0.0;
    var step = 0;
    while (x < size.width) {
      final end = (x + wavelength).clamp(0, size.width).toDouble();
      path.quadraticBezierTo(x + wavelength / 2, mid + (step.isEven ? -amp : amp) * 2, end, mid);
      x += wavelength;
      step++;
    }
    canvas.drawPath(
      path,
      Paint()
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeWidth = lineWidth,
    );
  }

  @override
  bool shouldRepaint(_WavePainter old) => old.color != color || old.lineWidth != lineWidth;
}
