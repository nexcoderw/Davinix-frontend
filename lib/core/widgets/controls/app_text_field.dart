import 'package:danivix/core/widgets/icons/app_icon.dart';
import 'package:flutter/material.dart';
import '../../../app/theme/app_theme.dart';

class AppTextField extends StatefulWidget {
  const AppTextField({
    required this.controller,
    required this.label,
    this.hint,
    this.keyboardType,
    this.textInputAction,
    this.autofillHints,
    this.obscureText = false,
    this.validator,
    this.onChanged,
    this.onFieldSubmitted,
    this.icon = AppIcons.editOutlined,
    this.suffixIcon,
    this.suffixTooltip,
    this.onSuffixPressed,
    this.focusNode,
    this.minLines,
    this.maxLines = 1,
    this.enabled = true,
    this.readOnly = false,
    this.maxLength,
    super.key,
  });
  final TextEditingController controller;
  final String label;
  final String? hint;
  final TextInputType? keyboardType;
  final TextInputAction? textInputAction;
  final Iterable<String>? autofillHints;
  final bool obscureText;
  final String? Function(String?)? validator;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onFieldSubmitted;
  final AppIconData icon;
  final AppIconData? suffixIcon;
  final String? suffixTooltip;
  final VoidCallback? onSuffixPressed;
  final FocusNode? focusNode;
  final int? minLines;
  final int? maxLines;
  final bool enabled;
  final bool readOnly;
  final int? maxLength;

  @override
  State<AppTextField> createState() => _AppTextFieldState();
}

class _AppTextFieldState extends State<AppTextField> {
  late bool _obscured = widget.obscureText;

  @override
  Widget build(BuildContext context) => TextFormField(
    enabled: widget.enabled,
    readOnly: widget.readOnly,
    maxLength: widget.maxLength,
    style: Theme.of(
      context,
    ).textTheme.bodyLarge?.copyWith(fontFamily: 'Outfit'),
    controller: widget.controller,
    focusNode: widget.focusNode,
    minLines: widget.obscureText ? 1 : widget.minLines,
    maxLines: widget.obscureText ? 1 : widget.maxLines,
    obscureText: _obscured,
    validator: widget.validator,
    keyboardType: widget.keyboardType,
    textInputAction: widget.textInputAction,
    autofillHints: widget.autofillHints,
    onChanged: widget.onChanged,
    onFieldSubmitted: widget.onFieldSubmitted,
    autocorrect: !widget.obscureText,
    enableSuggestions: !widget.obscureText,
    decoration: InputDecoration(
      labelText: widget.label,
      constraints: const BoxConstraints(minHeight: AppSizes.inputHeight),
      contentPadding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.md,
        vertical: AppSpacing.sm,
      ),
      prefixIcon: Center(
        widthFactor: 1,
        heightFactor: 1,
        child: AppIcon(
          widget.obscureText ? AppIcons.lockOutline : widget.icon,
          size: AppSizes.inputIcon,
        ),
      ),
      hintText: widget.hint,
      suffixIcon: widget.obscureText
          ? IconButton(
              iconSize: AppSizes.inputIcon,
              tooltip: _obscured ? 'Show password' : 'Hide password',
              onPressed: widget.enabled
                  ? () => setState(() => _obscured = !_obscured)
                  : null,
              icon: AppIcon(
                _obscured
                    ? AppIcons.visibilityOutlined
                    : AppIcons.visibilityOffOutlined,
                size: AppSizes.inputIcon,
              ),
            )
          : widget.suffixIcon == null
          ? null
          : IconButton(
              iconSize: AppSizes.inputIcon,
              tooltip: widget.suffixTooltip,
              onPressed: widget.enabled ? widget.onSuffixPressed : null,
              icon: AppIcon(widget.suffixIcon!, size: AppSizes.inputIcon),
            ),
    ),
  );
}
