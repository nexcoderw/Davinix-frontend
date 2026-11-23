import 'package:danivix/app/theme/app_theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('provides distinct cinematic dark and lavender light themes', () {
    expect(AppTheme.dark.brightness, Brightness.dark);
    expect(AppTheme.dark.scaffoldBackgroundColor, AppColors.darkBackground);
    expect(AppTheme.light.scaffoldBackgroundColor, Colors.white);

    expect(AppTheme.light.brightness, Brightness.light);
    expect(AppTheme.light.scaffoldBackgroundColor, AppColors.lightBackground);
    expect(AppTheme.light.colorScheme.primary, AppColors.lightPrimary);
    expect(AppTheme.light.colorScheme.onSurface, AppColors.lightText);
  });
}
