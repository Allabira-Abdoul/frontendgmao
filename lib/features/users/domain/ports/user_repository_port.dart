import '../models/user_profile.dart';

abstract class UserRepositoryPort {
  // Users
  Future<List<UserProfile>> getUsers();
  Future<UserProfile> getUser(String id);
  Future<UserProfile> getCurrentUser();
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
  Future<String> adminResetPassword(String id);
  Future<void> changePassword(String newPassword);
  
  // Roles
  Future<List<Role>> getRoles();
  Future<List<Role>> getCompactRoles();
  Future<Role> getRole(String id);
  Future<Role> createRole({required String name, required String description, required List<String> privileges});
  Future<Role> updateRole(String id, {String? name, String? description, List<String>? privileges});
  Future<Role> setRolePrivileges(String id, List<String> privileges);
  Future<void> deleteRole(String id);
  Future<List<String>> getSystemPrivileges();

  // Teams
  Future<List<Team>> getTeams();
  Future<List<Team>> getCompactTeams();
  Future<Team> getTeam(String id);
  Future<Team> createTeam({required String name, String? description});
  Future<Team> updateTeam(String id, {String? name, String? description});
  Future<void> deleteTeam(String id);
}
