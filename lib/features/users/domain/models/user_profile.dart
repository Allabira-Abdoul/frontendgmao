class Role {
  final String id;
  final String name;
  final String description;
  final List<String> privileges;

  Role({required this.id, required this.name, this.description = '', this.privileges = const []});

  factory Role.fromJson(Map<String, dynamic> json) {
    return Role(
      id: json['id'] as String,
      name: json['name'] as String,
      description: json['description'] as String? ?? '',
      privileges: (json['privileges'] as List<dynamic>?)?.map((e) => e as String).toList() ?? [],
    );
  }
}

class Team {
  final String id;
  final String name;
  final String description;

  Team({required this.id, required this.name, this.description = ''});

  factory Team.fromJson(Map<String, dynamic> json) {
    return Team(
      id: json['id'] as String,
      name: json['name'] as String,
      description: json['description'] as String? ?? '',
    );
  }
}

class UserProfile {
  final String id;
  final String email;
  final String fullName;
  final String status;
  final bool mustChangePassword;
  final Role? role;
  final Team? team;
  final String? siteId;

  UserProfile({
    required this.id,
    required this.email,
    required this.fullName,
    required this.status,
    this.mustChangePassword = false,
    this.role,
    this.team,
    this.siteId,
  });

  factory UserProfile.fromJson(Map<String, dynamic> json) {
    return UserProfile(
      id: json['id'] as String,
      email: json['email'] as String,
      fullName: json['full_name'] as String,
      status: json['status'] as String? ?? 'ACTIVE',
      mustChangePassword: json['must_change_password'] as bool? ?? false,
      role: json['role'] != null ? Role.fromJson(json['role'] as Map<String, dynamic>) : null,
      team: json['team'] != null ? Team.fromJson(json['team'] as Map<String, dynamic>) : null,
      siteId: json['site_id'] as String?,
    );
  }
}
