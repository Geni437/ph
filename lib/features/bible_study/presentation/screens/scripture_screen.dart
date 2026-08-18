import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/theming/app_radii.dart';
import '../../../../core/theming/app_spacing.dart';
import '../../../../core/widgets/max_width_center.dart';
import '../../../../core/widgets/premium_button.dart';
import '../../../../core/widgets/premium_scaffold.dart';
import '../../domain/entities/scripture_passage.dart';
import '../providers/lesson_completion_view_model.dart';
import '../providers/scripture_provider.dart';
import '../widgets/lesson_step_header.dart';
import 'lesson_step_args.dart';

/// Step 2 of a day's lesson: the real scripture passage the reference
/// points to, fetched verse-by-verse rather than just showing the
/// reference string. "Continue" marks the day complete and returns
/// to the plan.
class ScriptureScreen extends ConsumerWidget {
  const ScriptureScreen({required this.args, super.key});

  final LessonStepArgs args;

  Future<void> _finish(BuildContext context, WidgetRef ref) async {
    await ref
        .read(lessonCompletionViewModelProvider(args.lesson.id).notifier)
        .setCompleted(completed: true);
    if (!context.mounted) return;
    // Back through Scripture -> Devotional -> land on the plan detail
    // screen, matching the prototype's "Continue" returning straight
    // to the course, not stepping back one screen at a time.
    var popped = 0;
    while (popped < 2 && context.canPop()) {
      context.pop();
      popped++;
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final String? reference = args.lesson.scriptureReference;
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final TextTheme textTheme = Theme.of(context).textTheme;

    return PremiumScaffold(
      title: 'Scripture',
      body: SafeArea(
        child: MaxWidthCenter(
          child: Column(
            children: [
              Expanded(
                child: reference == null || reference.isEmpty
                    ? Center(
                        child: Padding(
                          padding: const EdgeInsets.all(AppSpacing.xxl),
                          child: Text(
                            'No scripture reference was set for this day.',
                            textAlign: TextAlign.center,
                            style: textTheme.bodyMedium?.copyWith(
                              color: scheme.onSurfaceVariant,
                            ),
                          ),
                        ),
                      )
                    : Consumer(
                        builder: (context, ref, _) {
                          final asyncPassage = ref.watch(
                            scripturePassageProvider(reference),
                          );
                          return asyncPassage.when(
                            data: (passage) => _ScriptureBody(
                              args: args,
                              reference: reference,
                              passage: passage,
                            ),
                            loading: () => const Center(
                              child: CircularProgressIndicator(),
                            ),
                            error: (error, stackTrace) => Center(
                              child: Padding(
                                padding: const EdgeInsets.all(
                                  AppSpacing.xxl,
                                ),
                                child: Column(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Text(
                                      "Couldn't load $reference.",
                                      textAlign: TextAlign.center,
                                      style: textTheme.bodyMedium?.copyWith(
                                        color: scheme.onSurfaceVariant,
                                      ),
                                    ),
                                    const SizedBox(height: AppSpacing.sm),
                                    TextButton(
                                      onPressed: () => ref.invalidate(
                                        scripturePassageProvider(reference),
                                      ),
                                      child: const Text('Retry'),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          );
                        },
                      ),
              ),
              Padding(
                padding: const EdgeInsets.all(AppSpacing.lg),
                child: Row(
                  children: [
                    Expanded(
                      child: PremiumButton(
                        label: 'Back',
                        variant: PremiumButtonVariant.secondary,
                        onPressed: () => context.pop(),
                      ),
                    ),
                    const SizedBox(width: AppSpacing.sm),
                    Expanded(
                      child: PremiumButton(
                        label: 'Continue',
                        onPressed: () => _finish(context, ref),
                      ),
                    ),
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

class _ScriptureBody extends StatelessWidget {
  const _ScriptureBody({
    required this.args,
    required this.reference,
    required this.passage,
  });

  final LessonStepArgs args;
  final String reference;
  final ScripturePassage passage;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final TextTheme textTheme = Theme.of(context).textTheme;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(AppSpacing.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          LessonStepHeader(args: args, step: 2),
          const SizedBox(height: AppSpacing.lg),
          Row(
            children: [
              Text(
                passage.reference.isEmpty
                    ? reference.toUpperCase()
                    : passage.reference.toUpperCase(),
                style: textTheme.titleSmall,
              ),
              const SizedBox(width: AppSpacing.sm),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.sm,
                  vertical: 2,
                ),
                decoration: BoxDecoration(
                  border: Border.all(color: scheme.outline),
                  borderRadius: AppRadii.pillRadius,
                ),
                child: Text(
                  passage.translationName.isEmpty
                      ? 'Bible'
                      : passage.translationName,
                  style: textTheme.labelSmall,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.lg),
          for (final verse in passage.verses)
            Padding(
              padding: const EdgeInsets.only(bottom: AppSpacing.sm),
              child: RichText(
                text: TextSpan(
                  style: textTheme.bodyLarge?.copyWith(
                    color: scheme.primary,
                    height: 1.7,
                  ),
                  children: [
                    TextSpan(
                      text: '${verse.number} ',
                      style: textTheme.labelSmall?.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                    TextSpan(text: verse.text),
                  ],
                ),
              ),
            ),
          const SizedBox(height: AppSpacing.lg),
          Text(
            'Text from bible-api.com${passage.translationName.isEmpty ? '' : ' (${passage.translationName})'}.',
            style: textTheme.labelSmall?.copyWith(
              color: scheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}
