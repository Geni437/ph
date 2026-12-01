import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../../core/routing/app_routes.dart';
import '../../../../core/theming/app_radii.dart';
import '../../../../core/theming/app_spacing.dart';
import '../../../../core/widgets/max_width_center.dart';
import '../../../../core/widgets/premium_scaffold.dart';
import '../../../../core/widgets/premium_segmented_control.dart';
import '../../domain/entities/bible_books.dart';

enum _Testament { old, newT }

/// The Bible reader's entry point: browse by book. A switch picks the Old
/// or New Testament, and the books sit in one grouped list rather than 66
/// separate cards.
class BibleBooksScreen extends StatefulWidget {
  const BibleBooksScreen({super.key});

  @override
  State<BibleBooksScreen> createState() => _BibleBooksScreenState();
}

class _BibleBooksScreenState extends State<BibleBooksScreen> {
  static const int _oldTestamentCount = 39;
  _Testament _testament = _Testament.old;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final List<(String, int)> books =
        (_testament == _Testament.old ? bibleBooks.take(_oldTestamentCount) : bibleBooks.skip(_oldTestamentCount))
            .toList();
    return PremiumScaffold(
      title: 'The Bible',
      actions: [
        IconButton(
          tooltip: 'Offline Bibles',
          onPressed: () => context.push(AppRoutes.offlineBibles),
          icon: const Icon(LucideIcons.download),
        ),
      ],
      body: SafeArea(
        top: false,
        child: MaxWidthCenter(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(AppSpacing.xl, AppSpacing.sm, AppSpacing.xl, AppSpacing.xxxl),
            children: [
              PremiumSegmentedControl<_Testament>(
                segments: const [
                  PremiumSegment(value: _Testament.old, label: 'Old Testament'),
                  PremiumSegment(value: _Testament.newT, label: 'New Testament'),
                ],
                selected: _testament,
                onChanged: (t) => setState(() => _testament = t),
              ),
              const SizedBox(height: AppSpacing.lg),
              Material(
                color: scheme.surfaceContainer,
                borderRadius: AppRadii.cardSmRadius,
                clipBehavior: Clip.antiAlias,
                child: Column(
                  children: [
                    for (int i = 0; i < books.length; i++) ...[
                      if (i != 0) Divider(height: 1, indent: AppSpacing.lg, color: scheme.outlineVariant),
                      _BookRow(book: books[i]),
                    ],
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _BookRow extends StatelessWidget {
  const _BookRow({required this.book});

  final (String name, int chapterCount) book;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final TextTheme text = Theme.of(context).textTheme;
    return InkWell(
      onTap: () => context.push(AppRoutes.bibleBook(book.$1)),
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 56),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg, vertical: AppSpacing.md),
          child: Row(
            children: [
              Expanded(
                child: Text(book.$1, style: text.bodyMedium?.copyWith(fontWeight: FontWeight.w600, fontSize: 16)),
              ),
              Text(
                '${book.$2} ${book.$2 == 1 ? 'chapter' : 'chapters'}',
                style: text.bodySmall?.copyWith(color: scheme.onSurfaceVariant),
              ),
              const SizedBox(width: AppSpacing.sm),
              Icon(LucideIcons.chevronRight, size: 18, color: scheme.onSurfaceVariant),
            ],
          ),
        ),
      ),
    );
  }
}
