import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/error/failure.dart';
import '../../../core/error/failure_message.dart';
import '../../../core/theming/app_colors.dart';
import '../../../core/theming/app_spacing.dart';
import '../../../features/admin_console/presentation/providers/admin_prophetic_seed_provider.dart';
import '../../../features/admin_console/presentation/providers/prophetic_seed_campaign_form_view_model.dart';
import '../../../features/prophetic_seed/domain/entities/prophetic_seed_campaign.dart';
import '../../../features/prophetic_seed/domain/entities/prophetic_seed_prayer.dart';
import '../../../features/prophetic_seed/presentation/providers/prophetic_seed_prayer_controller.dart';
import '../../widgets/admin_desktop_toast.dart';
import '../../widgets/admin_field.dart';
import '../../widgets/admin_status_chip.dart';
import '../dashboard/dashboard_desktop_screen.dart' show hhmm, shortDate;
import '../dashboard/dashboard_widgets.dart';

/// The campaign page members see (edited on the left, previewed live as you
/// type) beside the prayer requests members have sent in.
class PropheticSeedDesktopScreen extends ConsumerWidget {
  const PropheticSeedDesktopScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final asyncCampaign = ref.watch(adminPropheticSeedCampaignProvider);

    return LayoutBuilder(
      builder: (context, c) {
        final Widget editor = asyncCampaign.when(
          data: (campaign) => _CampaignEditor(campaign: campaign),
          loading: () => const BoardCard(title: 'Campaign page', child: LoadingRows()),
          error: (error, stackTrace) => BoardCard(
            title: 'Campaign page',
            trailing: TextButton(
              onPressed: () => ref.invalidate(adminPropheticSeedCampaignProvider),
              child: const Text('Try again'),
            ),
            child: const EmptyNote("Couldn't load the campaign."),
          ),
        );
        if (c.maxWidth < 1000) {
          return ListView(
            padding: const EdgeInsets.all(AppSpacing.xl),
            children: [
              editor,
              const SizedBox(height: AppSpacing.lg),
              const SizedBox(height: 600, child: _PrayerRequests()),
            ],
          );
        }
        return Padding(
          padding: const EdgeInsets.all(AppSpacing.xl),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              SizedBox(width: 560, child: SingleChildScrollView(child: editor)),
              const SizedBox(width: AppSpacing.lg),
              const Expanded(child: _PrayerRequests()),
            ],
          ),
        );
      },
    );
  }
}

class _CampaignEditor extends ConsumerStatefulWidget {
  const _CampaignEditor({required this.campaign});

  final PropheticSeedCampaign campaign;

  @override
  ConsumerState<_CampaignEditor> createState() => _CampaignEditorState();
}

class _CampaignEditorState extends ConsumerState<_CampaignEditor> {
  late final TextEditingController _title = TextEditingController(text: widget.campaign.heroTitle);
  late final TextEditingController _subtitle = TextEditingController(text: widget.campaign.heroSubtitle);
  late final TextEditingController _reference = TextEditingController(text: widget.campaign.themeScriptureReference);
  late final TextEditingController _scripture = TextEditingController(text: widget.campaign.themeScriptureText);
  late final TextEditingController _date = TextEditingController(text: widget.campaign.serviceDate ?? '');
  late final TextEditingController _time = TextEditingController(text: widget.campaign.serviceTime ?? '');
  late PropheticSeedCampaign _saved = widget.campaign;
  bool _tried = false;

  List<TextEditingController> get _all => [_title, _subtitle, _reference, _scripture, _date, _time];

  @override
  void dispose() {
    for (final c in _all) {
      c.dispose();
    }
    super.dispose();
  }

  String? _orNull(TextEditingController c) => c.text.trim().isEmpty ? null : c.text.trim();

