import 'package:danivix/core/widgets/icons/app_icon.dart';
import 'package:flutter/material.dart';
import '../../../app/theme/app_theme.dart';

/// A form-compatible select with the same decoration as text inputs.
class AppSelectField<T> extends StatelessWidget {
  const AppSelectField({
    required this.label,
    required this.items,
    required this.onChanged,
    this.value,
    this.icon = AppIcons.unfoldMoreRounded,
    this.validator,
    super.key,
  });
  final String label;
  final T? value;
  final List<DropdownMenuItem<T>> items;
  final ValueChanged<T?>? onChanged;
  final AppIconData icon;
  final FormFieldValidator<T>? validator;

  @override
  Widget build(BuildContext context) => DropdownButtonFormField<T>(
    style: Theme.of(
      context,
    ).textTheme.bodyLarge?.copyWith(fontFamily: 'Outfit'),
    initialValue: value,
    icon: const AppIcon(AppIcons.unfoldMoreRounded, size: AppSizes.inputIcon),
    items: items,
    isExpanded: true,
    onChanged: onChanged,
    validator: validator,
    decoration: InputDecoration(
      labelText: label,
      constraints: const BoxConstraints(minHeight: AppSizes.inputHeight),
      prefixIcon: Center(
        widthFactor: 1,
        heightFactor: 1,
        child: AppIcon(icon, size: AppSizes.inputIcon),
      ),
    ),
  );
}
