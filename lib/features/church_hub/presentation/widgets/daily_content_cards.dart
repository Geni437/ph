import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theming/app_spacing.dart';
import '../../../../core/widgets/premium_card.dart';
import '../../domain/entities/daily_content.dart';
import '../providers/daily_declaration_provider.dart';
import '../providers/daily_verse_provider.dart';
import 'dashboard_async_section.dart';

/// Both daily-content cards share the same shape (title + body + optional
/// reference) — one private base widget avoids duplicating that layout.
class DailyVerseCard extends ConsumerWidget {
  const DailyVerseCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final asyncValue = ref.watch(dailyVerseProvider);
    return DashboardAsyncSection<DailyContent?>(
      value: asyncValue,
      onRetry: () => ref.invalidate(dailyVerseProvider),
      builder: (context, content) => content == null
          ? const SizedBox.shrink()
          : _DailyContentCard(title: 'Verse of the Day', content: content),
    );
  }
}

class DailyDeclarationCard extends ConsumerWidget {
  const DailyDeclarationCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final asyncValue = ref.watch(dailyDeclarationProvider);
    return DashboardAsyncSection<DailyContent?>(
      value: asyncValue,
      onRetry: () => ref.invalidate(dailyDeclarationProvider),
      builder: (context, content) => content == null
          ? const SizedBox.shrink()
          : _DailyContentCard(
              title: "Today's Declaration",
              content: content,
            ),
    );
  }
}

class _DailyContentCard extends StatelessWidget {
  const _DailyContentCard({required this.title, required this.content});

  final String title;
  final DailyContent content;

  @override
  Widget build(BuildContext context) {
    final TextTheme textTheme = Theme.of(context).textTheme;
    final ColorScheme scheme = Theme.of(context).colorScheme;

    return PremiumCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            title,
            style: textTheme.labelMedium?.copyWith(color: scheme.primary),
          ),
          const SizedBox(height: AppSpacing.sm),
          Text(content.body, style: textTheme.titleMedium),
          if (content.reference != null) ...[
            const SizedBox(height: AppSpacing.xs),
            Text(
              content.reference!,
              style: textTheme.bodySmall?.copyWith(
                color: scheme.onSurfaceVariant,
              ),
            ),
          ],
        ],
      ),
    );
  }
}
