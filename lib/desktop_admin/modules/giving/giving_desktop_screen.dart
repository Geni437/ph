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

/// Three panes side by side — Funds (full CRUD), Gifts (read-only) and
/// Recurring (read-only) all visible at once, rather than mobile's three
/// tabs switched one at a time. Every charge still only ever gets
/// written server-side via Stripe (unchanged invariant) — Funds is the
/// only pane with any authoring.
class GivingDesktopScreen extends StatelessWidget {
  const GivingDesktopScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const Padding(
      padding: EdgeInsets.all(AppSpacing.xl),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(child: _FundsPane()),
          SizedBox(width: AppSpacing.lg),
          Expanded(child: _GiftsPane()),
          SizedBox(width: AppSpacing.lg),
          Expanded(child: _RecurringPane()),
        ],
      ),
    );
  }
}

class _FundsPane extends ConsumerWidget {
  const _FundsPane();

  Future<void> _openForm(BuildContext context, {Fund? existingFund}) {
    return showAdminFormDialog(
      context: context,
      title: existingFund == null ? 'New Fund' : 'Edit Fund',
      child: FundAdminForm(
        existingFund: existingFund,
        onSaved: () => Navigator.of(context).pop(),
      ),
    );
  }

  Future<void> _delete(BuildContext context, WidgetRef ref, String id) async {
    final bool confirmed = await showAdminConfirmDialog(
      context,
      title: 'Delete this fund?',
      message:
          'Members will no longer be able to give toward it. Past gifts '
          'are kept. This cannot be undone.',
      isDestructive: true,
    );
    if (!confirmed) return;
    await ref.read(fundDeleteViewModelProvider(id).notifier).delete();
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final asyncFunds = ref.watch(adminFundsProvider);
    final Map<String, int> raisedTotals =
        ref.watch(fundRaisedTotalsProvider).value ?? const {};

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Text('Funds', style: Theme.of(context).textTheme.titleMedium),
            const Spacer(),
            IconButton(
              tooltip: 'Add Fund',
              icon: const Icon(Icons.add),
              onPressed: () => _openForm(context),
            ),
          ],
        ),
        Expanded(
          child: asyncFunds.when(
            data: (funds) => AdminDataTable<Fund>(
              rows: funds,
              rowId: (f) => f.id,
              onRowTap: (f) => _openForm(context, existingFund: f),
              emptyMessage: 'No funds yet.',
              columns: [
                DataTableColumnSpec<Fund>(
                  label: 'Name',
                  comparator: (a, b) => a.name.compareTo(b.name),
                  cellBuilder: (f) => Text(f.name),
                ),
                DataTableColumnSpec<Fund>(
                  label: 'Status',
                  cellBuilder: (f) => Text(
                    [
                      if (f.isCampaign) 'Campaign',
                      if (f.isActive) 'Active' else 'Inactive',
                    ].join(' · '),
                  ),
                ),
                DataTableColumnSpec<Fund>(
                  label: 'Raised',
                  cellBuilder: (f) => Text(
                    f.isCampaign
                        ? '${formatAmountCents(raisedTotals[f.id] ?? 0)} / '
                              '${formatAmountCents(f.goalAmountCents!)}'
                        : '—',
                  ),
                ),
                DataTableColumnSpec<Fund>(
                  label: '',
                  cellBuilder: (f) => IconButton(
                    tooltip: 'Delete',
                    icon: Icon(
                      Icons.delete_outline,
                      color: Theme.of(context).colorScheme.error,
                    ),
                    onPressed: () => _delete(context, ref, f.id),
                  ),
                ),
              ],
            ),
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (error, stackTrace) =>
                const Center(child: Text("Couldn't load funds.")),
          ),
        ),
      ],
    );
  }
}

class _GiftsPane extends ConsumerWidget {
  const _GiftsPane();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final asyncGifts = ref.watch(allGiftsProvider);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Gifts', style: Theme.of(context).textTheme.titleMedium),
        Expanded(
          child: asyncGifts.when(
            data: (gifts) => AdminDataTable<AdminGift>(
              rows: gifts,
              rowId: (g) => g.id,
              searchableText: (g) => g.memberName,
              emptyMessage: 'No gifts yet.',
              columns: [
                DataTableColumnSpec<AdminGift>(
                  label: 'Member',
                  comparator: (a, b) => a.memberName.compareTo(b.memberName),
                  cellBuilder: (g) => Text(g.memberName),
                ),
                DataTableColumnSpec<AdminGift>(
                  label: 'Fund',
                  cellBuilder: (g) => Text(g.fundName ?? 'Gift'),
                ),
                DataTableColumnSpec<AdminGift>(
                  label: 'Amount',
                  comparator: (a, b) => a.amountCents.compareTo(b.amountCents),
                  cellBuilder: (g) =>
                      Text(formatAmountCents(g.amountCents, currency: g.currency)),
                ),
                DataTableColumnSpec<AdminGift>(
                  label: 'Date',
                  comparator: (a, b) => a.createdAt.compareTo(b.createdAt),
                  cellBuilder: (g) => Text(formatGiftDate(g.createdAt)),
                ),
                DataTableColumnSpec<AdminGift>(
                  label: 'Status',
                  cellBuilder: (g) => Text(switch (g.status) {
                    GiftStatus.pending => 'Pending',
                    GiftStatus.succeeded => 'Succeeded',
                    GiftStatus.failed => 'Failed',
                    GiftStatus.refunded => 'Refunded',
                  }),
                ),
              ],
            ),
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (error, stackTrace) =>
                const Center(child: Text("Couldn't load gifts.")),
          ),
        ),
      ],
    );
  }
}

class _RecurringPane extends ConsumerWidget {
  const _RecurringPane();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final asyncRecurring = ref.watch(allRecurringGiftsProvider);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Recurring', style: Theme.of(context).textTheme.titleMedium),
        Expanded(
          child: asyncRecurring.when(
            data: (gifts) => AdminDataTable<AdminRecurringGift>(
              rows: gifts,
              rowId: (g) => g.id,
              searchableText: (g) => g.memberName,
              emptyMessage: 'No recurring gifts yet.',
              columns: [
                DataTableColumnSpec<AdminRecurringGift>(
                  label: 'Member',
                  comparator: (a, b) => a.memberName.compareTo(b.memberName),
                  cellBuilder: (g) => Text(g.memberName),
                ),
                DataTableColumnSpec<AdminRecurringGift>(
                  label: 'Fund',
                  cellBuilder: (g) => Text(g.fundName ?? 'Gift'),
                ),
                DataTableColumnSpec<AdminRecurringGift>(
                  label: 'Amount',
                  comparator: (a, b) => a.amountCents.compareTo(b.amountCents),
                  cellBuilder: (g) => Text(
                    '${formatAmountCents(g.amountCents, currency: g.currency)} '
                    '/ ${g.interval.label}',
                  ),
                ),
                DataTableColumnSpec<AdminRecurringGift>(
                  label: 'Status',
                  cellBuilder: (g) => Text(
                    g.status == RecurringGiftStatus.active
                        ? 'Active'
                        : g.status.name,
                  ),
                ),
              ],
            ),
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (error, stackTrace) =>
                const Center(child: Text("Couldn't load recurring gifts.")),
          ),
        ),
      ],
    );
  }
}
