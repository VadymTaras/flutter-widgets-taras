class User {
  final String name;
  final String email;
  final String? avatarUrl;
  final String role;

  const User({
    required this.name,
    required this.email,
    this.avatarUrl,
    this.role = 'Студент',
  });

  /// Ініціали для круглого аватара, якщо картинки немає.
  String get initials {
    final parts = name.trim().split(RegExp(r'\s+')).where((p) => p.isNotEmpty);
    return parts.take(2).map((p) => p[0].toUpperCase()).join();
  }

  User copyWith({String? name, String? email, String? role}) => User(
        name: name ?? this.name,
        email: email ?? this.email,
        avatarUrl: avatarUrl,
        role: role ?? this.role,
      );
}
