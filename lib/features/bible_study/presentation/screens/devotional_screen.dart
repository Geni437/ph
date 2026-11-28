import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/routing/app_routes.dart';
import '../../../../core/theming/app_spacing.dart';
import '../../../../core/widgets/max_width_center.dart';
import '../../../../core/widgets/overline_text.dart';
import '../../../../core/widgets/premium_button.dart';
import '../../../../core/widgets/premium_scaffold.dart';
import '../widgets/lesson_step_header.dart';
import '../widgets/study_note_editor_sheet.dart';
import '../widgets/tts_control_bar.dart';
import 'lesson_step_args.dart';

/// Step 1 of a day's lesson: the devotional reading. Step 2
/// (Scripture) is a separate screen, per the 2026-08-17 design-token
/// handoff's two-step day flow — `lesson.body` is treated as the
/// devotional content, split into paragraphs.
class DevotionalScreen extends StatefulWidget {
  const DevotionalScreen({required this.args, super.key});

  final LessonStepArgs args;

  @override
  State<DevotionalScreen> createState() => _DevotionalScreenState();
}

class _DevotionalScreenState extends State<DevotionalScreen> {
  double _textScale = 1;

  void _toggleTextScale() {
    setState(() => _textScale = _textScale == 1 ? 1.15 : 1);
  }

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final TextTheme textTheme = Theme.of(context).textTheme;
    final List<String> paragraphs = widget.args.lesson.body
        .split(RegExp(r'\n\s*\n'))
        .map((p) => p.trim())
        .where((p) => p.isNotEmpty)
        .toList();

    return PremiumScaffold(
      title: 'Devotional',
      body: SafeArea(
        child: MaxWidthCenter(
          child: Column(
            children: [
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(AppSpacing.lg),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      LessonStepHeader(args: widget.args, step: 1),
                      const SizedBox(height: AppSpacing.lg),
                      Row(
                        children: [
                          const OverlineText('Devotional'),
                          const SizedBox(width: AppSpacing.sm),
                          Expanded(
                            child: Divider(color: scheme.outlineVariant),
                          ),
                          const SizedBox(width: AppSpacing.sm),
                          _TextScaleButton(onTap: _toggleTextScale),
                          const SizedBox(width: AppSpacing.sm),
                          _NoteButton(
                            onTap: () => StudyNoteEditorSheet.show(
                              context,
                              lessonId: widget.args.lesson.id,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: AppSpacing.lg),
                      for (final paragraph in paragraphs)
                        Padding(
                          padding: const EdgeInsets.only(
                            bottom: AppSpacing.md,
                          ),
                          child: Text(
                            paragraph,
                            style: textTheme.bodyLarge?.copyWith(
                              fontSize:
                                  (textTheme.bodyLarge?.fontSize ?? 16) *
                                  _textScale,
                              height: 1.6,
                            ),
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
                  AppSpacing.sm,
                ),
                child: TtsControlBar(segments: paragraphs),
              ),
              Padding(
                padding: const EdgeInsets.all(AppSpacing.lg),
                child: PremiumButton(
                  label: 'Continue',
                  onPressed: () => context.push(
                    AppRoutes.bibleStudyScripture(
                      widget.args.course.id,
                      widget.args.lesson.id,
                    ),
                    extra: widget.args,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _NoteButton extends StatelessWidget {
  const _NoteButton({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    return InkWell(
      onTap: onTap,
      customBorder: const CircleBorder(),
      child: Container(
        width: 28,
        height: 28,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          border: Border.all(color: scheme.outlineVariant),
        ),
        alignment: Alignment.center,
        child: Icon(Icons.edit_note, size: 18, color: scheme.onSurfaceVariant),
      ),
    );
  }
}

class _TextScaleButton extends StatelessWidget {
  const _TextScaleButton({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    return InkWell(
      onTap: onTap,
      customBorder: const CircleBorder(),
      child: Container(
        width: 28,
        height: 28,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          border: Border.all(color: scheme.outlineVariant),
        ),
        alignment: Alignment.center,
        child: Text(
          'Aa',
          style: Theme.of(context).textTheme.labelSmall?.copyWith(
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }
}
