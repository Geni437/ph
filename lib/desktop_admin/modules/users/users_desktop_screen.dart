import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/error/failure.dart';
import '../../../core/error/failure_message.dart';
import '../../../core/error/result.dart';
import '../../../core/theming/app_spacing.dart';
import '../../../core/widgets/admin_confirm_dialog.dart';
import '../../../features/admin_console/data/repositories/admin_users_repository_impl.dart';
import '../../../features/admin_console/domain/entities/admin_user.dart';
import '../../../features/admin_console/domain/repositories/admin_users_repository.dart';
import '../../../features/admin_console/presentation/providers/admin_users_provider.dart';
import '../../../features/admin_console/presentation/providers/user_role_view_model.dart';
import '../../../features/auth/presentation/providers/current_user_id_provider.dart';
import '../../../features/profile/domain/entities/profile.dart';
import '../../widgets/admin_bulk_action_bar.dart';
import '../../widgets/admin_data_table.dart';
import '../../widgets/admin_desktop_toast.dart';
import '../../widgets/admin_field.dart';
import '../../widgets/admin_form_dialog.dart';
import '../../widgets/admin_status_chip.dart';
import '../dashboard/dashboard_desktop_screen.dart' show fullDate;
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

  String _name(AdminUser user) => user.displayName ?? user.email ?? 'this member';

  /// Runs one account change, then refreshes the list. True when it worked.
  Future<bool> _manage(AdminUserAction action, String done) async {
    final result = await ref.read(adminUsersRepositoryProvider).manageUser(action);
    if (!mounted) return false;
    return result.fold(
      (failure) {
        showAdminDesktopToast(context, failureMessage(failure), isError: true);
        return false;
      },
      (_) {
        ref.invalidate(adminUsersProvider);
        showAdminDesktopToast(context, done);
        return true;
      },
    );
  }

  Future<void> _edit(AdminUser user) => showAdminFormDialog(
    context: context,
    title: 'Edit ${_name(user)}',
    child: _EditUserForm(
      user: user,
      onSave: (action) async {
        if (await _manage(action, 'Saved ${_name(user)}') && mounted) Navigator.of(context).pop();
      },
    ),
  );

  Future<void> _setPassword(AdminUser user) => showAdminFormDialog(
    context: context,
    title: 'Set a new password for ${_name(user)}',
    child: _PasswordForm(
      onSave: (password) async {
        final bool ok = await _manage(
          SetUserPassword(user.id, password),
          'Password changed. ${_name(user)} has been signed out everywhere.',
        );
        if (ok && mounted) Navigator.of(context).pop();
      },
    ),
  );

  Future<void> _toggleSuspend(AdminUser user) async {
    final bool suspend = !user.suspended;
    final bool confirmed = await showAdminConfirmDialog(
      context,
      title: suspend ? 'Suspend ${_name(user)}?' : 'Reactivate ${_name(user)}?',
      message: suspend
          ? 'They are signed out and can’t sign in until you reactivate them. Nothing is deleted.'
          : 'They can sign in again with their current password.',
      confirmLabel: suspend ? 'Suspend' : 'Reactivate',
      isDestructive: suspend,
    );
    if (!confirmed) return;
    await _manage(
      SuspendUser(user.id, suspend: suspend),
      suspend ? 'Suspended ${_name(user)}' : 'Reactivated ${_name(user)}',
    );
  }

  Future<void> _delete(AdminUser user) async {
    final bool confirmed = await showAdminConfirmDialog(
      context,
      title: 'Delete ${_name(user)} permanently?',
      message:
          'Their account, profile, notes, highlights and progress are deleted and can’t be restored. '
          'Their giving records stay in the church’s books without their name. '
          'To block them for now instead, suspend them.',
      confirmLabel: 'Delete permanently',
      isDestructive: true,
    );
    if (!confirmed) return;
    await _manage(DeleteUser(user.id), 'Deleted ${_name(user)}');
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
                  searchableText: (u) => '${u.displayName ?? ''} ${u.email ?? ''} ${u.phone ?? ''}',
                  searchHint: 'Search name, email or phone',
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
                      label: 'Phone',
                      comparator: (a, b) => (a.phone ?? '').compareTo(b.phone ?? ''),
                      cellBuilder: (u) => Text(u.phone ?? '—'),
                    ),
                    DataTableColumnSpec<AdminUser>(
                      label: 'Joined',
                      comparator: (a, b) => a.createdAt.compareTo(b.createdAt),
                      cellBuilder: (u) => Text(fullDate(u.createdAt.toLocal())),
                    ),
                    DataTableColumnSpec<AdminUser>(
                      label: 'Last signed in',
                      comparator: (a, b) => (a.lastSignInAt ?? DateTime(0)).compareTo(b.lastSignInAt ?? DateTime(0)),
                      cellBuilder: (u) => Text(
                        u.lastSignInAt == null ? '—' : fullDate(u.lastSignInAt!.toLocal()),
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
                        if (u.suspended) {
                          return Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              _RoleChip(role: u.role),
                              const SizedBox(width: AppSpacing.xs),
                              const StatusChip('Suspended', tone: ChipTone.bad, icon: Icons.block),
                            ],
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
                    DataTableColumnSpec<AdminUser>(
                      label: 'Actions',
                      cellBuilder: (u) => _UserActions(
                        user: u,
                        isSelf: u.id == currentUserId,
                        onEdit: () => _edit(u),
                        onPassword: () => _setPassword(u),
                        onSuspend: () => _toggleSuspend(u),
                        onDelete: () => _delete(u),
                      ),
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
}

class _RoleChip extends StatelessWidget {
  const _RoleChip({required this.role});

  final UserRole role;

  @override
  Widget build(BuildContext context) => role == UserRole.admin
      ? const StatusChip('Admin', tone: ChipTone.accent, icon: Icons.shield_outlined)
      : const StatusChip('Member');
}

/// A person's account actions. Your own account can be edited and
/// re-passworded, never suspended or deleted.
class _UserActions extends StatelessWidget {
  const _UserActions({
    required this.user,
    required this.isSelf,
    required this.onEdit,
    required this.onPassword,
    required this.onSuspend,
    required this.onDelete,
  });

  final AdminUser user;
  final bool isSelf;
  final VoidCallback onEdit;
  final VoidCallback onPassword;
  final VoidCallback onSuspend;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    return PopupMenuButton<VoidCallback>(
      tooltip: 'Manage ${user.displayName ?? user.email ?? 'member'}',
      onSelected: (action) => action(),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md, vertical: AppSpacing.xs + 2),
        decoration: BoxDecoration(
          border: Border.all(color: scheme.outline),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.manage_accounts_outlined, size: 18, color: scheme.primary),
            const SizedBox(width: AppSpacing.xs),
            Text('Manage', style: Theme.of(context).textTheme.labelLarge?.copyWith(color: scheme.primary)),
            Icon(Icons.expand_more, size: 18, color: scheme.primary),
          ],
        ),
      ),
      itemBuilder: (context) => [
        PopupMenuItem(value: onEdit, child: const _MenuRow(Icons.edit_outlined, 'Edit details')),
        PopupMenuItem(value: onPassword, child: const _MenuRow(Icons.key_outlined, 'Set a new password')),
        if (!isSelf) ...[
          PopupMenuItem(
            value: onSuspend,
            child: _MenuRow(
              user.suspended ? Icons.lock_open_outlined : Icons.block,
              user.suspended ? 'Reactivate' : 'Suspend',
            ),
          ),
          const PopupMenuDivider(),
          PopupMenuItem(
            value: onDelete,
            child: _MenuRow(Icons.delete_outline, 'Delete permanently', color: scheme.error),
          ),
        ],
      ],
    );
  }
}

