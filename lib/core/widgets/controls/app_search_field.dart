import 'package:flutter/material.dart';

import '../icons/app_icon.dart';
import 'app_text_field.dart';

class AppSearchField extends StatelessWidget {
  const AppSearchField({
    required this.controller,
    required this.onChanged,
    this.label = 'Search',
    this.hint,
    this.onSubmitted,
    this.focusNode,
    super.key,
  });

  final TextEditingController controller;
  final ValueChanged<String> onChanged;
  final String label;
  final String? hint;
  final ValueChanged<String>? onSubmitted;
  final FocusNode? focusNode;

  @override
  Widget build(BuildContext context) => AppTextField(
    controller: controller,
    focusNode: focusNode,
    label: label,
    hint: hint,
    icon: AppIcons.searchRounded,
    textInputAction: TextInputAction.search,
    onChanged: onChanged,
    onFieldSubmitted: onSubmitted,
    suffixIcon: controller.text.isEmpty ? null : AppIcons.closeRounded,
    suffixTooltip: 'Clear search',
    onSuffixPressed: () {
      controller.clear();
      onChanged('');
    },
  );
}
