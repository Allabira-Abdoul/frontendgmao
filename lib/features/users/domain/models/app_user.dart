class AppUserRole {
  final String id;
  final String name;
  final List<String> privileges;

  const AppUserRole({
    required this.id,
    required this.name,
    required this.privileges,
  });

  factory AppUserRole.fromJson(Map<String, dynamic> json) {
    return AppUserRole(
      id: json['id'] as String? ?? '',
      name: json['name'] as String? ?? '',
      privileges: List<String>.from(json['privileges'] as List? ?? []),
    );
  }
}

class AppUser {
  final String id;
  final String fullName;
  final String email;
  final String status; // ACTIVE, INACTIVE, LOCKED
  final AppUserRole? role;
  final String? teamName;
  final DateTime createdAt;

  const AppUser({
    required this.id,
    required this.fullName,
    required this.email,
    required this.status,
    this.role,
    this.teamName,
    required this.createdAt,
  });

  factory AppUser.fromJson(Map<String, dynamic> json) {
    final roleJson = json['role'] as Map<String, dynamic>?;
    final teamJson = json['team'] as Map<String, dynamic>?;
    return AppUser(
      id: json['id'] as String? ?? '',
      fullName: json['full_name'] as String? ?? '',
      email: json['email'] as String? ?? '',
      status: json['status'] as String? ?? 'INACTIVE',
      role: roleJson != null ? AppUserRole.fromJson(roleJson) : null,
      teamName: teamJson != null ? teamJson['name'] as String? : null,
      createdAt: DateTime.tryParse(json['created_at'] as String? ?? '') ?? DateTime.now(),
    );
  }
}
