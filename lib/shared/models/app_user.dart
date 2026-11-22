/// `UserSummary` / `UserProfile` from the OpenAPI schema.
class AppUser {
  const AppUser({
    required this.id,
    required this.email,
    this.username = '',
    this.displayName,
    this.avatarUrl,
    this.isVerified = true,
  });

  final int id;
  final String email;
  final String username;
  final String? displayName;
  final String? avatarUrl;
  final bool isVerified;

  /// What the UI should show as the user's name.
  String get shownName =>
      (displayName != null && displayName!.isNotEmpty) ? displayName! : username;

  factory AppUser.fromJson(Map<String, dynamic> json) => AppUser(
        id: (json['id'] as num?)?.toInt() ?? 0,
        email: json['email'] as String? ?? '',
        username: json['username'] as String? ?? '',
        displayName: json['display_name'] as String?,
        avatarUrl: json['avatar_url'] as String?,
        isVerified: json['is_verified'] as bool? ?? true,
      );
}

/// `TokenPair`: `{"access": "...", "refresh": "..."}`.
/// `LoginResponse` has the same two keys plus a `user` object.
class AuthTokens {
  const AuthTokens({required this.access, required this.refresh});

  final String access;
  final String refresh;

  factory AuthTokens.fromJson(Map<String, dynamic> json) => AuthTokens(
        access: json['access'] as String? ?? '',
        refresh: json['refresh'] as String? ?? '',
      );
}
