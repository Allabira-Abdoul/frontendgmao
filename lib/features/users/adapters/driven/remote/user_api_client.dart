import 'dart:convert';
import '../../../../../core/network_client.dart';
import '../../../domain/models/user_profile.dart';

class UserApiClient {
  final NetworkClient networkClient;

  UserApiClient({required this.networkClient});

  // --- Users ---

  Future<List<UserProfile>> getUsers() async {
    final response = await networkClient.get('/user/users');
    if (response.statusCode == 200) {
      final decoded = json.decode(response.body);
      final List<dynamic> data = _extractList(decoded);
      return data.map((item) => UserProfile.fromJson(item as Map<String, dynamic>)).toList();
    }
    throw Exception('Failed to load users: ${response.statusCode}');
  }

  Future<UserProfile> getUser(String id) async {
    final response = await networkClient.get('/user/users/$id');
    if (response.statusCode == 200) {
      final decoded = json.decode(response.body);
      return UserProfile.fromJson(_extractData(decoded));
    }
    throw Exception('Failed to fetch user: ${response.statusCode}');
  }

  Future<UserProfile> getCurrentUser() async {
    final timestamp = DateTime.now().millisecondsSinceEpoch;
    final response = await networkClient.get('/user/users/me?t=$timestamp');
    print('🔍 GET /user/users/me - Status: ${response.statusCode}');
    print('🔍 GET /user/users/me - Body: ${response.body}');
    if (response.statusCode == 200) {
      final decoded = json.decode(response.body);
      final data = _extractData(decoded);
      print('🔍 Extracted Data: $data');
      return UserProfile.fromJson(data);
    }
    throw Exception('Failed to fetch current user: ${response.statusCode}');
  }

  Future<UserProfile> createUser({
    required String email,
    required String fullName,
    required String password,
    required String roleId,
    String? teamId,
  }) async {
    final Map<String, dynamic> data = {
      'email': email,
      'full_name': fullName,
      'password': password,
      'role_id': roleId,
    };
    if (teamId != null && teamId.isNotEmpty) data['team_id'] = teamId;

    final response = await networkClient.post(
      '/user/users',
      data: data,
    );
    if (response.statusCode == 201) {
      final decoded = json.decode(response.body);
      return UserProfile.fromJson(_extractData(decoded));
    }
    throw Exception('Failed to create user: ${response.statusCode}');
  }

  Future<UserProfile> updateUser(
    String id, {
    String? fullName,
    String? status,
    String? roleId,
    String? teamId,
  }) async {
    final Map<String, dynamic> data = {};
    if (fullName != null) data['full_name'] = fullName;
    if (status != null) data['status'] = status;
    if (roleId != null) data['role_id'] = roleId;
    if (teamId != null) data['team_id'] = teamId;

    final response = await networkClient.put(
      '/user/users/$id',
      data: data,
    );
    if (response.statusCode == 200) {
      final decoded = json.decode(response.body);
      return UserProfile.fromJson(_extractData(decoded));
    }
    throw Exception('Failed to update user: ${response.statusCode}');
  }

  Future<void> deleteUser(String id) async {
    final response = await networkClient.delete('/user/users/$id');
    if (response.statusCode != 200) {
      throw Exception('Failed to delete user: ${response.statusCode}');
    }
  }

  Future<String> adminResetPassword(String id) async {
    final response = await networkClient.post('/user/users/$id/reset-password', data: {});
    if (response.statusCode == 200) {
      final decoded = json.decode(response.body);
      final data = _extractData(decoded);
      return data['code'] as String;
    }
    throw Exception('Failed to reset password: ${response.statusCode}');
  }

  Future<void> changePassword(String newPassword) async {
    final response = await networkClient.post('/user/users/me/change-password', data: {
      'new_password': newPassword,
    });
    if (response.statusCode != 200) {
      throw Exception('Failed to change password: ${response.statusCode}');
    }
  }

  // --- Roles ---

  Future<List<Role>> getRoles() async {
    final response = await networkClient.get('/user/roles');
    if (response.statusCode == 200) {
      final decoded = json.decode(response.body);
      final List<dynamic> data = _extractList(decoded);
      return data.map((item) => Role.fromJson(item as Map<String, dynamic>)).toList();
    }
    throw Exception('Failed to load roles: ${response.statusCode}');
  }

  Future<List<Role>> getCompactRoles() async {
    final response = await networkClient.get('/user/roles/compact');
    if (response.statusCode == 200) {
      final decoded = json.decode(response.body);
      final List<dynamic> data = _extractList(decoded);
      return data.map((item) => Role.fromJson(item as Map<String, dynamic>)).toList();
    }
    throw Exception('Failed to load compact roles: ${response.statusCode}');
  }
  
  Future<Role> getRole(String id) async {
    final response = await networkClient.get('/user/roles/$id');
    if (response.statusCode == 200) {
      final decoded = json.decode(response.body);
      return Role.fromJson(_extractData(decoded));
    }
    throw Exception('Failed to get role: ${response.statusCode}');
  }

