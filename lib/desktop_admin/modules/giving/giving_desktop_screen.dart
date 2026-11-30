import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theming/app_spacing.dart';
import '../../../core/widgets/admin_confirm_dialog.dart';
import '../../../features/admin_console/presentation/providers/admin_funds_provider.dart';
import '../../../features/admin_console/presentation/providers/fund_delete_view_model.dart';
import '../../../features/admin_console/presentation/widgets/fund_admin_form.dart';
import '../../../features/giving/domain/entities/admin_gift.dart';
import '../../../features/giving/domain/entities/admin_recurring_gift.dart';
import '../../../features/giving/domain/entities/fund.dart';
import '../../../features/giving/domain/entities/gift.dart';
import '../../../features/giving/domain/entities/recurring_gift.dart';
import '../../../features/giving/presentation/providers/all_gifts_provider.dart';
import '../../../features/giving/presentation/providers/all_recurring_gifts_provider.dart';
import '../../../features/giving/presentation/providers/fund_raised_totals_provider.dart';
import '../../../features/giving/presentation/utils/currency_formatting.dart';
import '../../../features/giving/presentation/utils/date_formatting.dart';
import '../../widgets/admin_data_table.dart';
import '../../widgets/admin_form_dialog.dart';
import '../../widgets/admin_status_chip.dart';
import '../dashboard/dashboard_desktop_screen.dart' show monthTotalCents, shortDate;
import '../dashboard/dashboard_widgets.dart';

/// Giving at a glance (this month, recurring, funds, anything that failed),
/// then the three lists as full-width tabs. Charges are only ever written
/// server-side; Funds is the only list with authoring.
class GivingDesktopScreen extends ConsumerWidget {
  const GivingDesktopScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final asyncGifts = ref.watch(allGiftsProvider);
    final asyncRecurring = ref.watch(allRecurringGiftsProvider);
    final asyncFunds = ref.watch(adminFundsProvider);
    final DateTime now = DateTime.now();
    final DateTime last = DateTime(now.year, now.month - 1);

    final List<AdminGift>? gifts = asyncGifts.value;
    final int? thisMonth = gifts == null ? null : monthTotalCents(gifts, now.year, now.month);
    final int? lastMonth = gifts == null ? null : monthTotalCents(gifts, last.year, last.month);
    final List<AdminRecurringGift>? recurring = asyncRecurring.value;
    final int? activeRecurring = recurring?.where((g) => g.status == RecurringGiftStatus.active).length;
    final int? needsLook = gifts
        ?.where(
          (g) =>
              (g.status == GiftStatus.failed || g.status == GiftStatus.pending) &&
              now.difference(g.createdAt).inDays <= 30,
        )
        .length;

    String? comparison() {
      if (thisMonth == null || lastMonth == null) return null;
      if (lastMonth == 0) return thisMonth == 0 ? 'Nothing last month either' : 'Nothing last month';
      final int pct = ((thisMonth - lastMonth).abs() * 100 / lastMonth).round();
      return '${thisMonth >= lastMonth ? '+' : '−'}$pct% vs last month';
    }

    return DefaultTabController(
      length: 3,
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.xl),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            KpiStrip(
              items: [
                Kpi(
                  label: 'Given this month',
                  value: thisMonth == null ? null : formatAmountCents(thisMonth),
                  error: asyncGifts.hasError,
                  comparison: comparison(),
                ),
                Kpi(
                  label: 'Gifts this month',
                  value: gifts
                      ?.where(
                        (g) =>
                            g.status == GiftStatus.succeeded &&
                            g.createdAt.year == now.year &&
                            g.createdAt.month == now.month,
                      )
                      .length
                      .toString(),
                  error: asyncGifts.hasError,
                ),
                Kpi(
                  label: 'Recurring givers',
                  value: activeRecurring?.toString(),
                  error: asyncRecurring.hasError,
                  comparison: recurring == null
                      ? null
                      : '${recurring.length - (activeRecurring ?? 0)} paused or cancelled',
                ),
                Kpi(
                  label: 'Active funds',
                  value: asyncFunds.value?.where((f) => f.isActive).length.toString(),
                  error: asyncFunds.hasError,
                ),
                Kpi(
                  label: 'Failed or pending',
                  value: needsLook?.toString(),
                  error: asyncGifts.hasError,
                  comparison: needsLook == null ? null : 'Last 30 days',
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.lg),
            Align(
              alignment: Alignment.centerLeft,
              child: TabBar(
                isScrollable: true,
                tabAlignment: TabAlignment.start,
                dividerColor: Colors.transparent,
                tabs: [
                  Tab(text: _label('Gifts', gifts?.length)),
                  Tab(text: _label('Recurring', recurring?.length)),
                  Tab(text: _label('Funds', asyncFunds.value?.length)),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            const Expanded(
              child: TabBarView(
                children: [_GiftsTable(), _RecurringTable(), _FundsTable()],
              ),
            ),
          ],
        ),
      ),
    );
  }

