import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/error/failure.dart';
import '../../../core/error/failure_message.dart';
import '../../../core/theming/app_spacing.dart';
import '../../../core/widgets/admin_confirm_dialog.dart';
import '../../../features/admin_console/domain/entities/admin_user.dart';
import '../../../features/admin_console/presentation/providers/admin_users_provider.dart';
import '../../../features/admin_console/presentation/providers/user_role_view_model.dart';
import '../../../features/auth/presentation/providers/current_user_id_provider.dart';
import '../../../features/profile/domain/entities/profile.dart';
import '../../widgets/admin_bulk_action_bar.dart';
import '../../widgets/admin_data_table.dart';
import '../../widgets/admin_desktop_toast.dart';
import '../../widgets/admin_status_chip.dart';
import '../dashboard/dashboard_widgets.dart';

/// Every member, with the same Edge-Function-backed data source and
/// self-demotion guard as `UsersAdminScreen` — the desktop enhancement
/// over mobile is bulk role changes across many selected members at
/// once, something a one-row-at-a-time mobile list never offered.
class UsersDesktopScreen extends ConsumerStatefulWidget {
  const UsersDesktopScreen({super.key});

  @override
  ConsumerState<UsersDesktopScreen> createState() => _UsersDesktopScreenState();
}

class _UsersDesktopScreenState extends ConsumerState<UsersDesktopScreen> {
  Set<String> _selectedIds = {};

  Future<void> _changeRole(AdminUser user, UserRole newRole) async {
    if (newRole == user.role) return;
    final String name = user.displayName ?? user.email ?? 'this member';
    final bool confirmed = await showAdminConfirmDialog(
      context,
      title: newRole == UserRole.admin ? 'Grant admin access?' : 'Remove admin access?',
      message: newRole == UserRole.admin
          ? '$name will be able to manage every part of this app.'
          : '$name will lose access to the admin app.',
      isDestructive: newRole == UserRole.member,
    );
    if (!confirmed) return;
    await _applyRole(user.id, newRole);
  }

  Future<void> _applyRole(String userId, UserRole role) async {
    await ref.read(userRoleViewModelProvider(userId).notifier).updateRole(role);
    if (!mounted) return;
    final Object? error = ref.read(userRoleViewModelProvider(userId)).error;
    if (error is Failure) {
      showAdminDesktopToast(context, failureMessage(error), isError: true);
    }
  }

  Future<void> _bulkChangeRole(List<AdminUser> users, UserRole newRole) async {
    final bool confirmed = await showAdminConfirmDialog(
      context,
      title: newRole == UserRole.admin
          ? 'Grant admin access to ${users.length} members?'
          : 'Remove admin access from ${users.length} members?',
      isDestructive: newRole == UserRole.member,
      message: newRole == UserRole.admin
          ? 'They will be able to manage every part of this app.'
          : 'They will lose access to the admin app.',
    );
    if (!confirmed) return;
    for (final user in users) {
      await _applyRole(user.id, newRole);
    }
    if (!mounted) return;
    setState(() => _selectedIds = {});
  }