  Future<Role> createRole({required String name, required String description, required List<String> privileges}) async {
    final response = await networkClient.post('/user/roles', data: {
      'name': name,
      'description': description,
      'privileges': privileges,
    });
    if (response.statusCode == 201) {
      final decoded = json.decode(response.body);
      return Role.fromJson(_extractData(decoded));
    }
    throw Exception('Failed to create role: ${response.statusCode}');
  }

  Future<Role> updateRole(String id, {String? name, String? description, List<String>? privileges}) async {
    final Map<String, dynamic> data = {};
    if (name != null) data['name'] = name;
    if (description != null) data['description'] = description;
    if (privileges != null) data['privileges'] = privileges;

    final response = await networkClient.put('/user/roles/$id', data: data);
    if (response.statusCode == 200) {
      final decoded = json.decode(response.body);
      return Role.fromJson(_extractData(decoded));
    }
    throw Exception('Failed to update role: ${response.statusCode}');
  }

  Future<Role> setRolePrivileges(String id, List<String> privileges) async {
    final response = await networkClient.put('/user/roles/$id/privileges', data: {
      'privileges': privileges,
    });
    if (response.statusCode == 200) {
      final decoded = json.decode(response.body);
      return Role.fromJson(_extractData(decoded));
    }
    throw Exception('Failed to update role privileges: ${response.statusCode}');
  }

  Future<void> deleteRole(String id) async {
    final response = await networkClient.delete('/user/roles/$id');
    if (response.statusCode != 200) throw Exception('Failed to delete role: ${response.statusCode}');
  }

  Future<List<String>> getSystemPrivileges() async {
    final response = await networkClient.get('/user/roles/privileges');
    if (response.statusCode == 200) {
      final decoded = json.decode(response.body);
      if (decoded is Map && decoded.containsKey('data')) {
        final data = decoded['data'];
        if (data is Map && data.containsKey('privileges')) {
          return (data['privileges'] as List).map((e) => e.toString()).toList();
        } else if (data is List) {
          return data.map((e) => e.toString()).toList();
        }
      } else if (decoded is List) {
        return decoded.map((e) => e.toString()).toList();
      }
      return [];
    }
    throw Exception('Failed to fetch system privileges: ${response.statusCode}');
  }

  // --- Teams ---

  Future<List<Team>> getTeams() async {
    final response = await networkClient.get('/user/teams');
    if (response.statusCode == 200) {
      final decoded = json.decode(response.body);
      final List<dynamic> data = _extractList(decoded);
      return data.map((item) => Team.fromJson(item as Map<String, dynamic>)).toList();
    }
    throw Exception('Failed to load teams: ${response.statusCode}');
  }

  Future<List<Team>> getCompactTeams() async {
    final response = await networkClient.get('/user/teams/compact');
    if (response.statusCode == 200) {
      final decoded = json.decode(response.body);
      final List<dynamic> data = _extractList(decoded);
      return data.map((item) => Team.fromJson(item as Map<String, dynamic>)).toList();
    }
    throw Exception('Failed to load compact teams: ${response.statusCode}');
  }
  
  Future<Team> getTeam(String id) async {
    final response = await networkClient.get('/user/teams/$id');
    if (response.statusCode == 200) {
      final decoded = json.decode(response.body);
      return Team.fromJson(_extractData(decoded));
    }
    throw Exception('Failed to fetch team: ${response.statusCode}');
  }

  Future<Team> createTeam({required String name, String? description}) async {
    final response = await networkClient.post('/user/teams', data: {
      'name': name,
      'description': description ?? '',
    });
    if (response.statusCode == 201) {
      final decoded = json.decode(response.body);
      return Team.fromJson(_extractData(decoded));
    }
    throw Exception('Failed to create team: ${response.statusCode}');
  }

  Future<Team> updateTeam(String id, {String? name, String? description}) async {
    final Map<String, dynamic> data = {};
    if (name != null) data['name'] = name;
    if (description != null) data['description'] = description;

    final response = await networkClient.put('/user/teams/$id', data: data);
    if (response.statusCode == 200) {
      final decoded = json.decode(response.body);
      return Team.fromJson(_extractData(decoded));
    }
    throw Exception('Failed to update team: ${response.statusCode}');
  }

  Future<void> deleteTeam(String id) async {
    final response = await networkClient.delete('/user/teams/$id');
    if (response.statusCode != 200) throw Exception('Failed to delete team: ${response.statusCode}');
  }

  // --- Helpers ---

  List<dynamic> _extractList(dynamic decoded) {
    if (decoded is List) {
      return decoded;
    } else if (decoded is Map && decoded.containsKey('data')) {
      final data = decoded['data'];
      if (data is List) {
        return data;
      }
      return [data];
    }
    return [];
  }

  Map<String, dynamic> _extractData(dynamic decoded) {
    if (decoded is Map && decoded.containsKey('data')) {
      return decoded['data'] as Map<String, dynamic>;
    }
    return decoded as Map<String, dynamic>;
  }
}
