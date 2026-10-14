import 'package:danivix/core/config/app_config.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('uses the Android emulator host when no URL is configured', () {
    expect(
      AppConfig.resolveApiBaseUrl(
        configuredUrl: '',
        isWeb: false,
        isReleaseMode: false,
        platform: TargetPlatform.android,
      ),
      'http://10.0.2.2:8000/api/v1',
    );
  });

  test('uses loopback for the iOS simulator and web development', () {
    for (final configuration in [
      (isWeb: false, platform: TargetPlatform.iOS),
      (isWeb: true, platform: TargetPlatform.android),
    ]) {
      expect(
        AppConfig.resolveApiBaseUrl(
          configuredUrl: '',
          isWeb: configuration.isWeb,
          isReleaseMode: false,
          platform: configuration.platform,
        ),
        'http://127.0.0.1:8000/api/v1',
      );
    }
  });

  test('honors and normalizes a physical-device dart define', () {
    expect(
      AppConfig.resolveApiBaseUrl(
        configuredUrl: ' http://192.168.1.20:8000/api/v1/ ',
        isWeb: false,
        isReleaseMode: false,
        platform: TargetPlatform.android,
      ),
      'http://192.168.1.20:8000/api/v1',
    );
  });

  test('requires an HTTPS API URL in release mode', () {
    expect(
      () => AppConfig.resolveApiBaseUrl(
        configuredUrl: 'http://api.example.com/api/v1',
        isWeb: false,
        isReleaseMode: true,
        platform: TargetPlatform.android,
      ),
      throwsStateError,
    );
    expect(
      AppConfig.resolveApiBaseUrl(
        configuredUrl: 'https://api.example.com/api/v1/',
        isWeb: false,
        isReleaseMode: true,
        platform: TargetPlatform.android,
      ),
      'https://api.example.com/api/v1',
    );
  });
}
