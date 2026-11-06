import 'package:flutter/material.dart';

class DanivixThemeController extends InheritedWidget {
  const DanivixThemeController({
    required this.themeMode,
    required this.onChanged,
    required super.child,
    super.key,
  });

  final ThemeMode themeMode;
  final ValueChanged<ThemeMode> onChanged;

  static DanivixThemeController of(BuildContext context) {
    final controller = context
        .dependOnInheritedWidgetOfExactType<DanivixThemeController>();
    assert(controller != null, 'No DanivixThemeController found in context.');
    return controller!;
  }

  @override
  bool updateShouldNotify(DanivixThemeController oldWidget) =>
      themeMode != oldWidget.themeMode;
}
