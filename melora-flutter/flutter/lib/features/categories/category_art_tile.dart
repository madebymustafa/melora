import 'package:flutter/material.dart';

import '../../design/components.dart';
import '../../design/theme.dart';

/// How a tile crops a shared pattern artwork exported from the design.
/// Values are fractions of the tile size; a negative width or height means the
/// artwork is turned by 180 degrees.
class PatternCrop {
  const PatternCrop(this.image, this.opacity, this.width, this.height, this.left, this.top);
  final String image;
  final double opacity;
  final double width, height, left, top;
}

/// A 52 pt category chip: elevated surface, cropped artwork texture and the name.
class CategoryArtTile extends StatelessWidget {
  const CategoryArtTile({super.key, required this.name, required this.crop, this.padding = Spacing.md});
  final String name;
  final PatternCrop crop;

  /// Leading/trailing text padding.
  final double padding;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final shape = RoundedSuperellipseBorder(borderRadius: BorderRadius.circular(Radii.lg));
    return Container(
      height: 52,
      clipBehavior: Clip.antiAlias,
      decoration: ShapeDecoration(color: c.elevated, shape: shape),
      foregroundDecoration: ShapeDecoration(
        shape: RoundedSuperellipseBorder(
          borderRadius: BorderRadius.circular(Radii.lg),
          side: BorderSide(color: c.border, width: 0.5),
        ),
      ),
      child: LayoutBuilder(
        builder: (context, box) {
          final w = crop.width.abs() * box.maxWidth;
          final h = crop.height.abs() * box.maxHeight;
          final x = (crop.width < 0 ? crop.left + crop.width : crop.left) * box.maxWidth;
          final y = (crop.height < 0 ? crop.top + crop.height : crop.top) * box.maxHeight;
          return Stack(
            clipBehavior: Clip.hardEdge,
            children: [
              Positioned(
                left: x,
                top: y,
                width: w,
                height: h,
                child: Opacity(
                  opacity: crop.opacity,
                  child: Transform.flip(
                    flipX: crop.width < 0,
                    flipY: crop.height < 0,
                    child: KitImage(crop.image, width: w, height: h, fit: BoxFit.fill),
                  ),
                ),
              ),
              Positioned.fill(
                child: Padding(
                  padding: EdgeInsets.symmetric(horizontal: padding),
                  child: Align(
                    alignment: Alignment.centerLeft,
                    child: Text(
                      name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppType.baseMedium.copyWith(color: c.fg(0.9)),
                    ),
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
