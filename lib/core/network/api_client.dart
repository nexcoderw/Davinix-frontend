import 'package:dio/dio.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import '../config/app_config.dart';
import '../storage/token_storage.dart';

class ApiClient {
  ApiClient() : tokens = const TokenStorage(FlutterSecureStorage()) {
    dio = Dio(
      BaseOptions(
        baseUrl: AppConfig.apiBaseUrl,
        connectTimeout: const Duration(seconds: 15),
        receiveTimeout: const Duration(seconds: 20),
      ),
    );
    dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) async {
          final token = await tokens.access();
          if (token != null) options.headers['Authorization'] = 'Bearer $token';
          handler.next(options);
        },
        onError: (error, handler) async {
          final refresh = await tokens.refresh();
          final alreadyRetried = error.requestOptions.extra['retried'] == true;
          if (error.response?.statusCode == 401 &&
              refresh != null &&
              !alreadyRetried) {
            final access = await _refreshAccessToken(refresh);
            if (access != null) {
              error.requestOptions.headers['Authorization'] = 'Bearer $access';
              error.requestOptions.extra['retried'] = true;
              return handler.resolve(await dio.fetch(error.requestOptions));
            }
          }
          handler.next(error);
        },
      ),
    );
  }
  late final Dio dio;
  final TokenStorage tokens;
  Future<String?>? _refreshInFlight;

  Future<String?> _refreshAccessToken(String refresh) async {
    final activeRefresh = _refreshInFlight;
    if (activeRefresh != null) {
      return activeRefresh;
    }

    final request = _performRefresh(refresh);
    _refreshInFlight = request;
    try {
      return await request;
    } finally {
      if (identical(_refreshInFlight, request)) {
        _refreshInFlight = null;
      }
    }
  }

  Future<String?> _performRefresh(String refresh) async {
    try {
      final refreshed = await Dio(BaseOptions(baseUrl: AppConfig.apiBaseUrl))
          .post<Map<String, dynamic>>(
            '/auth/refresh/',
            data: {'refresh': refresh},
          );
      final data = refreshed.data;
      if (data == null) {
        await tokens.clear();
        return null;
      }
      final access = data['access'] as String;
      final rotatedRefresh = data['refresh'] as String? ?? refresh;
      await tokens.save(access, rotatedRefresh);
      return access;
    } on DioException {
      await tokens.clear();
      return null;
    }
  }
}
