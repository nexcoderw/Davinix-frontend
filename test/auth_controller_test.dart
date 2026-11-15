import 'package:danivix/features/authentication/domain/entities/auth_user.dart';
import 'package:danivix/features/authentication/domain/repositories/auth_repository.dart';
import 'package:danivix/features/authentication/presentation/providers/auth_providers.dart';
import 'package:flutter_test/flutter_test.dart';

const user = AuthUser(
  id: 'user-id',
  email: 'viewer@example.com',
  displayName: 'Viewer',
  role: 'viewer',
);

class FakeAuthRepository implements AuthRepository {
  bool loggedOut = false;
  bool failProfile = false;
  String? uploadedFilename;

  @override
  Future<AuthUser> login(String email, String password) async => user;

  @override
  Future<AuthUser> register(
    String fullName,
    String email,
    String password,
  ) async => user;

  @override
  Future<AuthUser> profile() async {
    if (failProfile) throw Exception('expired');
    return user;
  }

  @override
  Future<void> logout() async => loggedOut = true;

  @override
  Future<AuthUser> updateProfile({
    String? displayName,
    String? bio,
    String? avatarUrl,
  }) async => user;

  @override
  Future<AuthUser> uploadProfileImage({
    required List<int> bytes,
    required String filename,
    required String contentType,
  }) async {
    uploadedFilename = filename;
    return user;
  }

  @override
  Future<void> requestPasswordReset(String email) async {}

  @override
  Future<void> confirmPasswordReset(
    String uid,
    String token,
    String password,
    String confirmation,
  ) async {}
}

void main() {
  test('restores a valid session and clears state on logout', () async {
    final repository = FakeAuthRepository();
    final controller = AuthController(repository);

    expect(await controller.restore(), isTrue);
    expect(controller.state.status, AuthStatus.authenticated);
    expect(controller.state.user?.email, user.email);

    await controller.logout();
    expect(repository.loggedOut, isTrue);
    expect(controller.state.status, AuthStatus.unauthenticated);
  });

  test('marks an invalid restored session unauthenticated', () async {
    final repository = FakeAuthRepository()..failProfile = true;
    final controller = AuthController(repository);

    expect(await controller.restore(), isFalse);
    expect(controller.state.status, AuthStatus.unauthenticated);
  });

  test('uploads a selected profile image through the repository', () async {
    final repository = FakeAuthRepository();
    final controller = AuthController(repository);

    await controller.uploadProfileImage(
      bytes: [1, 2, 3],
      filename: 'avatar.webp',
      contentType: 'image/webp',
    );

    expect(repository.uploadedFilename, 'avatar.webp');
    expect(controller.state.status, AuthStatus.authenticated);
  });
}
