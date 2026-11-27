import 'package:flutter/material.dart';
import '../../../../app/theme/app_theme.dart';
import '../../../../core/widgets/icons/app_icon.dart';

/// The parent owns the frame; artwork always fills it without distortion.
class StoryCover extends StatelessWidget {
  const StoryCover({required this.url, required this.label, super.key});
  final String url;
  final String label;

  @override
  Widget build(BuildContext context) {
    const placeholder = ColoredBox(
      color: AppColors.surfaceElevated,
      child: Center(
        child: AppIcon(AppIcons.menuBookRounded, color: AppColors.lavender),
      ),
    );
    if (url.isEmpty) return placeholder;
    return Image.network(
      url,
      width: double.infinity,
      height: double.infinity,
      fit: BoxFit.cover,
      semanticLabel: label,
      errorBuilder: (_, _, _) => placeholder,
      frameBuilder: (_, child, frame, loaded) =>
          loaded || frame != null ? child : placeholder,
    );
  }
}
