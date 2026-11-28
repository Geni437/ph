import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/error/failure.dart';
import '../../../../core/error/failure_message.dart';
import '../../../../core/theming/app_spacing.dart';
import '../../../../core/widgets/admin_confirm_dialog.dart';
import '../../../../core/widgets/max_width_center.dart';
import '../../../../core/widgets/premium_app_bar.dart';
import '../../../../core/widgets/premium_card.dart';
import '../../../auth/presentation/providers/current_user_id_provider.dart';
import '../../../profile/domain/entities/profile.dart';
import '../../domain/entities/admin_user.dart';
import '../providers/admin_password_reset_view_model.dart';
import '../providers/admin_users_provider.dart';
import '../providers/user_role_view_model.dart';

/// Every member, backed by the `admin-list-users` Edge Function (the
/// only way to see `email`/`createdAt`/`lastSignInAt`, which live in
/// `auth.users` and are invisible to a normal RLS-scoped query). Role
/// changes write straight to `profiles` — no separate authoring form,
/// since a user's only admin-editable field here is their role.
class UsersAdminScreen extends ConsumerWidget {
  const UsersAdminScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final asyncUsers = ref.watch(adminUsersProvider);

    return Scaffold(
      appBar: const PremiumAppBar(title: 'Users'),
      body: asyncUsers.when(
        data: (users) {
          if (users.isEmpty) {
            return const _EmptyState(message: 'No members yet.');
          }
          return MaxWidthCenter(
            child: ListView.separated(
              padding: const EdgeInsets.all(AppSpacing.lg),
              itemCount: users.length,
              separatorBuilder: (context, index) =>
                  const SizedBox(height: AppSpacing.sm),
              itemBuilder: (context, index) => _UserTile(user: users[index]),
            ),
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, stackTrace) => _EmptyState(
          message: "Couldn't load users.",
          onRetry: () => ref.invalidate(adminUsersProvider),
        ),
      ),
    );
  }
}

class _UserTile extends ConsumerWidget {
  const _UserTile({required this.user});

  final AdminUser user;

  Future<void> _confirmRoleChange(
    BuildContext context,
    WidgetRef ref,
    UserRole newRole,
  ) async {
    final String name = user.displayName ?? user.email ?? 'this member';
    final bool confirmed = await showAdminConfirmDialog(
      context,
      title: newRole == UserRole.admin ? 'Grant admin access?' : 'Remove admin access?',
      message: newRole == UserRole.admin
          ? '$name will be able to manage every part of this app.'
          : '$name will lose access to the admin app.',
      isDestructive: newRole == UserRole.member,
    );
    if (confirmed) {
      await ref.read(userRoleViewModelProvider(user.id).notifier).updateRole(newRole);
    }
  }