  static String _label(String name, int? count) => count == null ? name : '$name  $count';
}

Widget _loading() => const Center(child: CircularProgressIndicator());

Widget _error(String what, VoidCallback retry) => Center(
  child: Column(
    mainAxisSize: MainAxisSize.min,
    children: [
      Text("Couldn't load $what."),
      TextButton(onPressed: retry, child: const Text('Try again')),
    ],
  ),
);

class _GiftsTable extends ConsumerWidget {
  const _GiftsTable();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return ref
        .watch(allGiftsProvider)
        .when(
          data: (gifts) => AdminDataTable<AdminGift>(
            rows: [...gifts]..sort((a, b) => b.createdAt.compareTo(a.createdAt)),
            rowId: (g) => g.id,
            searchableText: (g) => '${g.memberName} ${g.fundName ?? ''}',
            searchHint: 'Search member or fund',
            emptyMessage: 'No gifts yet. Gifts members make in the app appear here.',
            columns: [
              DataTableColumnSpec<AdminGift>(
                label: 'Member',
                comparator: (a, b) => a.memberName.compareTo(b.memberName),
                cellBuilder: (g) => TitleCell(g.memberName),
              ),
              DataTableColumnSpec<AdminGift>(
                label: 'Fund',
                comparator: (a, b) => (a.fundName ?? '').compareTo(b.fundName ?? ''),
                cellBuilder: (g) => Text(g.fundName ?? 'General giving'),
              ),
              DataTableColumnSpec<AdminGift>(
                label: 'Amount',
                comparator: (a, b) => a.amountCents.compareTo(b.amountCents),
                cellBuilder: (g) => NumberCell(
                  formatAmountCents(g.amountCents, currency: g.currency),
                  muted: g.status != GiftStatus.succeeded,
                ),
              ),
              DataTableColumnSpec<AdminGift>(
                label: 'Date',
                comparator: (a, b) => a.createdAt.compareTo(b.createdAt),
                cellBuilder: (g) => Text(formatGiftDate(g.createdAt)),
              ),
              DataTableColumnSpec<AdminGift>(
                label: 'Status',
                comparator: (a, b) => a.status.index.compareTo(b.status.index),
                cellBuilder: (g) => switch (g.status) {
                  GiftStatus.succeeded => const StatusChip('Received', tone: ChipTone.good),
                  GiftStatus.pending => const StatusChip('Pending', tone: ChipTone.warn),
                  GiftStatus.failed => const StatusChip('Failed', tone: ChipTone.bad),
                  GiftStatus.refunded => const StatusChip('Refunded'),
                },
              ),
            ],
          ),
          loading: _loading,
          error: (error, stackTrace) => _error('gifts', () => ref.invalidate(allGiftsProvider)),
        );
  }
}

class _RecurringTable extends ConsumerWidget {
  const _RecurringTable();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return ref
        .watch(allRecurringGiftsProvider)
        .when(
          data: (gifts) => AdminDataTable<AdminRecurringGift>(
            rows: [...gifts]..sort((a, b) => a.status.index.compareTo(b.status.index)),
            rowId: (g) => g.id,
            searchableText: (g) => '${g.memberName} ${g.fundName ?? ''}',
            searchHint: 'Search member or fund',
            emptyMessage: 'No recurring gifts yet.',
            columns: [
              DataTableColumnSpec<AdminRecurringGift>(
                label: 'Member',
                comparator: (a, b) => a.memberName.compareTo(b.memberName),
                cellBuilder: (g) => TitleCell(g.memberName),
              ),
              DataTableColumnSpec<AdminRecurringGift>(
                label: 'Fund',
                cellBuilder: (g) => Text(g.fundName ?? 'General giving'),
              ),
              DataTableColumnSpec<AdminRecurringGift>(
                label: 'Amount',
                comparator: (a, b) => a.amountCents.compareTo(b.amountCents),
                cellBuilder: (g) => NumberCell(formatAmountCents(g.amountCents, currency: g.currency)),
              ),
              DataTableColumnSpec<AdminRecurringGift>(
                label: 'Every',
                comparator: (a, b) => a.interval.index.compareTo(b.interval.index),
                cellBuilder: (g) => Text(g.interval == GivingInterval.weekly ? 'Week' : 'Month'),
              ),
              DataTableColumnSpec<AdminRecurringGift>(
                label: 'Status',
                comparator: (a, b) => a.status.index.compareTo(b.status.index),
                cellBuilder: (g) => switch (g.status) {
                  RecurringGiftStatus.active => const StatusChip('Active', tone: ChipTone.good),
                  RecurringGiftStatus.paused => const StatusChip('Paused', tone: ChipTone.warn),
                  RecurringGiftStatus.canceled => const StatusChip('Cancelled'),
                },
              ),
            ],
          ),
          loading: _loading,
          error: (error, stackTrace) => _error('recurring gifts', () => ref.invalidate(allRecurringGiftsProvider)),
        );
  }
}

