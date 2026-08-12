import 'package:flutter/material.dart';

import '../theming/app_radii.dart';
import '../theming/app_spacing.dart';

/// The base reusable text input. Wraps `TextFormField` (not raw
/// `TextField`) so [validator] integrates with a screen's `Form`. Label is
/// rendered above the field rather than as a floating Material label,
/// consistent with the rest of the design system driving typography off
/// `Theme.of(context).textTheme` directly.
class PremiumTextField extends StatefulWidget {
  const PremiumTextField({
    required this.label,
    this.hint,
    this.controller,
    this.onChanged,
    this.obscureText = false,
    this.showObscureToggle = false,
    this.errorText,
    this.prefixIcon,
    this.keyboardType,
    this.textInputAction,
    this.validator,
    this.enabled = true,
    this.autofillHints,
    this.maxLines = 1,
    super.key,
  });

  final String label;
  final String? hint;
  final TextEditingController? controller;
  final ValueChanged<String>? onChanged;
  final bool obscureText;
  final bool showObscureToggle;
  final String? errorText;
  final IconData? prefixIcon;
  final TextInputType? keyboardType;
  final TextInputAction? textInputAction;
  final String? Function(String?)? validator;
  final bool enabled;
  final Iterable<String>? autofillHints;
  final int maxLines;

  @override
  State<PremiumTextField> createState() => _PremiumTextFieldState();
}

class _PremiumTextFieldState extends State<PremiumTextField> {
  late bool _obscured = widget.obscureText;
  final FocusNode _focusNode = FocusNode();
  bool _focused = false;

  @override
  void initState() {
    super.initState();
    _focusNode.addListener(_handleFocusChange);
  }

  void _handleFocusChange() {
    setState(() => _focused = _focusNode.hasFocus);
  }

  @override
  void dispose() {
    _focusNode
      ..removeListener(_handleFocusChange)
      ..dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final TextTheme textTheme = Theme.of(context).textTheme;
    final bool hasError = widget.errorText != null;

    final Color borderColor = hasError
        ? scheme.error
        : _focused
            ? scheme.primary
            : scheme.outline;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(widget.label, style: textTheme.labelLarge),
        const SizedBox(height: AppSpacing.xs),
        AnimatedContainer(
          duration: const Duration(milliseconds: 150),
          decoration: BoxDecoration(
            color: scheme.surfaceContainer,
            borderRadius: AppRadii.mdRadius,
            border: Border.all(color: borderColor, width: _focused ? 2 : 1),
          ),
          child: TextFormField(
            controller: widget.controller,
            focusNode: _focusNode,
            onChanged: widget.onChanged,
            obscureText: _obscured,
            keyboardType: widget.keyboardType,
            textInputAction: widget.textInputAction,
            validator: widget.validator,
            enabled: widget.enabled,
            autofillHints: widget.autofillHints,
            maxLines: widget.maxLines,
            style: textTheme.bodyLarge,
            decoration: InputDecoration(
              hintText: widget.hint,
              hintStyle: textTheme.bodyLarge?.copyWith(
                color: scheme.onSurfaceVariant,
              ),
              prefixIcon: widget.prefixIcon == null
                  ? null
                  : Icon(
                      widget.prefixIcon,
                      color: scheme.onSurfaceVariant,
                      size: 20,
                    ),
              suffixIcon: widget.showObscureToggle
                  ? IconButton(
                      icon: Icon(
                        _obscured ? Icons.visibility : Icons.visibility_off,
                        color: scheme.onSurfaceVariant,
                        size: 20,
                      ),
                      onPressed: () => setState(() => _obscured = !_obscured),
                    )
                  : null,
              // Border is drawn by the AnimatedContainer above, not by
              // Material's own InputDecoration borders.
              border: InputBorder.none,
              errorBorder: InputBorder.none,
              focusedBorder: InputBorder.none,
              enabledBorder: InputBorder.none,
              disabledBorder: InputBorder.none,
              focusedErrorBorder: InputBorder.none,
              // `TextFormField` injects the validator's returned message
              // into this decoration's `errorText` internally regardless
              // of what's passed here (see Flutter's `TextFormField`
              // builder). This widget renders its own error text below
              // instead, so Flutter's built-in one must be made invisible
              // rather than omitted, or the message renders twice.
              errorStyle: const TextStyle(height: 0, fontSize: 0),
              contentPadding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.lg,
                vertical: AppSpacing.md,
              ),
            ),
          ),
        ),
        if (hasError) ...[
          const SizedBox(height: AppSpacing.xs),
          Text(
            widget.errorText!,
            style: textTheme.bodySmall?.copyWith(color: scheme.error),
          ),
        ],
      ],
    );
  }
}
