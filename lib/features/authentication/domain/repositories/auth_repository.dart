import '../entities/auth_user.dart';

abstract interface class AuthRepository {
  Future<AuthUser> login(String email, String password);
  Future<AuthUser> register(String fullName, String email, String password);
  Future<AuthUser> profile();
  Future<AuthUser> updateProfile({
    String? displayName,
    String? bio,
    String? avatarUrl,
  });
  Future<AuthUser> uploadProfileImage({
    required List<int> bytes,
    required String filename,
    required String contentType,
  });
  Future<void> requestPasswordReset(String email);
  Future<void> confirmPasswordReset(
    String uid,
    String token,
    String password,
    String confirmation,
  );
  Future<void> logout();
}
