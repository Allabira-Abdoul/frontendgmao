import '../../../domain/models/user_profile.dart';
import '../../../domain/ports/user_repository_port.dart';
import '../remote/user_api_client.dart';

class UserRepositoryImpl implements UserRepositoryPort {
  final UserApiClient remoteClient;

  UserRepositoryImpl({required this.remoteClient});

  @override
  Future<List<UserProfile>> getUsers() async {
    return await remoteClient.getUsers();
  }

  @override
  Future<UserProfile> createUser({
    required String email,
    required String fullName,
    required String password,
    required String roleId,
    String? teamId,
  }) async {
    return await remoteClient.createUser(
      email: email,
      fullName: fullName,
      password: password,
      roleId: roleId,
      teamId: teamId,
    );
  }

  @override
  Future<UserProfile> updateUser(
    String id, {
    String? fullName,
    String? status,
    String? roleId,
    String? teamId,
  }) async {
    return await remoteClient.updateUser(
      id,
      fullName: fullName,
      status: status,
      roleId: roleId,
      teamId: teamId,
    );
  }

  @override
  Future<void> deleteUser(String id) async {
    return await remoteClient.deleteUser(id);
  }

  @override
  Future<List<Role>> getRoles() async {
    return await remoteClient.getRoles();
  }

  @override
  Future<List<Role>> getCompactRoles() async {
    return await remoteClient.getCompactRoles();
  }

  @override
  Future<List<Team>> getTeams() async {
    return await remoteClient.getTeams();
  }

  @override
  Future<List<Team>> getCompactTeams() async {
    return await remoteClient.getCompactTeams();
  }

  @override
  Future<Role> createRole({required String name, required String description, required List<String> privileges}) async {
    return await remoteClient.createRole(name: name, description: description, privileges: privileges);
  }

  @override
  Future<Role> updateRole(String id, {String? name, String? description, List<String>? privileges}) async {
    return await remoteClient.updateRole(id, name: name, description: description, privileges: privileges);
  }

  @override
  Future<void> deleteRole(String id) async {
    return await remoteClient.deleteRole(id);
  }

  @override
  Future<List<String>> getSystemPrivileges() async {
    return await remoteClient.getSystemPrivileges();
  }

  @override
  Future<Team> createTeam({required String name, String? description}) async {
    return await remoteClient.createTeam(name: name, description: description);
  }

  @override
  Future<Team> updateTeam(String id, {String? name, String? description}) async {
    return await remoteClient.updateTeam(id, name: name, description: description);
  }

  @override
  Future<void> deleteTeam(String id) async {
    return await remoteClient.deleteTeam(id);
  }
}
