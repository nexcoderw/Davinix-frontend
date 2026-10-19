import 'package:dio/dio.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import '../config/app_config.dart';
import '../storage/token_storage.dart';

class ApiClient {
  ApiClient({
    Dio? client,
    Dio? refreshClient,
    TokenStorage? tokenStorage,
    String? baseUrl,
  }) : tokens = tokenStorage ?? const TokenStorage(FlutterSecureStorage()),
       _refreshClient = refreshClient {
    dio = client ?? Dio();
    dio.options = BaseOptions(
      baseUrl: baseUrl ?? AppConfig.apiBaseUrl,
      connectTimeout: const Duration(seconds: 15),
      receiveTimeout: const Duration(seconds: 20),
    );
    dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) async {
          if (!_isPublicAuthRequest(options.path)) {
            final token = await tokens.access();
            if (token != null) {
              options.headers['Authorization'] = 'Bearer $token';
            }
          }
          handler.next(options);
        },
        onError: (error, handler) async {
          final refresh = await tokens.refresh();
          final alreadyRetried = error.requestOptions.extra['retried'] == true;
          final wasAuthenticated =
              error.requestOptions.headers['Authorization'] != null;
          if (error.response?.statusCode == 401 &&
              refresh != null &&
              wasAuthenticated &&
              !alreadyRetried) {
            final access = await _refreshAccessToken(refresh);
            if (access != null) {
              error.requestOptions.headers['Authorization'] = 'Bearer $access';
              error.requestOptions.extra['retried'] = true;
              if (error.requestOptions.path == '/auth/logout/' &&
                  error.requestOptions.data is Map) {
                final rotatedRefresh = await tokens.refresh();
                error.requestOptions.data = <String, dynamic>{
                  ...error.requestOptions.data as Map,
                  ...rotatedRefresh == null
                      ? const <String, dynamic>{}
                      : {'refresh': rotatedRefresh},
                };
              }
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
  final Dio? _refreshClient;
  Future<String?>? _refreshInFlight;

  static const _publicAuthPaths = {
    '/auth/register/',
    '/auth/login/',
    '/auth/refresh/',
    '/auth/password-reset/',
    '/auth/password-reset/confirm/',
  };

  bool _isPublicAuthRequest(String path) => _publicAuthPaths.contains(path);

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
      final refreshDio =
          _refreshClient ?? Dio(BaseOptions(baseUrl: dio.options.baseUrl));
      final refreshed = await refreshDio.post<Map<String, dynamic>>(
        '/auth/refresh/',
        data: {'refresh': refresh},
      );
      final data = refreshed.data;
      final access = data?['access'];
      if (access is! String || access.isEmpty) {
        await tokens.clear();
        return null;
      }
      final rotatedRefresh = data?['refresh'] as String? ?? refresh;
      await tokens.save(access, rotatedRefresh);
      return access;
    } on DioException catch (error) {
      if (error.response?.statusCode case 400 || 401) {
        await tokens.clear();
      }
      return null;
    }
  }
}
