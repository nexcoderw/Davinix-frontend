import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter/material.dart';

class AppPreferences {
  static const _onboardingKey = 'onboarding_complete';
  static const _lightThemeKey = 'light_theme_enabled';
  static const _themeModeKey = 'theme_mode';

  Future<bool> hasCompletedOnboarding() async {
    final preferences = await SharedPreferences.getInstance();
    return preferences.getBool(_onboardingKey) ?? false;
  }

  Future<void> completeOnboarding() async {
    final preferences = await SharedPreferences.getInstance();
    await preferences.setBool(_onboardingKey, true);
  }

  Future<bool> usesLightTheme() async {
    return await themeMode() != ThemeMode.dark;
  }

  Future<void> setUsesLightTheme(bool enabled) async {
    await setThemeMode(enabled ? ThemeMode.light : ThemeMode.dark);
  }

  Future<ThemeMode> themeMode() async {
    final preferences = await SharedPreferences.getInstance();
    final stored = preferences.getString(_themeModeKey);
    if (stored != null) {
      return ThemeMode.values.firstWhere(
        (mode) => mode.name == stored,
        orElse: () => ThemeMode.light,
      );
    }
    final legacyLight = preferences.getBool(_lightThemeKey);
    return legacyLight == null
        ? ThemeMode.light
        : legacyLight
        ? ThemeMode.light
        : ThemeMode.dark;
  }

  Future<void> setThemeMode(ThemeMode mode) async {
    final preferences = await SharedPreferences.getInstance();
    await preferences.setString(_themeModeKey, mode.name);
    if (mode != ThemeMode.system) {
      await preferences.setBool(_lightThemeKey, mode == ThemeMode.light);
    }
  }
}