  bool get _dirty =>
      _title.text.trim() != _saved.heroTitle ||
      _subtitle.text.trim() != _saved.heroSubtitle ||
      _reference.text.trim() != _saved.themeScriptureReference ||
      _scripture.text.trim() != _saved.themeScriptureText ||
      _orNull(_date) != _saved.serviceDate ||
      _orNull(_time) != _saved.serviceTime;

  String? _required(TextEditingController c) => _tried && c.text.trim().isEmpty ? 'Required' : null;

  void _discard() => setState(() {
    _title.text = _saved.heroTitle;
    _subtitle.text = _saved.heroSubtitle;
    _reference.text = _saved.themeScriptureReference;
    _scripture.text = _saved.themeScriptureText;
    _date.text = _saved.serviceDate ?? '';
    _time.text = _saved.serviceTime ?? '';
    _tried = false;
  });

  Future<void> _save() async {
    setState(() => _tried = true);
    if ([_title, _subtitle, _reference, _scripture].any((c) => c.text.trim().isEmpty)) return;
    final PropheticSeedCampaign next = PropheticSeedCampaign(
      heroTitle: _title.text.trim(),
      heroSubtitle: _subtitle.text.trim(),
      themeScriptureReference: _reference.text.trim(),
      themeScriptureText: _scripture.text.trim(),
      serviceDate: _orNull(_date),
      serviceTime: _orNull(_time),
    );
    await ref.read(propheticSeedCampaignFormViewModelProvider.notifier).save({
      'hero_title': next.heroTitle,
      'hero_subtitle': next.heroSubtitle,
      'theme_scripture_reference': next.themeScriptureReference,
      'theme_scripture_text': next.themeScriptureText,
      'service_date': next.serviceDate,
      'service_time': next.serviceTime,
    });
    if (!mounted) return;
    final state = ref.read(propheticSeedCampaignFormViewModelProvider);
    if (state.hasError) {
      final Object error = state.error!;
      showAdminDesktopToast(
        context,
        error is Failure ? failureMessage(error) : 'Something went wrong. Please try again.',
        isError: true,
      );
      return;
    }
    setState(() {
      _saved = next;
      _tried = false;
    });
    showAdminDesktopToast(context, 'Campaign page saved. Members see it now.');
  }

  @override
  Widget build(BuildContext context) {
    final bool saving = ref.watch(propheticSeedCampaignFormViewModelProvider.select((s) => s.isLoading));
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final bool dirty = _dirty;
    void changed(String _) => setState(() {});

    return BoardCard(
      title: 'Campaign page',
      trailing: dirty
          ? const StatusChip('Unsaved changes', tone: ChipTone.warn)
          : const StatusChip('Published', tone: ChipTone.good, icon: Icons.check),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            'What members see on the My Prophetic Seed screen. The preview updates as you type.',
            style: Theme.of(context).textTheme.bodySmall?.copyWith(color: scheme.onSurfaceVariant),
          ),
          const SizedBox(height: AppSpacing.lg),
          _Preview(
            title: _title.text.trim(),
            subtitle: _subtitle.text.trim(),
            reference: _reference.text.trim(),
            scripture: _scripture.text.trim(),
            when: [_date.text.trim(), _time.text.trim()].where((s) => s.isNotEmpty).join(' · '),
          ),
          const SizedBox(height: AppSpacing.lg),
          AdminField(label: 'Headline', controller: _title, errorText: _required(_title), onChanged: changed),
          const SizedBox(height: AppSpacing.md),
          AdminField(
            label: 'Subheading',
            controller: _subtitle,
            maxLines: 2,
            errorText: _required(_subtitle),
            onChanged: changed,
          ),
          const SizedBox(height: AppSpacing.md),
          AdminField(
            label: 'Theme scripture reference',
            hint: 'e.g. Genesis 8:22 · KJV',
            controller: _reference,
            errorText: _required(_reference),
            onChanged: changed,
          ),
          const SizedBox(height: AppSpacing.md),
          AdminField(
            label: 'Theme scripture',
            controller: _scripture,
            maxLines: 4,
            errorText: _required(_scripture),
            onChanged: changed,
          ),
          const SizedBox(height: AppSpacing.md),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: AdminField(
                  label: 'Service date',
                  hint: 'e.g. 1 January 2027',
                  helper: 'Optional',
                  controller: _date,
                  onChanged: changed,
                ),
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: AdminField(
                  label: 'Service time',
                  hint: 'e.g. 09:00 to 12:00',
                  helper: 'Optional',
                  controller: _time,
                  onChanged: changed,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.lg),
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              TextButton(onPressed: dirty && !saving ? _discard : null, child: const Text('Discard')),
              const SizedBox(width: AppSpacing.sm),
              FilledButton(
                style: FilledButton.styleFrom(minimumSize: const Size(0, 44)),
                onPressed: dirty && !saving ? _save : null,
                child: saving
                    ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2))
                    : const Text('Save changes'),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// A small rendering of the campaign hero, in the app's olive.
class _Preview extends StatelessWidget {
  const _Preview({
    required this.title,
    required this.subtitle,
    required this.reference,
    required this.scripture,
    required this.when,
  });