class _MenuRow extends StatelessWidget {
  const _MenuRow(this.icon, this.label, {this.color});

  final IconData icon;
  final String label;
  final Color? color;

  @override
  Widget build(BuildContext context) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      Icon(icon, size: 18, color: color),
      const SizedBox(width: AppSpacing.md),
      Flexible(
        child: Text(label, overflow: TextOverflow.ellipsis, style: color == null ? null : TextStyle(color: color)),
      ),
    ],
  );
}

class _EditUserForm extends StatefulWidget {
  const _EditUserForm({required this.user, required this.onSave});

  final AdminUser user;
  final Future<void> Function(EditUserDetails action) onSave;

  @override
  State<_EditUserForm> createState() => _EditUserFormState();
}

class _EditUserFormState extends State<_EditUserForm> {
  late final TextEditingController _name = TextEditingController(text: widget.user.displayName ?? '');
  late final TextEditingController _email = TextEditingController(text: widget.user.email ?? '');
  late final TextEditingController _phone = TextEditingController(text: widget.user.phone ?? '');
  bool _saving = false;
  String? _error;

  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    _phone.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final String name = _name.text.trim();
    final String email = _email.text.trim();
    if (name.isEmpty) return setState(() => _error = 'A name is required.');
    if (!RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$').hasMatch(email)) {
      return setState(() => _error = 'That email address doesn’t look right.');
    }
    setState(() {
      _saving = true;
      _error = null;
    });
    // Only what changed is sent.
    await widget.onSave(
      EditUserDetails(
        widget.user.id,
        displayName: name == widget.user.displayName ? null : name,
        email: email == widget.user.email ? null : email,
        phone: _phone.text.trim() == (widget.user.phone ?? '') ? null : _phone.text.trim(),
      ),
    );
    if (mounted) setState(() => _saving = false);
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AdminField(label: 'Name', controller: _name),
        const SizedBox(height: AppSpacing.md),
        AdminField(
          label: 'Email',
          controller: _email,
          helper: 'Changes straight away; they sign in with the new address. No confirmation email is sent.',
        ),
        const SizedBox(height: AppSpacing.md),
        AdminField(label: 'Phone', controller: _phone, hint: 'e.g. +264 81 123 4567'),
        if (_error != null) ...[
          const SizedBox(height: AppSpacing.md),
          Text(_error!, style: TextStyle(color: Theme.of(context).colorScheme.error)),
        ],
        const SizedBox(height: AppSpacing.lg),
        Align(
          alignment: Alignment.centerRight,
          child: FilledButton(onPressed: _saving ? null : _save, child: Text(_saving ? 'Saving…' : 'Save changes')),
        ),
      ],
    );
  }
}

