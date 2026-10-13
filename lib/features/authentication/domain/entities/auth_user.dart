class AuthUser {
  const AuthUser({
    required this.id,
    required this.email,
    required this.displayName,
    required this.role,
    this.bio = '',
    this.avatarUrl = '',
  });

  final String id;
  final String email;
  final String displayName;
  final String role;
  final String bio;
  final String avatarUrl;
}
