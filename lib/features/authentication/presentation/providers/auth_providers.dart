import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/network/api_client.dart';
import '../../data/repositories/api_auth_repository.dart';
import '../../domain/entities/auth_user.dart';
import '../../domain/repositories/auth_repository.dart';

enum AuthStatus { unknown, authenticated, unauthenticated }

class AuthState {
  const AuthState({required this.status, this.user});
  const AuthState.unknown() : this(status: AuthStatus.unknown);
  const AuthState.unauthenticated() : this(status: AuthStatus.unauthenticated);
  const AuthState.authenticated(AuthUser user)
    : this(status: AuthStatus.authenticated, user: user);

  final AuthStatus status;
  final AuthUser? user;
}

final apiClientProvider = Provider<ApiClient>((ref) => ApiClient());
final authRepositoryProvider = Provider<AuthRepository>(
  (ref) => ApiAuthRepository(ref.watch(apiClientProvider)),
);

final authControllerProvider = StateNotifierProvider<AuthController, AuthState>(
  (ref) => AuthController(ref.watch(authRepositoryProvider)),
);

class AuthController extends StateNotifier<AuthState> {
  AuthController(this._repository) : super(const AuthState.unknown());
  final AuthRepository _repository;

  Future<bool> restore() async {
    try {
      state = AuthState.authenticated(await _repository.profile());
      return true;
    } catch (_) {
      state = const AuthState.unauthenticated();
      return false;
    }
  }

  Future<void> login(String email, String password) async {
    state = AuthState.authenticated(await _repository.login(email, password));
  }

  Future<void> register(String fullName, String email, String password) async {
    state = AuthState.authenticated(
      await _repository.register(fullName, email, password),
    );
  }

  Future<void> updateProfile({
    required String displayName,
    required String bio,
  }) async {
    final user = await _repository.updateProfile(
      displayName: displayName,
      bio: bio,
    );
    state = AuthState.authenticated(user);
  }

  Future<void> uploadProfileImage({
    required List<int> bytes,
    required String filename,
    required String contentType,
  }) async {
    state = AuthState.authenticated(
      await _repository.uploadProfileImage(
        bytes: bytes,
        filename: filename,
        contentType: contentType,
      ),
    );
  }

  Future<void> logout() async {
    await _repository.logout();
    state = const AuthState.unauthenticated();
  }
}
