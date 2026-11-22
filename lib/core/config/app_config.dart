import 'package:flutter/foundation.dart';

abstract final class AppConfig {
  static const _configuredApiBaseUrl = String.fromEnvironment('API_BASE_URL');
  static const _configuredWebBaseUrl = String.fromEnvironment('WEB_BASE_URL');

  static String get apiBaseUrl => resolveApiBaseUrl(
    configuredUrl: _configuredApiBaseUrl,
    isWeb: kIsWeb,
    isReleaseMode: kReleaseMode,
    platform: defaultTargetPlatform,
  );

  static String get webBaseUrl {
    final value = _configuredWebBaseUrl.trim().isEmpty
        ? 'http://localhost:3000'
        : _configuredWebBaseUrl.trim();
    final normalized = value.replaceFirst(RegExp(r'/+$'), '');
    final uri = Uri.tryParse(normalized);
    if (uri == null || !uri.hasScheme || uri.host.isEmpty) {
      throw StateError('WEB_BASE_URL must be an absolute URL.');
    }
    if (kReleaseMode && uri.scheme != 'https') {
      throw StateError('WEB_BASE_URL must use HTTPS in release builds.');
    }
    return normalized;
  }

  static String resolveApiBaseUrl({
    required String configuredUrl,
    required bool isWeb,
    required bool isReleaseMode,
    required TargetPlatform platform,
  }) {
    final configured = configuredUrl.trim();
    final url = configured.isNotEmpty
        ? configured
        : !isWeb && platform == TargetPlatform.android
        ? 'http://10.0.2.2:8000/api/v1'
        : 'http://127.0.0.1:8000/api/v1';
    final normalized = url.replaceFirst(RegExp(r'/+$'), '');
    final uri = Uri.tryParse(normalized);
    if (uri == null || !uri.hasScheme || uri.host.isEmpty) {
      throw StateError('API_BASE_URL must be an absolute URL.');
    }
    if (isReleaseMode && uri.scheme != 'https') {
      throw StateError('API_BASE_URL must use HTTPS in release builds.');
    }
    return normalized;
  }
}
