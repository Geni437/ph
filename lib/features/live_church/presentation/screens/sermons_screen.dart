import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../../core/routing/app_routes.dart';
import '../../../../core/theming/app_radii.dart';
import '../../../../core/theming/app_spacing.dart';
import '../../../../core/widgets/overline_text.dart';
import '../../domain/entities/sermon.dart';
import '../providers/categories_provider.dart';
import '../providers/sermons_filter_provider.dart';
import '../providers/sermons_provider.dart';
import '../utils/sermon_formatting.dart';
import '../widgets/category_chips.dart';
import '../widgets/sermon_video_row.dart';

/// Messages — per design-handoff/DESIGN_SPEC.md §5.2, matching
/// reference/screens/Sermons.html: title + logo header, search, filter
/// chips, a featured card, the "Latest" list, and a YouTube-channel link.
class SermonsScreen extends ConsumerWidget {
  const SermonsScreen({super.key});

  Future<void> _refresh(WidgetRef ref) async {
    ref
      ..invalidate(sermonsProvider)
      ..invalidate(categoriesProvider);
    await Future.wait<void>([
      ref.read(sermonsProvider.future),
      ref.read(categoriesProvider.future),
    ]).catchError((_) => const <void>[]);
  }

  void _openSermon(BuildContext context, WidgetRef ref, Sermon sermon) {
    unawaited(context.push(AppRoutes.sermonDetail(sermon.id)));
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final asyncSermons = ref.watch(sermonsProvider);
    final List<Sermon> filteredSermons = ref.watch(filteredSermonsProvider);

    return Scaffold(
      backgroundColor: scheme.surface,
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: () => _refresh(ref),
          child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.lg,
              AppSpacing.lg,
              AppSpacing.lg,
              AppSpacing.massive,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text('Messages', style: Theme.of(context).textTheme.headlineLarge),
                    Image.asset(
                      'assets/branding/awaken_logo_icon.png',
                      width: 44,
                      height: 44,
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.xl),
                _SearchField(
                  onChanged: (value) => ref
                      .read(sermonsFilterProvider.notifier)
                      .setSearchQuery(value),
                ),
                const SizedBox(height: AppSpacing.xl),
                const CategoryChips(),
                const SizedBox(height: AppSpacing.xl),
                const _FeaturedCard(),
                const SizedBox(height: AppSpacing.xl),
                asyncSermons.when(
                  data: (_) => _LatestList(
                    sermons: filteredSermons,
                    onTap: (sermon) => _openSermon(context, ref, sermon),
                  ),
                  loading: () => const Padding(
                    padding: EdgeInsets.symmetric(vertical: AppSpacing.xxl),
                    child: Center(child: CircularProgressIndicator()),
                  ),
                  error: (error, stackTrace) => _SermonsErrorState(
                    onRetry: () => ref.invalidate(sermonsProvider),
                  ),
                ),
                const SizedBox(height: AppSpacing.xl),
                _ChannelButton(
                  onTap: () => launchUrl(
                    Uri.parse(
                      'https://www.youtube.com/@OfficialProphetlincolnchannel/videos',
                    ),
                    mode: LaunchMode.externalApplication,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _FeaturedCard extends ConsumerWidget {
  const _FeaturedCard();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final List<Sermon> sermons = ref.watch(sermonsProvider).value ?? const [];
    final Sermon? featured = sermons.cast<Sermon?>().firstWhere(
          (s) => s!.isFeatured,
          orElse: () => sermons.firstOrNull,
        );
    if (featured == null) return const SizedBox.shrink();

    return InkWell(
      onTap: () => context.push(AppRoutes.sermonDetail(featured.id)),
      borderRadius: AppRadii.heroRadius,
      child: Container(
        height: 200,
        padding: const EdgeInsets.all(AppSpacing.heroPadding),
        clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(
          color: scheme.surfaceContainerHigh,
          borderRadius: AppRadii.heroRadius,
          border: Border.all(color: scheme.outline),
        ),
        child: Stack(
          children: [
            // DESIGN_SPEC.md §1: logo at 100-130px on hero/live cards — the
            // previous 190px pushed well past spec and forced excessive
            // right padding on the title just to clear it.
            Positioned(
              right: -20,
              top: -14,
              child: Opacity(
                opacity: 0.9,
                child: Image.asset(
                  'assets/branding/awaken_logo_icon.png',
                  width: 130,
                  height: 130,
                ),
              ),
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const OverlineText('Featured service'),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // Right padding keeps the title clear of the watermark
                    // logo in the top-right corner. Must clear the image's
                    // full bounding box (130 wide, offset right:-20, so its
                    // left edge sits at CardWidth-110) — with no padding at
                    // all the title ran straight under the logo.
                    Padding(
                      padding: const EdgeInsets.only(right: 122),
                      child: Text(
                        featured.title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: GoogleFonts.fraunces(
                          fontSize: 38,
                          fontWeight: FontWeight.w600,
                          height: 1,
                          color: scheme.tertiary,
                        ),
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      '${featured.series ?? 'Sunday Service'} · '
                      '${formatSermonDate(featured.publishedAt)}',
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(LucideIcons.play, size: 16, color: scheme.onSurface),
                        const SizedBox(width: 6),
                        Text(
                          'Watch now',
                          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            fontWeight: FontWeight.w800,
                            fontSize: 13,
                            color: scheme.onSurface,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _LatestList extends StatelessWidget {
  const _LatestList({required this.sermons, required this.onTap});

  final List<Sermon> sermons;
  final ValueChanged<Sermon> onTap;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text('Latest', style: Theme.of(context).textTheme.titleLarge),
            Text(
              '${sermons.length} ${sermons.length == 1 ? 'video' : 'videos'}',
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: scheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
        if (sermons.isEmpty)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: AppSpacing.xxl),
            child: Center(
              child: Text(
                'No videos match your search.',
                style: Theme.of(context).textTheme.bodyMedium,
              ),
            ),
          )
        else
          for (final sermon in sermons)
            SermonVideoRow(sermon: sermon, onTap: () => onTap(sermon)),
      ],
    );
  }
}

class _ChannelButton extends StatelessWidget {
  const _ChannelButton({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    return InkWell(
      onTap: onTap,
      borderRadius: AppRadii.cardSmRadius,
      child: Container(
        height: 52,
        decoration: BoxDecoration(
          color: scheme.surfaceContainer,
          borderRadius: AppRadii.cardSmRadius,
          border: Border.all(color: scheme.outlineVariant),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              'More on the YouTube channel',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                fontWeight: FontWeight.w700,
                fontSize: 15,
              ),
            ),
            const SizedBox(width: AppSpacing.sm),
            const Icon(LucideIcons.arrowUpRight, size: 18),
          ],
        ),
      ),
    );
  }
}

class _SermonsErrorState extends StatelessWidget {
  const _SermonsErrorState({required this.onRetry});

  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.xxl),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(LucideIcons.circleAlert, size: 40, color: scheme.error),
            const SizedBox(height: AppSpacing.md),
            Text(
              "Couldn't load sermons.",
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: scheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: AppSpacing.sm),
            TextButton(onPressed: onRetry, child: const Text('Retry')),
          ],
        ),
      ),
    );
  }
}

class _SearchField extends StatelessWidget {
  const _SearchField({required this.onChanged});

  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    return Container(
      height: 50,
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
      decoration: BoxDecoration(
        color: scheme.surfaceContainer,
        borderRadius: AppRadii.inputRadius,
        border: Border.all(color: scheme.outlineVariant),
      ),
      child: Row(
        children: [
          Icon(LucideIcons.search, size: 20, color: scheme.onSurfaceVariant),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: TextField(
              onChanged: onChanged,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(fontSize: 15),
              decoration: InputDecoration(
                border: InputBorder.none,
                isCollapsed: true,
                hintText: 'Search services and moments',
                hintStyle: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: scheme.onSurfaceVariant,
                  fontSize: 15,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
