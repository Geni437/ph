import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/error/failure.dart';
import '../../../../core/routing/app_routes.dart';
import '../../../../core/theming/app_spacing.dart';
import '../../../../core/widgets/premium_button.dart';
import '../../../../core/widgets/premium_text_field.dart';
import '../providers/login_view_model_provider.dart';
import '../utils/auth_validators.dart';
import '../widgets/auth_error_banner.dart';
import '../widgets/auth_scaffold.dart';

class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({super.key});

  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  String? _emailError;
  String? _passwordError;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  void _submit() {
    setState(() {
      _emailError = AuthValidators.email(_emailController.text);
      _passwordError = AuthValidators.password(_passwordController.text);
    });
    if (!_formKey.currentState!.validate()) return;

    unawaited(
      ref.read(loginViewModelProvider.notifier).signIn(
        email: _emailController.text.trim(),
        password: _passwordController.text,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final AsyncValue<void> state = ref.watch(loginViewModelProvider);

    return AuthScaffold(
      title: 'Sign In',
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('Welcome back', style: Theme.of(context).textTheme.headlineSmall),
            const SizedBox(height: AppSpacing.xxl),
            PremiumTextField(
              label: 'Email',
              hint: 'you@example.com',
              controller: _emailController,
              keyboardType: TextInputType.emailAddress,
              textInputAction: TextInputAction.next,
              prefixIcon: Icons.mail_outline,
              autofillHints: const [AutofillHints.email],
              errorText: _emailError,
              validator: AuthValidators.email,
            ),
            const SizedBox(height: AppSpacing.lg),
            PremiumTextField(
              label: 'Password',
              controller: _passwordController,
              obscureText: true,
              showObscureToggle: true,
              textInputAction: TextInputAction.done,
              prefixIcon: Icons.lock_outline,
              autofillHints: const [AutofillHints.password],
              errorText: _passwordError,
              validator: AuthValidators.password,
            ),
            Align(
              alignment: Alignment.centerRight,
              child: TextButton(
                onPressed: () => context.push(AppRoutes.forgotPassword),
                child: const Text('Forgot password?'),
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            PremiumButton(
              label: 'Sign In',
              isLoading: state.isLoading,
              onPressed: _submit,
            ),
            AuthErrorBanner(failure: state.error as Failure?),
            const SizedBox(height: AppSpacing.lg),
            Center(
              child: TextButton(
                onPressed: () => context.push(AppRoutes.register),
                child: const Text("Don't have an account? Register"),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
