import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/error/failure.dart';
import '../../../../core/theming/app_spacing.dart';
import '../../../../core/widgets/premium_button.dart';
import '../../../../core/widgets/premium_text_field.dart';
import '../providers/reset_password_view_model_provider.dart';
import '../utils/auth_validators.dart';
import '../widgets/auth_error_banner.dart';
import '../widgets/auth_scaffold.dart';

/// Deep-link landing screen. Assumes `kingdomplatform://reset-callback` has
/// already exchanged the recovery token for a temporary session (Supabase's
/// SDK does this automatically) — this screen's only job is collecting the
/// new password and calling [ResetPasswordViewModel.completeReset].
class ResetPasswordScreen extends ConsumerStatefulWidget {
  const ResetPasswordScreen({super.key});

  @override
  ConsumerState<ResetPasswordScreen> createState() =>
      _ResetPasswordScreenState();
}

class _ResetPasswordScreenState extends ConsumerState<ResetPasswordScreen> {
  final _formKey = GlobalKey<FormState>();
  final _passwordController = TextEditingController();
  final _confirmController = TextEditingController();
  String? _passwordError;
  String? _confirmError;

  @override
  void dispose() {
    _passwordController.dispose();
    _confirmController.dispose();
    super.dispose();
  }

  void _submit() {
    setState(() {
      _passwordError = AuthValidators.password(_passwordController.text);
      _confirmError = AuthValidators.confirmPassword(
        _confirmController.text,
        _passwordController.text,
      );
    });
    if (!_formKey.currentState!.validate()) return;

    unawaited(
      ref
          .read(resetPasswordViewModelProvider.notifier)
          .completeReset(newPassword: _passwordController.text),
    );
  }

  @override
  Widget build(BuildContext context) {
    final AsyncValue<void> state = ref.watch(resetPasswordViewModelProvider);

    return AuthScaffold(
      title: 'Set New Password',
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('Choose a new password', style: Theme.of(context).textTheme.headlineSmall),
            const SizedBox(height: AppSpacing.xxl),
            PremiumTextField(
              label: 'New password',
              controller: _passwordController,
              obscureText: true,
              showObscureToggle: true,
              textInputAction: TextInputAction.next,
              prefixIcon: Icons.lock_outline,
              autofillHints: const [AutofillHints.newPassword],
              errorText: _passwordError,
              validator: AuthValidators.password,
            ),
            const SizedBox(height: AppSpacing.lg),
            PremiumTextField(
              label: 'Confirm new password',
              controller: _confirmController,
              obscureText: true,
              showObscureToggle: true,
              textInputAction: TextInputAction.done,
              prefixIcon: Icons.lock_outline,
              errorText: _confirmError,
              validator: (value) => AuthValidators.confirmPassword(
                value,
                _passwordController.text,
              ),
            ),
            const SizedBox(height: AppSpacing.xl),
            PremiumButton(
              label: 'Update Password',
              isLoading: state.isLoading,
              onPressed: _submit,
            ),
            AuthErrorBanner(failure: state.error as Failure?),
          ],
        ),
      ),
    );
  }
}
