import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/error/failure_message.dart';
import '../../../../core/error/result.dart';
import '../../../../core/theming/app_radii.dart';
import '../../../../core/theming/app_spacing.dart';
import '../../../../core/widgets/option_card.dart';
import '../../../../core/widgets/premium_button.dart';
import '../../../live_church/presentation/providers/live_service_providers.dart';
import '../../data/repositories/prayer_repository_impl.dart';

/// "Ask for prayer": the request, whether to show the member's name, and
/// whether to share it on the wall. Returns true once a request was sent,
/// however the sheet is closed afterwards (Done, a swipe or a tap outside).
Future<bool> showAskForPrayerSheet(BuildContext context) async {
  final _Sent sent = _Sent();
  await showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    // Over the whole app (not inside the Home tab under the tab bar), so it
    // sits directly on the keyboard when typing.
    useRootNavigator: true,
    backgroundColor: Colors.transparent,
    builder: (context) => _AskSheet(sent: sent),
  );
  return sent.value;
}

class _Sent {
  bool value = false;
}

class _AskSheet extends ConsumerStatefulWidget {
  const _AskSheet({required this.sent});

  final _Sent sent;

  @override
  ConsumerState<_AskSheet> createState() => _AskSheetState();
}

class _AskSheetState extends ConsumerState<_AskSheet> {
  final TextEditingController _text = TextEditingController();
  bool _anonymous = false;
  bool _wall = false;
  bool _sending = false;
  bool _sent = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _text.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  Future<void> _send() async {
    final String? userId = ref.read(signedInUserIdProvider);
    if (userId == null || _text.text.trim().isEmpty || _sending) return;
    setState(() {
      _sending = true;
      _error = null;
    });
    final result = await ref
        .read(prayerRepositoryProvider)
        .ask(userId: userId, message: _text.text, isAnonymous: _anonymous, shareOnWall: _wall);
    if (!mounted) return;
    setState(() {
      _sending = false;
      _sent = result.isSuccess;
      widget.sent.value = widget.sent.value || result.isSuccess;
      _error = result.failureOrNull == null ? null : failureMessage(result.failureOrNull!);
    });
  }

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: Container(
        margin: const EdgeInsets.all(AppSpacing.sm),
        decoration: BoxDecoration(
          color: scheme.surface,
          borderRadius: AppRadii.xlRadius,
          border: Border.all(color: scheme.outlineVariant),
        ),
        // The fields scroll; the button stays pinned at the bottom, right
        // above the keyboard, so what you type and Send are both in view.
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Center(
              child: Container(
                width: 40,
                height: 5,
                margin: const EdgeInsets.only(top: AppSpacing.sm, bottom: AppSpacing.md),
                decoration: BoxDecoration(color: scheme.outlineVariant, borderRadius: AppRadii.pillRadius),
              ),
            ),
            Flexible(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xl),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: _sent ? _success(context) : _form(context),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(AppSpacing.xl, AppSpacing.md, AppSpacing.xl, AppSpacing.lg),
              child: _sent
                  ? PremiumButton(label: 'Done', onPressed: () => Navigator.of(context).pop())
                  : PremiumButton(
                      label: 'Send request',
                      isLoading: _sending,
                      onPressed: _text.text.trim().isEmpty ? null : _send,
                    ),
            ),
          ],
        ),
      ),
    );
  }

  List<Widget> _success(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final TextTheme text = Theme.of(context).textTheme;
    return [
      const SizedBox(height: AppSpacing.md),
      Icon(Icons.volunteer_activism, size: 44, color: scheme.primary),
      const SizedBox(height: AppSpacing.md),
      Text("We're praying with you", textAlign: TextAlign.center, style: text.headlineSmall),
      const SizedBox(height: AppSpacing.sm),
      Text(
        "You'll find it under My requests.",
        textAlign: TextAlign.center,
        style: text.bodyMedium?.copyWith(color: scheme.onSurfaceVariant),
      ),
    ];
  }

  List<Widget> _form(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final TextTheme text = Theme.of(context).textTheme;
    Widget choice(String label, {required bool selected, required VoidCallback onTap, IconData? icon}) => Expanded(
      child: OptionCard(
        selected: selected,
        onTap: onTap,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 40),
          child: Row(
            children: [
              if (icon != null) ...[
                Icon(icon, size: 18, color: selected ? scheme.primary : scheme.onSurfaceVariant),
                const SizedBox(width: AppSpacing.sm),
              ],
              Expanded(
                child: Text(label, style: text.labelLarge?.copyWith(fontWeight: FontWeight.w600)),
              ),
            ],
          ),
        ),
      ),
    );
    return [
      Text('How can we pray for you?', style: text.headlineSmall),
      const SizedBox(height: AppSpacing.lg),
      TextField(
        controller: _text,
        // Grows with the text (3 to 6 lines), then scrolls inside itself.
        maxLines: 6,
        minLines: 3,
        maxLength: maxPrayerLength,
        textCapitalization: TextCapitalization.sentences,
        decoration: const InputDecoration(hintText: "Share what's on your heart"),
      ),
      const SizedBox(height: AppSpacing.md),
      Text('Your name', style: text.labelLarge?.copyWith(color: scheme.onSurfaceVariant)),
      const SizedBox(height: AppSpacing.sm),
      IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            choice(
              'Show my name',
              icon: Icons.person_outline,
              selected: !_anonymous,
              onTap: () => setState(() => _anonymous = false),
            ),
            const SizedBox(width: AppSpacing.sm),
            choice(
              'Anonymous',
              icon: Icons.visibility_off_outlined,
              selected: _anonymous,
              onTap: () => setState(() => _anonymous = true),
            ),
          ],
        ),
      ),
      if (_anonymous)
        Padding(
          padding: const EdgeInsets.only(top: AppSpacing.sm),
          child: Text(
            'Hidden from other members; only the pastors see your name',
            style: text.bodySmall?.copyWith(color: scheme.onSurfaceVariant),
          ),
        ),
      const SizedBox(height: AppSpacing.lg),
      Text('Who sees it', style: text.labelLarge?.copyWith(color: scheme.onSurfaceVariant)),
      const SizedBox(height: AppSpacing.sm),
      IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            choice(
              'Pastors only',
              icon: Icons.lock_outline,
              selected: !_wall,
              onTap: () => setState(() => _wall = false),
            ),
            const SizedBox(width: AppSpacing.sm),
            choice(
              'Also share on the prayer wall',
              icon: Icons.groups_outlined,
              selected: _wall,
              onTap: () => setState(() => _wall = true),
            ),
          ],
        ),
      ),
      if (_error != null)
        Padding(
          padding: const EdgeInsets.only(top: AppSpacing.md),
          child: Text(_error!, style: text.bodySmall?.copyWith(color: scheme.error)),
        ),
    ];
  }
}
