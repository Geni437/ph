import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/routing/app_routes.dart';
import '../../../../core/theming/app_radii.dart';
import '../../../../core/theming/app_spacing.dart';
import '../../../../core/widgets/max_width_center.dart';
import '../../../../core/widgets/premium_button.dart';
import '../../../../core/widgets/premium_scaffold.dart';
import '../../../auth/domain/entities/auth_status.dart';
import '../../../auth/presentation/providers/auth_state_provider.dart';
import '../../domain/entities/scripture_passage.dart';
import '../../domain/utils/scripture_reference.dart';
import '../providers/lesson_completion_view_model.dart';
import '../providers/scripture_provider.dart';
import '../widgets/highlightable_verse_text.dart';
import '../widgets/lesson_step_header.dart';
import '../widgets/tts_control_bar.dart';
import 'lesson_step_args.dart';

/// Step 2 of a day's lesson: the real scripture passage(s) the
/// reference points to, fetched verse-by-verse rather than just
/// showing the reference string. An admin can enter more than one
/// citation separated by `;` (e.g. "Hebrews 11:1; James 2:17") — each
/// one gets its own page here, Continue advancing through them one at
/// a time. Only Continue on the *last* citation marks the day complete
/// and returns to the plan.
class ScriptureScreen extends ConsumerStatefulWidget {
  const ScriptureScreen({required this.args, super.key});

  final LessonStepArgs args;

  @override
  ConsumerState<ScriptureScreen> createState() => _ScriptureScreenState();
}

class _ScriptureScreenState extends ConsumerState<ScriptureScreen> {
  int _citationIndex = 0;

  List<String> get _citations => (widget.args.lesson.scriptureReference ?? '')
      .split(';')
      .map((s) => s.trim())
      .where((s) => s.isNotEmpty)
      .toList();

  void _back() {
    if (_citationIndex > 0) {
      setState(() => _citationIndex--);
    } else {
      context.pop();
    }
  }

  Future<void> _continue(List<String> citations) async {
    if (_citationIndex < citations.length - 1) {
      setState(() => _citationIndex++);
      return;
    }
    await _finish();
  }

  Future<void> _finish() async {
    await ref
        .read(lessonCompletionViewModelProvider(widget.args.lesson.id).notifier)
        .setCompleted(completed: true);
    if (!mounted) return;

    // The day is finished either way: the member always leaves the reading.
    // If their progress couldn't be saved, they're told, not held here.
    final state = ref.read(
      lessonCompletionViewModelProvider(widget.args.lesson.id),
    );
    if (state.hasError) {
      final bool signedOut =
          ref.read(authStateChangesProvider).value
              is! AuthStatusAuthenticated;
      final String message = signedOut
          ? 'Sign in to keep track of the days you have finished.'
          : 'Your progress for this day could not be saved. '
                'Mark it as done from the plan when you are back online.';
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(message)));
    }

    // Go straight to the plan detail screen rather than popping N times —
    // this screen is reachable either via Devotional (two pushes deep) or
    // directly from the plan's own "Scripture" row (one push deep), so a
    // fixed pop count is wrong for one of those paths every time. `go`
    // replaces the stack outright, so it lands correctly regardless of
    // which way the member arrived here — including a course with only
    // one lesson/scripture, where there's nothing else to pop through.
    context.go(
      AppRoutes.bibleStudyCourse(widget.args.course.id),
      extra: widget.args.course,
    );
  }

  @override
  Widget build(BuildContext context) {
    final List<String> citations = _citations;
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final TextTheme textTheme = Theme.of(context).textTheme;
    final bool isFinishing = ref.watch(
      lessonCompletionViewModelProvider(
        widget.args.lesson.id,
      ).select((state) => state.isLoading),
    );
    final bool isLastCitation = _citationIndex >= citations.length - 1;

    return PremiumScaffold(
      title: 'Scripture',
      body: SafeArea(
        child: MaxWidthCenter(
          child: Column(
            children: [
              Expanded(
                child: citations.isEmpty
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
                    : _CitationBody(
                        key: ValueKey(_citationIndex),
                        args: widget.args,
                        reference: citations[_citationIndex],
                        citationIndex: _citationIndex,
                        citationCount: citations.length,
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
                        onPressed: _back,
                      ),
                    ),
                    const SizedBox(width: AppSpacing.sm),
                    Expanded(
                      child: PremiumButton(
                        label: isLastCitation ? 'Continue' : 'Next',
                        isLoading: isFinishing,
                        onPressed: isFinishing
                            ? null
                            : () => _continue(citations),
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

/// One citation's fetch-and-display — keyed by [citationIndex] from the
/// parent so switching citations starts a fresh loading state instead
/// of showing the previous citation's passage while the next loads.
class _CitationBody extends ConsumerWidget {
  const _CitationBody({
    required this.args,
    required this.reference,
    required this.citationIndex,
    required this.citationCount,
    super.key,
  });

  final LessonStepArgs args;
  final String reference;
  final int citationIndex;
  final int citationCount;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final TextTheme textTheme = Theme.of(context).textTheme;
    final asyncPassage = ref.watch(scripturePassageProvider(reference));

    return asyncPassage.when(
      data: (passage) => _ScriptureBody(
        args: args,
        reference: reference,
        passage: passage,
        citationIndex: citationIndex,
        citationCount: citationCount,
      ),
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (error, stackTrace) => Center(
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.xxl),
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
                onPressed: () =>
                    ref.invalidate(scripturePassageProvider(reference)),
                child: const Text('Retry'),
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
    required this.citationIndex,
    required this.citationCount,
  });

  final LessonStepArgs args;
  final String reference;
  final ScripturePassage passage;
  final int citationIndex;
  final int citationCount;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final TextTheme textTheme = Theme.of(context).textTheme;
    final BookChapter? bookChapter =
        parseBookAndChapter(passage.reference) ??
        parseBookAndChapter(reference);

    return Column(
      children: [
        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(AppSpacing.lg),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                LessonStepHeader(args: args, step: 2),
                if (citationCount > 1) ...[
                  const SizedBox(height: AppSpacing.sm),
                  Text(
                    'Scripture ${citationIndex + 1} of $citationCount',
                    style: textTheme.labelSmall?.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                ],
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
                    child: bookChapter == null
                        ? RichText(
                            text: TextSpan(
                              // Gold is reserved for the superscript verse
                              // number, per DESIGN_SPEC.md §4 "Verse".
                              style: textTheme.bodyLarge?.copyWith(height: 1.65),
                              children: [
                                TextSpan(
                                  text: '${verse.number} ',
                                  style: textTheme.labelSmall?.copyWith(
                                    color: scheme.primary,
                                    fontWeight: FontWeight.w800,
                                    fontFeatures: const [
                                      FontFeature.superscripts(),
                                    ],
                                  ),
                                ),
                                TextSpan(text: verse.text),
                              ],
                            ),
                          )
                        : HighlightableVerseText(
                            book: bookChapter.book,
                            chapter: bookChapter.chapter,
                            verse: verse,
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
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.lg,
            0,
            AppSpacing.lg,
            AppSpacing.lg,
          ),
          child: TtsControlBar(
            segments: passage.verses.map((v) => v.text).toList(),
          ),
        ),
      ],
    );
  }
}
