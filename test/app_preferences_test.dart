import 'package:danivix/core/storage/app_preferences.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  test('persists onboarding completion in nonsensitive preferences', () async {
    SharedPreferences.setMockInitialValues({});
    final preferences = AppPreferences();

    expect(await preferences.hasCompletedOnboarding(), isFalse);
    await preferences.completeOnboarding();
    expect(await preferences.hasCompletedOnboarding(), isTrue);
  });

  test(
    'persists the selected appearance without changing the default',
    () async {
      SharedPreferences.setMockInitialValues({});
      final preferences = AppPreferences();

      expect(await preferences.usesLightTheme(), isTrue);
      await preferences.setUsesLightTheme(true);
      expect(await preferences.usesLightTheme(), isTrue);
      await preferences.setUsesLightTheme(false);
      expect(await preferences.usesLightTheme(), isFalse);
      await preferences.setThemeMode(ThemeMode.system);
      expect(await preferences.themeMode(), ThemeMode.system);
      await preferences.setThemeMode(ThemeMode.light);
      expect(await preferences.themeMode(), ThemeMode.light);
    },
  );

  test('migrates the legacy appearance preference', () async {
    SharedPreferences.setMockInitialValues({'light_theme_enabled': false});
    expect(await AppPreferences().themeMode(), ThemeMode.dark);
  });
}
