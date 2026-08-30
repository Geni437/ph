import 'dart:io' show Platform;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/error/failure.dart';
import '../../../../core/theming/app_spacing.dart';
import '../../../../core/widgets/premium_button.dart';
import '../../../../core/widgets/premium_text_field.dart';
import '../providers/forgot_password_view_model_provider.dart';
import '../utils/auth_validators.dart';
import '../widgets/auth_error_banner.dart';
import '../widgets/auth_scaffold.dart';

class ForgotPasswordScreen extends ConsumerStatefulWidget {
  const ForgotPasswordScreen({super.key});

  @override
  ConsumerState<ForgotPasswordScreen> createState() =>
      _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends ConsumerState<ForgotPasswordScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  String? _emailError;
  bool _submitted = false;

  @override
  void dispose() {
    _emailController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    setState(() => _emailError = AuthValidators.email(_emailController.text));
    if (!_formKey.currentState!.validate()) return;

    await ref
        .read(forgotPasswordViewModelProvider.notifier)
        .sendResetEmail(email: _emailController.text.trim());

    if (!mounted) return;
    if (!ref.read(forgotPasswordViewModelProvider).hasError) {
      setState(() => _submitted = true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final AsyncValue<void> state = ref.watch(forgotPasswordViewModelProvider);
    final bool sent = _submitted;

    return AuthScaffold(
      title: 'Reset Password',
      child: sent
          ? _SentConfirmation(email: _emailController.text.trim())
          : Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    "We'll email you a link to reset your password.",
                    style: Theme.of(context).textTheme.bodyLarge,
                  ),
                  const SizedBox(height: AppSpacing.xxl),
                  PremiumTextField(
                    label: 'Email',
                    hint: 'you@example.com',
                    controller: _emailController,
                    keyboardType: TextInputType.emailAddress,
                    textInputAction: TextInputAction.done,
                    prefixIcon: Icons.mail_outline,
                    autofillHints: const [AutofillHints.email],
                    errorText: _emailError,
                    validator: AuthValidators.email,
                  ),
                  const SizedBox(height: AppSpacing.xl),
                  PremiumButton(
                    label: 'Send Reset Link',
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

class _SentConfirmation extends ConsumerStatefulWidget {
  const _SentConfirmation({required this.email});

  final String email;

  @override
  ConsumerState<_SentConfirmation> createState() => _SentConfirmationState();
}

class _SentConfirmationState extends ConsumerState<_SentConfirmation> {
  final _linkController = TextEditingController();

  @override
  void dispose() {
    _linkController.dispose();
    super.dispose();
  }

  Future<void> _submitLink() async {
    final ok = await ref
        .read(forgotPasswordViewModelProvider.notifier)
        .submitResetLink(_linkController.text);
    if (!mounted || !ok) return;
    // Matches the path both AdminRoutes.resetPassword and
    // AppRoutes.resetPassword register on their own routers.
    context.go('/reset-password');
  }

  @override
  Widget build(BuildContext context) {
    final AsyncValue<void> state = ref.watch(forgotPasswordViewModelProvider);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          'Check your email',
          style: Theme.of(context).textTheme.headlineSmall,
        ),
        const SizedBox(height: AppSpacing.sm),
        Text(
          'If an account exists for ${widget.email}, a reset link is on '
          'its way.',
          style: Theme.of(context).textTheme.bodyLarge,
        ),
        if (Platform.isWindows) ...[
          const SizedBox(height: AppSpacing.xxl),
          Text(
            "Desktop apps can't catch the reset link automatically. Open "
            'the email on this PC, copy the full link, and paste it below.',
            style: Theme.of(context).textTheme.bodyMedium,
          ),
          const SizedBox(height: AppSpacing.lg),
          PremiumTextField(
            label: 'Reset link',
            hint: 'kingdomplatform://reset-callback#...',
            controller: _linkController,
            textInputAction: TextInputAction.done,
            prefixIcon: Icons.link,
          ),
          const SizedBox(height: AppSpacing.lg),
          PremiumButton(
            label: 'Continue',
            isLoading: state.isLoading,
            onPressed: _submitLink,
          ),
          AuthErrorBanner(failure: state.error as Failure?),
        ],
      ],
    );
  }
}
