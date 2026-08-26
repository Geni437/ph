import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theming/app_radii.dart';
import '../../../../core/theming/app_spacing.dart';
import '../../domain/entities/admin_user.dart';
import '../providers/admin_users_provider.dart';

/// A tap-to-search member picker, styled to match `PremiumTextField`.
/// Replaces raw paste-the-user-id text fields (e.g. `Ministry.leaderId`)
/// with a real lookup against the admin Users directory the admin
/// console already has — an admin has no way to know a member's raw
/// UUID otherwise.
class MemberPickerField extends ConsumerWidget {
  const MemberPickerField({
    required this.label,
    required this.selectedUserId,
    required this.onChanged,
    this.selectedDisplayName,
    super.key,
  });

  final String label;
  final String? selectedUserId;

  /// A name to show for [selectedUserId] before/without a matching row
  /// in `adminUsersProvider` — e.g. the ministry's already-resolved
  /// `leaderName` from the server join, so the field shows something
  /// meaningful even while the admin Users list is still loading.
  final String? selectedDisplayName;
  final void Function(String? userId, String? displayName) onChanged;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final TextTheme textTheme = Theme.of(context).textTheme;
    final asyncUsers = ref.watch(adminUsersProvider);
    final String? userId = selectedUserId;

    final AdminUser? selected = userId == null
        ? null
        : asyncUsers.value?.where((u) => u.id == userId).firstOrNull;

    final String displayText = userId == null
        ? 'Not assigned'
        : (selected?.displayName ??
              selected?.email ??
              selectedDisplayName ??
              userId);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(label, style: textTheme.labelLarge),
        const SizedBox(height: AppSpacing.xs),
        InkWell(
          borderRadius: AppRadii.mdRadius,
          onTap: () => _openPicker(context, ref),
          child: Container(
            decoration: BoxDecoration(
              color: scheme.surfaceContainer,
              borderRadius: AppRadii.mdRadius,
              border: Border.all(color: scheme.outline),
            ),
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.lg,
              vertical: AppSpacing.md,
            ),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    displayText,
                    style: textTheme.bodyLarge?.copyWith(
                      color: userId == null ? scheme.onSurfaceVariant : null,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                if (userId != null)
                  IconButton(
                    tooltip: 'Clear',
                    icon: const Icon(Icons.close, size: 18),
                    onPressed: () => onChanged(null, null),
                    visualDensity: VisualDensity.compact,
                  ),
                Icon(Icons.search, color: scheme.onSurfaceVariant, size: 20),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Future<void> _openPicker(BuildContext context, WidgetRef ref) async {
    // Returns the tapped user, or null if the sheet is dismissed without
    // a selection — dismissal must be a no-op, not a clear (clearing is
    // the separate "X" button on the field itself).
    final AdminUser? picked = await showModalBottomSheet<AdminUser>(
      context: context,
      isScrollControlled: true,
      builder: (context) => _MemberPickerSheet(
        users: ref.read(adminUsersProvider).value ?? const [],
      ),
    );
    if (picked != null) onChanged(picked.id, picked.displayName);
  }
}

class _MemberPickerSheet extends StatefulWidget {
  const _MemberPickerSheet({required this.users});

  final List<AdminUser> users;

  @override
  State<_MemberPickerSheet> createState() => _MemberPickerSheetState();
}

class _MemberPickerSheetState extends State<_MemberPickerSheet> {
  String _query = '';

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final String query = _query.trim().toLowerCase();
    final List<AdminUser> results = query.isEmpty
        ? widget.users
        : widget.users
              .where(
                (u) =>
                    (u.displayName?.toLowerCase().contains(query) ?? false) ||
                    (u.email?.toLowerCase().contains(query) ?? false),
              )
              .toList();

    return SafeArea(
      child: Padding(
        padding: EdgeInsets.only(
          bottom: MediaQuery.of(context).viewInsets.bottom,
        ),
        child: SizedBox(
          height: MediaQuery.of(context).size.height * 0.7,
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.all(AppSpacing.lg),
                child: TextField(
                  autofocus: true,
                  decoration: const InputDecoration(
                    hintText: 'Search members by name or email',
                    prefixIcon: Icon(Icons.search),
                  ),
                  onChanged: (value) => setState(() => _query = value),
                ),
              ),
              Expanded(
                child: results.isEmpty
                    ? Center(
                        child: Text(
                          'No members found.',
                          style: TextStyle(color: scheme.onSurfaceVariant),
                        ),
                      )
                    : ListView.builder(
                        itemCount: results.length,
                        itemBuilder: (context, index) {
                          final AdminUser user = results[index];
                          return ListTile(
                            leading: CircleAvatar(
                              backgroundImage: user.avatarUrl == null
                                  ? null
                                  : NetworkImage(user.avatarUrl!),
                              child: user.avatarUrl == null
                                  ? const Icon(Icons.person_outline)
                                  : null,
                            ),
                            title: Text(user.displayName ?? 'Unnamed member'),
                            subtitle: user.email == null
                                ? null
                                : Text(user.email!),
                            onTap: () => Navigator.of(context).pop(user),
                          );
                        },
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