  Future<void> _confirmResetPassword(BuildContext context, WidgetRef ref) async {
    final String? email = user.email;
    if (email == null) return;
    final String name = user.displayName ?? email;
    final bool confirmed = await showAdminConfirmDialog(
      context,
      title: 'Send password reset email?',
      message: '$name will get an email with a link to set a new password.',
    );
    if (!confirmed) return;
    await ref
        .read(adminPasswordResetViewModelProvider(user.id).notifier)
        .sendResetEmail(email);
    if (!context.mounted) return;
    final state = ref.read(adminPasswordResetViewModelProvider(user.id));
    if (!state.hasError) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Reset email sent to $email.')),
      );
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final TextTheme textTheme = Theme.of(context).textTheme;
    final bool isUpdating = ref.watch(
      userRoleViewModelProvider(user.id).select((state) => state.isLoading),
    );
    // A failed role change (most likely an RLS rejection) otherwise
    // fails silently — the spinner just disappears and the row reverts
    // to its old role with no explanation, which reads as "nothing
    // happened" rather than a real, surfaced error.
    ref.listen(userRoleViewModelProvider(user.id), (previous, next) {
      final Object? error = next.error;
      if (error is Failure) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(failureMessage(error))),
        );
      }
    });
    final bool isResettingPassword = ref.watch(
      adminPasswordResetViewModelProvider(user.id).select((state) => state.isLoading),
    );
    ref.listen(adminPasswordResetViewModelProvider(user.id), (previous, next) {
      final Object? error = next.error;
      if (error is Failure) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(failureMessage(error))),
        );
      }
    });
    // An admin can't demote themselves here — losing admin access
    // mid-session would lock them out of the app with no way back in
    // short of another admin (or direct database access) restoring it.
    final bool isSelf = user.id == ref.watch(currentUserIdProvider);

    return PremiumCard(
      child: Row(
        children: [
          CircleAvatar(
            backgroundColor: scheme.primaryContainer,
            backgroundImage: user.avatarUrl == null
                ? null
                : NetworkImage(user.avatarUrl!),
            child: user.avatarUrl == null
                ? Text(_initial(user))
                : null,
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  user.displayName ?? 'Member',
                  style: textTheme.titleSmall,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                if (user.email != null) ...[
                  const SizedBox(height: AppSpacing.xs),
                  Text(
                    user.email!,
                    style: textTheme.bodySmall?.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
                const SizedBox(height: AppSpacing.xs),
                Text(
                  'Joined ${_formatDate(user.createdAt)}'
                  '${user.lastSignInAt == null ? '' : ' · Last active ${_formatDate(user.lastSignInAt!)}'}',
                  style: textTheme.labelSmall?.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: AppSpacing.sm),
          if (isUpdating)
            const SizedBox(
              width: 20,
              height: 20,
              child: CircularProgressIndicator(strokeWidth: 2),
            )
          else if (isSelf)
            Tooltip(
              message: "You can't change your own role.",
              child: Text(
                user.role == UserRole.admin ? 'Admin' : 'Member',
                style: textTheme.labelLarge?.copyWith(
                  color: scheme.onSurfaceVariant,
                ),
              ),
            )
          else
            PopupMenuButton<UserRole>(
              initialValue: user.role,
              onSelected: (role) => _confirmRoleChange(context, ref, role),
              itemBuilder: (context) => const [
                PopupMenuItem(value: UserRole.member, child: Text('Member')),
                PopupMenuItem(value: UserRole.admin, child: Text('Admin')),
              ],
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    user.role == UserRole.admin ? 'Admin' : 'Member',
                    style: textTheme.labelLarge?.copyWith(color: scheme.primary),
                  ),
                  const Icon(Icons.arrow_drop_down),
                ],
              ),
            ),
          if (user.email != null) ...[
            const SizedBox(width: AppSpacing.xs),
            if (isResettingPassword)
              const SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(strokeWidth: 2),
              )
            else
              IconButton(
                tooltip: 'Send password reset email',
                icon: const Icon(Icons.lock_reset_outlined),
                onPressed: () => _confirmResetPassword(context, ref),
              ),
          ],
        ],
      ),
    );
  }

  String _initial(AdminUser user) {
    final String? source = user.displayName ?? user.email;
    if (source == null || source.isEmpty) return '?';
    return source[0].toUpperCase();
  }
}

/// Hand-rolled, same convention as `giving`'s `formatGiftDate` — this
/// codebase doesn't depend on `intl`.
String _formatDate(DateTime date) {
  const months = [
    'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
    'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
  ];
  return '${months[date.month - 1]} ${date.day}, ${date.year}';
}

class _EmptyState extends StatelessWidget {
  const _EmptyState({required this.message, this.onRetry});

  final String message;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.xxl),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              message,
              textAlign: TextAlign.center,
              style: Theme.of(
                context,
              ).textTheme.bodyMedium?.copyWith(color: scheme.onSurfaceVariant),
            ),
            if (onRetry != null) ...[
              const SizedBox(height: AppSpacing.sm),
              TextButton(onPressed: onRetry, child: const Text('Retry')),
            ],
          ],
        ),
      ),
    );
  }
}
