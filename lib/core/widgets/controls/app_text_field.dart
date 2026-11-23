import 'package:flutter/material.dart';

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
    this.onFieldSubmitted,
    this.icon = Icons.edit_outlined,
    this.minLines,
    this.maxLines = 1,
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
  final ValueChanged<String>? onFieldSubmitted;
  final IconData icon;
  final int? minLines;
  final int? maxLines;

  @override
  State<AppTextField> createState() => _AppTextFieldState();
}

class _AppTextFieldState extends State<AppTextField> {
  late bool _obscured = widget.obscureText;

  @override
  Widget build(BuildContext context) => TextFormField(
    style: Theme.of(
      context,
    ).textTheme.bodyLarge?.copyWith(fontFamily: 'Outfit'),
    controller: widget.controller,
    minLines: widget.obscureText ? 1 : widget.minLines,
    maxLines: widget.obscureText ? 1 : widget.maxLines,
    obscureText: _obscured,
    validator: widget.validator,
    keyboardType: widget.keyboardType,
    textInputAction: widget.textInputAction,
    autofillHints: widget.autofillHints,
    onFieldSubmitted: widget.onFieldSubmitted,
    autocorrect: !widget.obscureText,
    enableSuggestions: !widget.obscureText,
    decoration: InputDecoration(
      labelText: widget.label,
      prefixIcon: Icon(widget.obscureText ? Icons.lock_outline : widget.icon),
      hintText: widget.hint,
      suffixIcon: widget.obscureText
          ? IconButton(
              tooltip: _obscured ? 'Show password' : 'Hide password',
              onPressed: () => setState(() => _obscured = !_obscured),
              icon: Icon(
                _obscured
                    ? Icons.visibility_outlined
                    : Icons.visibility_off_outlined,
              ),
            )
          : null,
    ),
  );
}
