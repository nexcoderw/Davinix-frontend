import 'package:flutter/material.dart';

/// A form-compatible select with the same decoration as text inputs.
class AppSelectField<T> extends StatelessWidget {
  const AppSelectField({
    required this.label,
    required this.items,
    required this.onChanged,
    this.value,
    this.icon = Icons.unfold_more_rounded,
    this.validator,
    super.key,
  });
  final String label;
  final T? value;
  final List<DropdownMenuItem<T>> items;
  final ValueChanged<T?>? onChanged;
  final IconData icon;
  final FormFieldValidator<T>? validator;

  @override
  Widget build(BuildContext context) => DropdownButtonFormField<T>(
    style: Theme.of(
      context,
    ).textTheme.bodyLarge?.copyWith(fontFamily: 'Outfit'),
    initialValue: value,
    items: items,
    isExpanded: true,
    onChanged: onChanged,
    validator: validator,
    decoration: InputDecoration(labelText: label, prefixIcon: Icon(icon)),
  );
}
