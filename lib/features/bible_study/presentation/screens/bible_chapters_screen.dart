import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/routing/app_routes.dart';
import '../../../../core/theming/app_radii.dart';
import '../../../../core/theming/app_spacing.dart';
import '../../../../core/widgets/max_width_center.dart';
import '../../../../core/widgets/premium_scaffold.dart';

/// A chapter-number grid for one book, reached from `BibleBooksScreen`.
class BibleChaptersScreen extends StatelessWidget {
  const BibleChaptersScreen({
    required this.book,
    required this.chapterCount,
    super.key,
  });

  final String book;
  final int chapterCount;

  @override
  Widget build(BuildContext context) {
    return PremiumScaffold(
      title: book,
      body: SafeArea(
        child: MaxWidthCenter(
          child: LayoutBuilder(
            builder: (context, constraints) {
              // Constraint-based column count, not a fixed number: a
              // compact phone fits ~5 columns of a 56dp number tile,
              // a tablet's wider MaxWidthCenter content area fits more
              // rather than leaving the extra width unused.
              final int columns = (constraints.maxWidth / 56)
                  .floor()
                  .clamp(4, 10);
              return GridView.builder(
                padding: const EdgeInsets.all(AppSpacing.lg),
                gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: columns,
                  mainAxisSpacing: AppSpacing.sm,
                  crossAxisSpacing: AppSpacing.sm,
                ),
                itemCount: chapterCount,
                itemBuilder: (context, index) {
                  final int chapter = index + 1;
                  return _ChapterTile(book: book, chapter: chapter);
                },
              );
            },
          ),
        ),
      ),
    );
  }
}

class _ChapterTile extends StatelessWidget {
  const _ChapterTile({required this.book, required this.chapter});

  final String book;
  final int chapter;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    return Material(
      color: scheme.surfaceContainer,
      borderRadius: AppRadii.mdRadius,
      child: InkWell(
        borderRadius: AppRadii.mdRadius,
        onTap: () => context.push(AppRoutes.bibleChapter(book, chapter)),
        child: Center(
          child: Text('$chapter', style: Theme.of(context).textTheme.titleSmall),
        ),
      ),
    );
  }
}
