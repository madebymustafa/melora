import 'package:flutter/material.dart';

import '../../app/nav.dart';
import '../../app/routes.dart';
import '../../core/services.dart';
import '../../design/motion.dart';
import '../../design/theme.dart';
import 'category_art_tile.dart';

/// Grid of all book categories. Tapping a tile opens the category.
class CategoriesScreen extends StatelessWidget {
  const CategoriesScreen({super.key});

  static const _patterns = <PatternCrop>[
    PatternCrop('category-pattern-a', 0.2, 1.6396, 5.2723, -0.5333, -0.8108),
    PatternCrop('category-pattern-a', 0.4, 1.4833, 5.1346, 0, -0.1731),
    PatternCrop('category-pattern-a', 0.2, 1.7722, 5.0979, -0.1889, -1.5402),
    PatternCrop('category-pattern-b', 0.2, 1.6396, 4.5416, -0.5333, -2.7339),
    PatternCrop('category-pattern-b', 0.2, 1.6146, 4.3639, 0, -1.3255),
    PatternCrop('category-pattern-b', 0.2, -1.2137, -3.9429, 1.0692, 3.2692),
    PatternCrop('category-pattern-b', 0.2, 1.6146, 4.3639, -0.2849, -2.4019),
    PatternCrop('category-pattern-b', 0.2, -1.2137, -3.9429, 1.1512, 2.47),
    PatternCrop('category-pattern-b', 0.2, 1.6146, 4.3639, -0.607, -1.087),
    PatternCrop('category-pattern-b', 0.2, -1.2137, -3.9429, 1.2013, 1.4674),
  ];

  @override
  Widget build(BuildContext context) {
    final repo = AppServices.repo;
    final categories = repo.categories;
    return Scaffold(
      backgroundColor: context.colors.background,
      appBar: AppBar(title: const Text('Categories')),
      body: SingleChildScrollView(
        padding: EdgeInsets.fromLTRB(Spacing.md, Spacing.sm, Spacing.md, AppNav.bottomInset(context)),
        child: Column(
          children: [
            for (var row = 0; row < categories.length; row += 2) ...[
              if (row > 0) const SizedBox(height: Spacing.sm),
              Row(
                children: [
                  for (var i = row; i < row + 2; i++) ...[
                    if (i > row) const SizedBox(width: 10),
                    Expanded(
                      child: i < categories.length
                          ? Appear(
                              delay: Duration(milliseconds: (i * 40).clamp(0, 400)),
                              child: Semantics(
                                hint: '${repo.booksInCategory(categories[i].id).length} books',
                                child: Pressable(
                                  onTap: () => Routes.category(context, categories[i]),
                                  child: CategoryArtTile(
                                    name: categories[i].name,
                                    crop: _patterns[i % _patterns.length],
                                  ),
                                ),
                              ),
                            )
                          : const SizedBox.shrink(),
                    ),
                  ],
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
}