class _FundsTable extends ConsumerWidget {
  const _FundsTable();

  Future<void> _openForm(BuildContext context, {Fund? existingFund}) {
    return showAdminFormDialog(
      context: context,
      title: existingFund == null ? 'New fund' : 'Edit fund',
      child: FundAdminForm(existingFund: existingFund, onSaved: () => Navigator.of(context).pop()),
    );
  }

  Future<void> _delete(BuildContext context, WidgetRef ref, String id) async {
    final bool confirmed = await showAdminConfirmDialog(
      context,
      title: 'Delete this fund?',
      message: 'Members will no longer be able to give toward it. Past gifts are kept. This cannot be undone.',
      isDestructive: true,
    );
    if (!confirmed) return;
    await ref.read(fundDeleteViewModelProvider(id).notifier).delete();
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final Map<String, int> raised = ref.watch(fundRaisedTotalsProvider).value ?? const {};
    return ref
        .watch(adminFundsProvider)
        .when(
          data: (funds) => AdminDataTable<Fund>(
            rows: funds,
            rowId: (f) => f.id,
            searchableText: (f) => f.name,
            searchHint: 'Search funds',
            onRowTap: (f) => _openForm(context, existingFund: f),
            emptyMessage: 'No funds yet. Add one so members can choose what they give toward.',
            actions: [
              FilledButton.icon(
                style: FilledButton.styleFrom(minimumSize: const Size(0, 40)),
                icon: const Icon(Icons.add, size: 18),
                label: const Text('New fund'),
                onPressed: () => _openForm(context),
              ),
            ],
            columns: [
              DataTableColumnSpec<Fund>(
                label: 'Fund',
                comparator: (a, b) => a.name.compareTo(b.name),
                cellBuilder: (f) => TitleCell(f.name, subtitle: f.description),
              ),
              DataTableColumnSpec<Fund>(
                label: 'Type',
                cellBuilder: (f) => f.isCampaign
                    ? const StatusChip('Campaign', tone: ChipTone.accent, icon: Icons.flag_outlined)
                    : const StatusChip('Ongoing'),
              ),
              DataTableColumnSpec<Fund>(
                label: 'Progress',
                cellBuilder: (f) => f.isCampaign
                    ? _Progress(raisedCents: raised[f.id] ?? 0, goalCents: f.goalAmountCents!)
                    : Text(
                        raised[f.id] == null ? '—' : '${formatAmountCents(raised[f.id]!)} raised',
                        style: TextStyle(color: Theme.of(context).colorScheme.onSurfaceVariant),
                      ),
              ),
              DataTableColumnSpec<Fund>(
                label: 'Ends',
                cellBuilder: (f) => Text(f.campaignEndsAt == null ? '—' : shortDate(f.campaignEndsAt!.toLocal())),
              ),
              DataTableColumnSpec<Fund>(
                label: 'Visible',
                comparator: (a, b) => (a.isActive ? 0 : 1).compareTo(b.isActive ? 0 : 1),
                cellBuilder: (f) =>
                    f.isActive ? const StatusChip('In the app', tone: ChipTone.good) : const StatusChip('Hidden'),
              ),
              DataTableColumnSpec<Fund>(
                label: '',
                cellBuilder: (f) => IconButton(
                  tooltip: 'Delete',
                  icon: Icon(Icons.delete_outline, color: Theme.of(context).colorScheme.error),
                  onPressed: () => _delete(context, ref, f.id),
                ),
              ),
            ],
          ),
          loading: _loading,
          error: (error, stackTrace) => _error('funds', () => ref.invalidate(adminFundsProvider)),
        );
  }
}

class _Progress extends StatelessWidget {
  const _Progress({required this.raisedCents, required this.goalCents});

  final int raisedCents;
  final int goalCents;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final double share = goalCents <= 0 ? 0 : (raisedCents / goalCents).clamp(0, 1).toDouble();
    return SizedBox(
      width: 200,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '${formatAmountCents(raisedCents)} of ${formatAmountCents(goalCents)}',
            style: Theme.of(context).textTheme.bodySmall?.copyWith(fontFeatures: const [FontFeature.tabularFigures()]),
          ),
          const SizedBox(height: 4),
          ClipRRect(
            borderRadius: BorderRadius.circular(999),
            child: LinearProgressIndicator(
              value: share,
              minHeight: 6,
              backgroundColor: scheme.surfaceContainerHigh,
              color: share >= 1 ? chipToneColor(context, ChipTone.good) : scheme.primary,
            ),
          ),
        ],
      ),
    );
  }
}
