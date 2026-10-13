import 'package:danivix/core/storage/app_preferences.dart';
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
}
