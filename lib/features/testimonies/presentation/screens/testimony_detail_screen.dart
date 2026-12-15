import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/error/failure.dart';
import '../../../../core/error/failure_message.dart';
import '../../../../core/error/result.dart';
import '../../../../core/routing/app_routes.dart';
import '../../../../core/theming/app_radii.dart';
import '../../../../core/theming/app_spacing.dart';
import '../../../../core/widgets/premium_scaffold.dart';
import '../../../../core/widgets/premium_toast.dart';
import '../../../live_church/presentation/providers/live_service_providers.dart';
import '../../data/repositories/testimonies_repository_impl.dart';
import '../../domain/entities/testimony.dart';
import '../providers/testimonies_providers.dart';
import '../widgets/reaction_bar.dart';
import '../widgets/testimony_card.dart';
import 'testimonies_screen.dart';

/// One testimony in full, with the heart / thumbs-up reactions at the
/// bottom. A reaction shows straight away and is undone if saving fails.
class TestimonyDetailScreen extends ConsumerStatefulWidget {
  const TestimonyDetailScreen({required this.testimonyId, super.key});

  final String testimonyId;

  @override
  ConsumerState<TestimonyDetailScreen> createState() => _TestimonyDetailScreenState();
}

class _TestimonyDetailScreenState extends ConsumerState<TestimonyDetailScreen> {
  Testimony? _local;
  bool _saving = false;

  Future<void> _react(Testimony current, ReactionKind tapped) async {
    final String? userId = ref.read(signedInUserIdProvider);
    if (userId == null) {
      unawaited(context.push(AppRoutes.login));
      return;
    }
    if (_saving) return;
    final ReactionKind? next = current.myReaction == tapped ? null : tapped;
    setState(() {
      _saving = true;
      _local = current.withReaction(next);
    });
    final Result<void> result = await ref.read(testimoniesRepositoryProvider).react(current.id, userId, next);
    if (!mounted) return;
    final Failure? failure = result.failureOrNull;
    setState(() {
      _saving = false;
      if (failure != null) _local = current;
    });
    if (failure != null) {
      showPremiumToast(context, failureMessage(failure));
      return;
    }
    ref.invalidate(publishedTestimoniesProvider);
  }

  @override
  Widget build(BuildContext context) {
    final AsyncValue<Testimony?> async = ref.watch(testimonyDetailProvider(widget.testimonyId));
    final Testimony? shown = _local ?? async.value;
    return PremiumScaffold(
      title: 'Testimony',
      body: Column(
        children: [
          Expanded(
            child: async.when(
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (e, _) => TestimoniesMessage(
                text: e is Failure ? failureMessage(e) : "Couldn't load this testimony.",
                action: 'Try again',
                onAction: () => ref.invalidate(testimonyDetailProvider(widget.testimonyId)),
              ),
              data: (_) => shown == null
                  ? const TestimoniesMessage(text: 'This testimony is no longer available.')
                  : _Body(testimony: shown),
            ),
          ),
          if (shown != null) _Bar(testimony: shown, onReact: (kind) => _react(shown, kind)),
        ],
      ),
    );
  }
}

class _Body extends StatelessWidget {
  const _Body({required this.testimony});

  final Testimony testimony;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final TextTheme text = Theme.of(context).textTheme;
    return ListView(
      padding: const EdgeInsets.fromLTRB(AppSpacing.lg, AppSpacing.sm, AppSpacing.lg, AppSpacing.xxl),
      children: [
        ClipRRect(
          borderRadius: AppRadii.cardRadius,
          child: AspectRatio(aspectRatio: 4 / 3, child: TestimonyPicture(testimony: testimony)),
        ),
        const SizedBox(height: AppSpacing.lg),
        Text(
          'Shared ${testimonyDate(testimony.createdAt)}',
          style: text.labelMedium?.copyWith(color: scheme.onSurfaceVariant),
        ),
        const SizedBox(height: AppSpacing.xs),
        Text(testimony.title, style: text.headlineSmall),
        const SizedBox(height: AppSpacing.md),
        SelectableText(testimony.story, style: text.bodyLarge?.copyWith(height: 1.6)),
      ],
    );
  }
}

class _Bar extends StatelessWidget {
  const _Bar({required this.testimony, required this.onReact});

  final Testimony testimony;
  final ValueChanged<ReactionKind> onReact;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: scheme.surface,
        border: Border(top: BorderSide(color: scheme.outlineVariant)),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(AppSpacing.lg, AppSpacing.md, AppSpacing.lg, AppSpacing.md),
          child: Row(
            children: [
              Expanded(
                child: Text('Did this bless you?', style: Theme.of(context).textTheme.titleSmall),
              ),
              ReactionBar(testimony: testimony, onReact: onReact),
            ],
          ),
        ),
      ),
    );
  }
}
