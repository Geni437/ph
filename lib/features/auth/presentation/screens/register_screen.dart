import 'dart:async';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';

import '../../../../core/error/failure.dart';
import '../../../../core/theming/app_spacing.dart';
import '../../../../core/widgets/avatar_picker.dart';
import '../../../../core/widgets/premium_button.dart';
import '../../../../core/widgets/premium_text_field.dart';
import '../providers/register_view_model_provider.dart';
import '../utils/auth_validators.dart';
import '../widgets/auth_error_banner.dart';
import '../widgets/auth_scaffold.dart';

class RegisterScreen extends ConsumerStatefulWidget {
  const RegisterScreen({super.key});

  @override
  ConsumerState<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends ConsumerState<RegisterScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmController = TextEditingController();
  String? _nameError;
  String? _emailError;
  String? _passwordError;
  String? _confirmError;
  XFile? _avatarFile;
  Uint8List? _avatarPreviewBytes;

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _confirmController.dispose();
    super.dispose();
  }

  Future<void> _onAvatarPicked(XFile file) async {
    final Uint8List bytes = await file.readAsBytes();
    if (!mounted) return;
    setState(() {
      _avatarFile = file;
      _avatarPreviewBytes = bytes;
    });
  }

  void _submit() {
    setState(() {
      _nameError = AuthValidators.displayName(_nameController.text);
      _emailError = AuthValidators.email(_emailController.text);
      _passwordError = AuthValidators.password(_passwordController.text);
      _confirmError = AuthValidators.confirmPassword(
        _confirmController.text,
        _passwordController.text,
      );
    });
    if (!_formKey.currentState!.validate()) return;

    unawaited(
      ref
          .read(registerViewModelProvider.notifier)
          .signUp(
            email: _emailController.text.trim(),
            password: _passwordController.text,
            displayName: _nameController.text.trim(),
            avatarFile: _avatarFile,
          ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final AsyncValue<void> state = ref.watch(registerViewModelProvider);

    return AuthScaffold(
      title: 'Create an account',
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'Join the community',
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            const SizedBox(height: AppSpacing.xl),
            Center(
              child: AvatarPicker(
                localImageBytes: _avatarPreviewBytes,
                onPicked: _onAvatarPicked,
              ),
            ),
            const SizedBox(height: AppSpacing.xl),
            PremiumTextField(
              label: 'Full name',
              controller: _nameController,
              textInputAction: TextInputAction.next,
              prefixIcon: Icons.person_outline,
              autofillHints: const [AutofillHints.name],
              errorText: _nameError,
              validator: AuthValidators.displayName,
            ),
            const SizedBox(height: AppSpacing.lg),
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
              textInputAction: TextInputAction.next,
              prefixIcon: Icons.lock_outline,
              autofillHints: const [AutofillHints.newPassword],
              errorText: _passwordError,
              validator: AuthValidators.password,
            ),
            const SizedBox(height: AppSpacing.lg),
            PremiumTextField(
              label: 'Confirm password',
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
              label: 'Create account',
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
