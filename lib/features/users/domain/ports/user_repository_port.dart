import '../models/user_profile.dart';

abstract class UserRepositoryPort {
  Future<List<UserProfile>> getUsers();
  
  Future<UserProfile> createUser({
    required String email,
    required String fullName,
    required String password,
    required String roleId,
    String? teamId,
  });

  Future<UserProfile> updateUser(
    String id, {
    String? fullName,
    String? status,
    String? roleId,
    String? teamId,
  });

  Future<void> deleteUser(String id);
  
  // Helpers to fetch dropdowns
  Future<List<Role>> getRoles();
  Future<List<Role>> getCompactRoles();
  Future<Role> createRole({required String name, required String description, required List<String> privileges});
  Future<Role> updateRole(String id, {String? name, String? description, List<String>? privileges});
  Future<void> deleteRole(String id);
  Future<List<String>> getSystemPrivileges();

  Future<List<Team>> getTeams();
  Future<List<Team>> getCompactTeams();
  Future<Team> createTeam({required String name, String? description});
  Future<Team> updateTeam(String id, {String? name, String? description});
  Future<void> deleteTeam(String id);
}
