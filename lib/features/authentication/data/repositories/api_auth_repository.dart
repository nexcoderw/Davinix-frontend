import 'package:dio/dio.dart';

import '../../../../core/network/api_client.dart';
import '../../domain/entities/auth_user.dart';
import '../../domain/repositories/auth_repository.dart';
import '../models/auth_user_model.dart';

class ApiAuthRepository implements AuthRepository {
  ApiAuthRepository(this.api);
  final ApiClient api;

  @override
  Future<AuthUser> login(String email, String password) async {
    final response = await api.dio.post<Map<String, dynamic>>(
      '/auth/login/',
      data: {'email': email, 'password': password},
    );
    final data = response.data!;
    await api.tokens.save(data['access'] as String, data['refresh'] as String);
    return AuthUserModel.fromJson(data['user'] as Map<String, dynamic>);
  }

  @override
  Future<AuthUser> register(
    String fullName,
    String email,
    String password,
  ) async {
    await api.dio.post<void>(
      '/auth/register/',
      data: {'full_name': fullName, 'email': email, 'password': password},
    );
    return login(email, password);
  }

  @override
  Future<AuthUser> profile() async {
    final response = await api.dio.get<Map<String, dynamic>>('/auth/me/');
    return AuthUserModel.fromJson(response.data!);
  }

  @override
  Future<AuthUser> updateProfile({
    String? displayName,
    String? bio,
    String? avatarUrl,
  }) async {
    final response = await api.dio.patch<Map<String, dynamic>>(
      '/auth/me/',
      data: {
        'display_name': ?displayName,
        'bio': ?bio,
        'avatar_url': ?avatarUrl,
      },
    );
    return AuthUserModel.fromJson(response.data!);
  }

  @override
  Future<AuthUser> uploadProfileImage({
    required List<int> bytes,
    required String filename,
    required String contentType,
  }) async {
    final response = await api.dio.post<Map<String, dynamic>>(
      '/auth/me/profile-image/',
      data: FormData.fromMap({
        'kind': 'avatar',
        'file': MultipartFile.fromBytes(
          bytes,
          filename: filename,
          contentType: DioMediaType.parse(contentType),
        ),
      }),
    );
    return AuthUserModel.fromJson(response.data!);
  }

  @override
  Future<void> requestPasswordReset(String email) =>
      api.dio.post<void>('/auth/password-reset/', data: {'email': email});

  @override
  Future<void> confirmPasswordReset(
    String uid,
    String token,
    String password,
    String confirmation,
  ) => api.dio.post<void>(
    '/auth/password-reset/confirm/',
    data: {
      'uid': uid,
      'token': token,
      'password': password,
      'confirm_password': confirmation,
    },
  );

  @override
  Future<void> logout() async {
    final refresh = await api.tokens.refresh();
    try {
      if (refresh != null) {
        await api.dio.post<void>('/auth/logout/', data: {'refresh': refresh});
      }
    } on DioException {
      // Local logout remains available when the network is unavailable.
    } finally {
      await api.tokens.clear();
    }
  }
}