  @override
  Widget build(BuildContext context) {
    final asyncUsers = ref.watch(adminUsersProvider);
    final String currentUserId = ref.watch(currentUserIdProvider);

    return Padding(
      padding: const EdgeInsets.all(AppSpacing.xl),
      child: asyncUsers.when(
        data: (users) {
          final Map<String, AdminUser> byId = {
            for (final u in users) u.id: u,
          };
          final List<AdminUser> selectedUsers = _selectedIds.map((id) => byId[id]).whereType<AdminUser>().toList();

          final DateTime now = DateTime.now();
          final int admins = users.where((u) => u.role == UserRole.admin).length;
          final int newThisMonth = users.where((u) => now.difference(u.createdAt).inDays < 30).length;
          final int activeWeek = users
              .where((u) => u.lastSignInAt != null && now.difference(u.lastSignInAt!).inDays < 7)
              .length;

          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              KpiStrip(
                items: [
                  Kpi(label: 'Members', value: '${users.length}'),
                  Kpi(label: 'Joined in the last 30 days', value: '$newThisMonth'),
                  Kpi(
                    label: 'Signed in this week',
                    value: '$activeWeek',
                    comparison: users.isEmpty ? null : '${(activeWeek * 100 / users.length).round()}% of members',
                  ),
                  Kpi(label: 'Admins', value: '$admins', comparison: 'Can use this app'),
                ],
              ),
              const SizedBox(height: AppSpacing.lg),
              if (_selectedIds.isNotEmpty)
                AdminBulkActionBar(
                  selectedCount: _selectedIds.length,
                  onClearSelection: () => setState(() => _selectedIds = {}),
                  actions: [
                    OutlinedButton(
                      onPressed: () => _bulkChangeRole(selectedUsers, UserRole.member),
                      child: const Text('Set as Member'),
                    ),
                    FilledButton(
                      onPressed: () => _bulkChangeRole(selectedUsers, UserRole.admin),
                      child: const Text('Set as Admin'),
                    ),
                  ],
                ),
              Expanded(
                child: AdminDataTable<AdminUser>(
                  rows: users,
                  rowId: (u) => u.id,
                  searchableText: (u) => '${u.displayName ?? ''} ${u.email ?? ''}',
                  searchHint: 'Search name or email',
                  selectable: true,
                  selectedIds: _selectedIds,
                  isRowSelectable: (u) => u.id != currentUserId,
                  onSelectionChanged: (ids) => setState(() => _selectedIds = ids),
                  emptyMessage: 'No members yet.',
                  columns: [
                    DataTableColumnSpec<AdminUser>(
                      label: 'Name',
                      comparator: (a, b) => (a.displayName ?? '').compareTo(
                        b.displayName ?? '',
                      ),
                      cellBuilder: (u) => Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          CircleAvatar(
                            radius: 16,
                            backgroundColor: Theme.of(context).colorScheme.primaryContainer,
                            foregroundColor: Theme.of(context).colorScheme.onPrimaryContainer,
                            backgroundImage: u.avatarUrl == null ? null : NetworkImage(u.avatarUrl!),
                            child: u.avatarUrl == null
                                ? Text(_initial(u), style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700))
                                : null,
                          ),
                          const SizedBox(width: AppSpacing.md),
                          TitleCell(
                            u.displayName ?? 'Member',
                            subtitle: u.id == currentUserId ? 'You' : null,
                            maxWidth: 240,
                          ),
                        ],
                      ),
                    ),
                    DataTableColumnSpec<AdminUser>(
                      label: 'Email',
                      comparator: (a, b) => (a.email ?? '').compareTo(b.email ?? ''),
                      cellBuilder: (u) => Text(u.email ?? '—'),
                    ),
                    DataTableColumnSpec<AdminUser>(
                      label: 'Joined',
                      comparator: (a, b) => a.createdAt.compareTo(b.createdAt),
                      cellBuilder: (u) => Text(_formatDate(u.createdAt)),
                    ),
                    DataTableColumnSpec<AdminUser>(
                      label: 'Last signed in',
                      comparator: (a, b) => (a.lastSignInAt ?? DateTime(0)).compareTo(b.lastSignInAt ?? DateTime(0)),
                      cellBuilder: (u) => Text(
                        u.lastSignInAt == null ? '—' : _formatDate(u.lastSignInAt!),
                      ),
                    ),
                    DataTableColumnSpec<AdminUser>(
                      label: 'Role',
                      comparator: (a, b) => a.role.name.compareTo(b.role.name),
                      cellBuilder: (u) {
                        final bool isSelf = u.id == currentUserId;
                        final bool isUpdating = ref.watch(
                          userRoleViewModelProvider(
                            u.id,
                          ).select((s) => s.isLoading),
                        );
                        if (isUpdating) {
                          return const SizedBox(
                            width: 16,
                            height: 16,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          );
                        }
                        if (isSelf) {
                          return Tooltip(
                            message: "You can't change your own role.",
                            child: _RoleChip(role: u.role),
                          );
                        }
                        return PopupMenuButton<UserRole>(
                          initialValue: u.role,
                          onSelected: (role) => _changeRole(u, role),
                          itemBuilder: (context) => const [
                            PopupMenuItem(
                              value: UserRole.member,
                              child: Text('Member'),
                            ),
                            PopupMenuItem(
                              value: UserRole.admin,
                              child: Text('Admin'),
                            ),
                          ],
                          tooltip: 'Change role',
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              _RoleChip(role: u.role),
                              const Icon(Icons.expand_more, size: 18),
                            ],
                          ),
                        );
                      },
                    ),
                  ],
                ),
              ),
            ],
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, stackTrace) => Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text("Couldn't load users."),
              const SizedBox(height: AppSpacing.sm),
              TextButton(
                onPressed: () => ref.invalidate(adminUsersProvider),
                child: const Text('Retry'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  String _initial(AdminUser user) {
    final String? source = user.displayName ?? user.email;
    if (source == null || source.isEmpty) return '?';
    return source[0].toUpperCase();
  }

  String _formatDate(DateTime date) {
    const months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ];
    return '${months[date.month - 1]} ${date.day}, ${date.year}';
  }
}

class _RoleChip extends StatelessWidget {
  const _RoleChip({required this.role});

  final UserRole role;

  @override
  Widget build(BuildContext context) => role == UserRole.admin
      ? const StatusChip('Admin', tone: ChipTone.accent, icon: Icons.shield_outlined)
      : const StatusChip('Member');
}