class _PasswordForm extends StatefulWidget {
  const _PasswordForm({required this.onSave});

  final Future<void> Function(String password) onSave;

  @override
  State<_PasswordForm> createState() => _PasswordFormState();
}

class _PasswordFormState extends State<_PasswordForm> {
  final TextEditingController _password = TextEditingController();
  final TextEditingController _confirm = TextEditingController();
  bool _show = false;
  bool _saving = false;
  String? _error;

  @override
  void dispose() {
    _password.dispose();
    _confirm.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (_password.text.length < 8) return setState(() => _error = 'Use at least 8 characters.');
    if (_password.text != _confirm.text) return setState(() => _error = 'The two passwords don’t match.');
    setState(() {
      _saving = true;
      _error = null;
    });
    await widget.onSave(_password.text);
    if (mounted) setState(() => _saving = false);
  }

  @override
  Widget build(BuildContext context) {
    final TextTheme text = Theme.of(context).textTheme;
    InputDecoration field(String label) => InputDecoration(
      labelText: label,
      isDense: true,
      suffixIcon: IconButton(
        tooltip: _show ? 'Hide password' : 'Show password',
        icon: Icon(_show ? Icons.visibility_off_outlined : Icons.visibility_outlined),
        onPressed: () => setState(() => _show = !_show),
      ),
    );
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          'They’ll be signed out on every device and sign in with this password. Tell them it in person or by phone.',
          style: text.bodyMedium,
        ),
        const SizedBox(height: AppSpacing.lg),
        TextField(controller: _password, obscureText: !_show, decoration: field('New password')),
        const SizedBox(height: AppSpacing.md),
        TextField(
          controller: _confirm,
          obscureText: !_show,
          decoration: field('Type it again'),
          onSubmitted: (_) => _save(),
        ),
        if (_error != null) ...[
          const SizedBox(height: AppSpacing.md),
          Text(_error!, style: TextStyle(color: Theme.of(context).colorScheme.error)),
        ],
        const SizedBox(height: AppSpacing.lg),
        Align(
          alignment: Alignment.centerRight,
          child: FilledButton(onPressed: _saving ? null : _save, child: Text(_saving ? 'Saving…' : 'Set password')),
        ),
      ],
    );
  }
}