  final String title;
  final String subtitle;
  final String reference;
  final String scripture;
  final String when;

  @override
  Widget build(BuildContext context) {
    final TextTheme text = Theme.of(context).textTheme;
    final bool dark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        color: dark ? AppColors.railOliveDark : AppColors.railOlive,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'PREVIEW',
            style: text.labelSmall?.copyWith(
              color: AppColors.railAccent,
              fontWeight: FontWeight.w800,
              letterSpacing: 1.2,
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          Text(
            title.isEmpty ? 'Headline' : title,
            style: text.headlineSmall?.copyWith(color: AppColors.railInk, fontWeight: FontWeight.w800),
          ),
          if (subtitle.isNotEmpty) ...[
            const SizedBox(height: 4),
            Text(subtitle, style: text.bodyMedium?.copyWith(color: AppColors.railInkMuted)),
          ],
          if (scripture.isNotEmpty || reference.isNotEmpty) ...[
            const SizedBox(height: AppSpacing.md),
            Container(
              padding: const EdgeInsets.only(left: AppSpacing.md),
              decoration: const BoxDecoration(
                border: Border(left: BorderSide(color: AppColors.railAccent, width: 3)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (scripture.isNotEmpty)
                    Text(
                      '“$scripture”',
                      maxLines: 4,
                      overflow: TextOverflow.ellipsis,
                      style: text.bodyMedium?.copyWith(color: AppColors.railInk, fontStyle: FontStyle.italic),
                    ),
                  if (reference.isNotEmpty)
                    Text(
                      reference,
                      style: text.labelMedium?.copyWith(color: AppColors.railInkMuted, fontWeight: FontWeight.w700),
                    ),
                ],
              ),
            ),
          ],
          if (when.isNotEmpty) ...[
            const SizedBox(height: AppSpacing.md),
            Row(
              children: [
                const Icon(Icons.event_outlined, size: 16, color: AppColors.railInkMuted),
                const SizedBox(width: 6),
                Text(when, style: text.bodySmall?.copyWith(color: AppColors.railInkMuted)),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

class _PrayerRequests extends ConsumerStatefulWidget {
  const _PrayerRequests();

  @override
  ConsumerState<_PrayerRequests> createState() => _PrayerRequestsState();
}

class _PrayerRequestsState extends ConsumerState<_PrayerRequests> {
  String? _category;

  static String _label(String raw) =>
      PropheticSeedPrayerCategory.values.where((c) => c.name == raw).firstOrNull?.label ?? raw;

  @override
  Widget build(BuildContext context) {
    final asyncPrayers = ref.watch(adminPropheticSeedPrayersProvider);
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final List<PropheticSeedPrayer> all = [...?asyncPrayers.value]..sort((a, b) => b.createdAt.compareTo(a.createdAt));
    final Map<String, int> counts = {};
    for (final p in all) {
      counts[p.category] = (counts[p.category] ?? 0) + 1;
    }
    final List<PropheticSeedPrayer> shown = _category == null
        ? all
        : all.where((p) => p.category == _category).toList();
    final int thisWeek = all.where((p) => DateTime.now().difference(p.createdAt).inDays < 7).length;

    return DecoratedBox(
      decoration: BoxDecoration(
        color: Theme.of(context).brightness == Brightness.dark
            ? scheme.surfaceContainer
            : scheme.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: scheme.outlineVariant),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(AppSpacing.lg, AppSpacing.lg, AppSpacing.lg, AppSpacing.md),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(
                      'Prayer requests',
                      style: Theme.of(context).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700),
                    ),
                    const Spacer(),
                    if (asyncPrayers.hasValue)
                      Text(
                        '${all.length} in total · $thisWeek this week',
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(color: scheme.onSurfaceVariant),
                      ),
                  ],
                ),
                if (all.isNotEmpty) ...[
                  const SizedBox(height: AppSpacing.md),
                  Wrap(
                    spacing: AppSpacing.sm,
                    runSpacing: AppSpacing.sm,
                    children: [
                      ChoiceChip(
                        label: Text('All  ${all.length}'),
                        selected: _category == null,
                        onSelected: (_) => setState(() => _category = null),
                      ),
                      for (final MapEntry<String, int> e
                          in (counts.entries.toList()..sort((a, b) => b.value.compareTo(a.value))))
                        ChoiceChip(
                          label: Text('${_label(e.key)}  ${e.value}'),
                          selected: _category == e.key,
                          onSelected: (_) => setState(() => _category = e.key),
                        ),
                    ],
                  ),
                ],
              ],
            ),
          ),
          Divider(height: 1, color: scheme.outlineVariant),
          Expanded(
            child: asyncPrayers.when(
              data: (_) => shown.isEmpty
                  ? const Padding(
                      padding: EdgeInsets.all(AppSpacing.lg),
                      child: EmptyNote(
                        'No prayer requests yet. Requests members send from the campaign page appear here.',
                      ),
                    )
                  : ListView.separated(
                      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
                      itemCount: shown.length,
                      separatorBuilder: (context, index) =>
                          Divider(height: 1, color: scheme.outlineVariant.withValues(alpha: 0.6)),
                      itemBuilder: (context, i) => _PrayerRow(prayer: shown[i], category: _label(shown[i].category)),
                    ),
              loading: () => const Padding(padding: EdgeInsets.all(AppSpacing.lg), child: LoadingRows()),
              error: (error, stackTrace) => Padding(
                padding: const EdgeInsets.all(AppSpacing.lg),
                child: Row(
                  children: [
                    const Expanded(child: EmptyNote("Couldn't load prayer requests.")),
                    TextButton(
                      onPressed: () => ref.invalidate(adminPropheticSeedPrayersProvider),
                      child: const Text('Try again'),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _PrayerRow extends StatelessWidget {
  const _PrayerRow({required this.prayer, required this.category});

  final PropheticSeedPrayer prayer;
  final String category;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final TextTheme text = Theme.of(context).textTheme;
    final DateTime at = prayer.createdAt.toLocal();
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              StatusChip(category, tone: ChipTone.accent),
              if (prayer.keepPrivate) ...[
                const SizedBox(width: AppSpacing.sm),
                const Tooltip(
                  message: 'The member asked to keep this private.',
                  child: StatusChip('Private', icon: Icons.lock_outline),
                ),
              ],
              const Spacer(),
              Text('${shortDate(at)}, ${hhmm(at)}', style: text.bodySmall?.copyWith(color: scheme.onSurfaceVariant)),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          SelectableText(prayer.prayerText, style: text.bodyMedium?.copyWith(height: 1.45)),
        ],
      ),
    );
  }
}
