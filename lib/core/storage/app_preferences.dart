import 'package:shared_preferences/shared_preferences.dart';

class AppPreferences {
  static const _onboardingKey = 'onboarding_complete';
  static const _lightThemeKey = 'light_theme_enabled';

  Future<bool> hasCompletedOnboarding() async {
    final preferences = await SharedPreferences.getInstance();
    return preferences.getBool(_onboardingKey) ?? false;
  }

  Future<void> completeOnboarding() async {
    final preferences = await SharedPreferences.getInstance();
    await preferences.setBool(_onboardingKey, true);
  }

  Future<bool> usesLightTheme() async {
    final preferences = await SharedPreferences.getInstance();
    return preferences.getBool(_lightThemeKey) ?? false;
  }

  Future<void> setUsesLightTheme(bool enabled) async {
    final preferences = await SharedPreferences.getInstance();
    await preferences.setBool(_lightThemeKey, enabled);
  }
}
