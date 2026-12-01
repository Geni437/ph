import 'dart:async';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../../core/routing/app_routes.dart';
import '../../../../core/theming/app_colors.dart';
import '../../../../core/theming/app_radii.dart';
import '../../../../core/theming/app_spacing.dart';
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
                Semantics(
                  header: true,
                  child: Text('Messages', style: Theme.of(context).textTheme.headlineLarge),
                ),
                const SizedBox(height: AppSpacing.xl),
                _SearchField(
                  onChanged: (value) => ref.read(sermonsFilterProvider.notifier).setSearchQuery(value),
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

/// The featured (or newest) message as a 16:9 media card: its thumbnail, or
/// the brand gradient when it has none, with the title over a dark fade.
class _FeaturedCard extends ConsumerWidget {
  const _FeaturedCard();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final TextTheme text = Theme.of(context).textTheme;
    final bool dark = Theme.of(context).brightness == Brightness.dark;
    final List<Sermon> sermons = ref.watch(sermonsProvider).value ?? const [];
    final Sermon? featured = sermons.cast<Sermon?>().firstWhere(
      (s) => s!.isFeatured,
      orElse: () => sermons.firstOrNull,
    );
    if (featured == null) return const SizedBox.shrink();
    final String? thumb = featured.thumbnailUrl;
    final String meta = '${featured.series ?? 'Sunday Service'} · ${formatSermonDate(featured.publishedAt)}';
    final Widget fallback = DecoratedBox(
      decoration: BoxDecoration(gradient: dark ? AppColors.sanctuaryGradientDark : AppColors.sanctuaryGradient),
      child: Align(
        alignment: const Alignment(0.9, -0.6),
        child: Opacity(
          opacity: 0.22,
          child: Image.asset('assets/branding/awaken_logo_foreground.png', width: 140, height: 140),
        ),
      ),
    );

    return Semantics(
      button: true,
      label: 'Featured: ${featured.title}. $meta. Watch now',
      excludeSemantics: true,
      child: Material(
        borderRadius: AppRadii.cardRadius,
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: () => context.push(AppRoutes.sermonDetail(featured.id)),
          child: AspectRatio(
            aspectRatio: 16 / 9,
            child: Stack(
              fit: StackFit.expand,
              children: [
                if (thumb != null && thumb.isNotEmpty)
                  CachedNetworkImage(
                    imageUrl: thumb,
                    fit: BoxFit.cover,
                    errorWidget: (context, url, error) => fallback,
                  )
                else
                  fallback,
                const DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      stops: [0.35, 1],
                      colors: [Color(0x00000000), Color(0xCC000000)],
                    ),
                  ),
                ),
                Positioned(
                  left: AppSpacing.lg,
                  right: AppSpacing.lg,
                  bottom: AppSpacing.lg,
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              featured.title,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: text.titleLarge?.copyWith(color: AppColors.darkText, fontSize: 22, height: 1.2),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              meta,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: text.bodySmall?.copyWith(color: AppColors.darkText.withValues(alpha: 0.85)),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: AppSpacing.md),
                      Container(
                        width: 48,
                        height: 48,
                        decoration: const BoxDecoration(color: AppColors.darkText, shape: BoxShape.circle),
                        child: const Icon(LucideIcons.play, size: 20, color: AppColors.lightText),
                      ),
                    ],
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
          for (final sermon in sermons) SermonVideoRow(sermon: sermon, onTap: () => onTap(sermon)),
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
