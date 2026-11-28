import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/routing/app_routes.dart';
import '../../../../core/theming/app_spacing.dart';
import '../../../../core/widgets/max_width_center.dart';
import '../../../../core/widgets/premium_card.dart';
import '../../../../core/widgets/premium_scaffold.dart';
import '../../domain/entities/bible_books.dart';

/// The Bible reader's entry point — browse by book, independent of any
/// Bible Study course/lesson. Old Testament and New Testament are shown
/// as two labeled sections of the same fixed 66-book list.
class BibleBooksScreen extends StatelessWidget {
  const BibleBooksScreen({super.key});

  static const int _oldTestamentCount = 39;

  @override
  Widget build(BuildContext context) {
    return PremiumScaffold(
      title: 'The Bible',
      actions: [
        TextButton(
          onPressed: () => context.push(AppRoutes.offlineBibles),
          child: const Text('KJV'),
        ),
      ],
      body: SafeArea(
        child: MaxWidthCenter(
          child: ListView(
            padding: const EdgeInsets.all(AppSpacing.lg),
            children: [
              const _SectionLabel('Old Testament'),
              const SizedBox(height: AppSpacing.sm),
              for (final book in bibleBooks.take(_oldTestamentCount))
                _BookTile(book: book),
              const SizedBox(height: AppSpacing.lg),
              const _SectionLabel('New Testament'),
              const SizedBox(height: AppSpacing.sm),
              for (final book in bibleBooks.skip(_oldTestamentCount))
                _BookTile(book: book),
            ],
          ),
        ),
      ),
    );
  }
}

class _SectionLabel extends StatelessWidget {
  const _SectionLabel(this.label);

  final String label;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    return Text(
      label.toUpperCase(),
      style: Theme.of(context).textTheme.labelSmall?.copyWith(
        color: scheme.onSurfaceVariant,
        letterSpacing: 1,
      ),
    );
  }
}

class _BookTile extends StatelessWidget {
  const _BookTile({required this.book});

  final (String name, int chapterCount) book;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.sm),
      child: PremiumCard(
        onTap: () => context.push(AppRoutes.bibleBook(book.$1)),
        child: Row(
          children: [
            Expanded(
              child: Text(book.$1, style: Theme.of(context).textTheme.titleSmall),
            ),
            Text(
              '${book.$2} ${book.$2 == 1 ? 'chapter' : 'chapters'}',
              style: Theme.of(context).textTheme.labelSmall?.copyWith(
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
