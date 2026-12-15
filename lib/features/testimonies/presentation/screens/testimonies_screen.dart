import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../../core/error/failure.dart';
import '../../../../core/error/failure_message.dart';
import '../../../../core/routing/app_routes.dart';
import '../../../../core/theming/app_spacing.dart';
import '../../../../core/widgets/premium_scaffold.dart';
import '../../domain/entities/testimony.dart';
import '../providers/testimonies_providers.dart';
import '../widgets/testimony_card.dart';

/// Testimonies: what God has done in the church, newest first.
class TestimoniesScreen extends ConsumerWidget {
  const TestimoniesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AsyncValue<List<Testimony>> items = ref.watch(publishedTestimoniesProvider);
    return PremiumScaffold(
      title: 'Testimonies',
      body: RefreshIndicator(
        onRefresh: () => ref.refresh(publishedTestimoniesProvider.future),
        child: items.when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (e, _) => TestimoniesMessage(
            text: e is Failure ? failureMessage(e) : "Couldn't load testimonies.",
            action: 'Try again',
            onAction: () => ref.invalidate(publishedTestimoniesProvider),
          ),
          data: (list) => list.isEmpty
              ? const TestimoniesMessage(text: 'Testimonies from the church will appear here.')
              : ListView.separated(
                  physics: const AlwaysScrollableScrollPhysics(),
                  padding: const EdgeInsets.fromLTRB(AppSpacing.lg, AppSpacing.sm, AppSpacing.lg, AppSpacing.xxl),
                  itemCount: list.length,
                  separatorBuilder: (_, _) => const SizedBox(height: AppSpacing.lg),
                  itemBuilder: (_, i) => TestimonyCard(
                    testimony: list[i],
                    onTap: () => context.push(AppRoutes.testimonyDetail(list[i].id)),
                  ),
                ),
        ),
      ),
    );
  }
}

/// A calm centred message (empty, error, gone) with an optional next step.
class TestimoniesMessage extends StatelessWidget {
  const TestimoniesMessage({required this.text, this.action, this.onAction, super.key});

  final String text;
  final String? action;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xxxl, vertical: AppSpacing.giant),
      children: [
        Icon(LucideIcons.sparkles, size: 40, color: scheme.primary),
        const SizedBox(height: AppSpacing.md),
        Text(
          text,
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.bodyLarge?.copyWith(color: scheme.onSurfaceVariant),
        ),
        if (action != null) ...[
          const SizedBox(height: AppSpacing.lg),
          Center(child: TextButton(onPressed: onAction, child: Text(action!))),
        ],
      ],
    );
  }
}
