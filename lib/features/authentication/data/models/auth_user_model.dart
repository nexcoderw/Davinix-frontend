import '../../domain/entities/auth_user.dart';

class AuthUserModel extends AuthUser {
  const AuthUserModel({
    required super.id,
    required super.email,
    required super.displayName,
    required super.role,
    super.bio,
    super.avatarUrl,
  });

  factory AuthUserModel.fromJson(Map<String, dynamic> json) => AuthUserModel(
    id: json['id'] as String,
    email: json['email'] as String,
    displayName: json['display_name'] as String? ?? '',
    role: json['role'] as String? ?? 'viewer',
    bio: json['bio'] as String? ?? '',
    avatarUrl: json['avatar_url'] as String? ?? '',
  );
}
