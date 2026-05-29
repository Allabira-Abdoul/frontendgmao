import 'package:flutter/material.dart';
import '../../../domain/models/user_profile.dart';
import '../../../domain/ports/user_repository_port.dart';

enum UserState { initial, loading, loaded, error }

class UserNotifier extends ChangeNotifier {
  final UserRepositoryPort _repository;

  UserNotifier({required UserRepositoryPort repository}) : _repository = repository;

  UserState _state = UserState.initial;
  UserState get state => _state;

  List<UserProfile> _users = [];
  List<UserProfile> get users => _users;

  List<Role> _roles = [];
  List<Role> get roles => _roles;

  List<Team> _teams = [];
  List<Team> get teams => _teams;

  List<String> _systemPrivileges = [];
  List<String> get systemPrivileges => _systemPrivileges;

  String? _errorMessage;
  String? get errorMessage => _errorMessage;

  Future<void> fetchAll() async {
    _state = UserState.loading;
    notifyListeners();

    try {
      final futures = await Future.wait([
        _repository.getUsers(),
        _repository.getRoles(),
        _repository.getTeams(),
        _repository.getSystemPrivileges().catchError((_) => <String>[]),
      ]);
      _users = futures[0] as List<UserProfile>;
      _roles = futures[1] as List<Role>;
      _teams = futures[2] as List<Team>;
      _systemPrivileges = futures[3] as List<String>;
      _state = UserState.loaded;
    } catch (e) {
      _errorMessage = e.toString();
      _state = UserState.error;
    } finally {
      notifyListeners();
    }
  }

  Future<void> createUser({
    required String email,
    required String fullName,
    required String roleId,
    String? teamId,
  }) async {
    final newUser = await _repository.createUser(
      email: email,
      fullName: fullName,
      roleId: roleId,
      teamId: teamId,
    );
    _users = [newUser, ..._users];
    notifyListeners();
  }

  Future<void> updateUser(
    String id, {
    String? fullName,
    String? status,
    String? roleId,
    String? teamId,
  }) async {
    final updatedUser = await _repository.updateUser(
      id,
      fullName: fullName,
      status: status,
      roleId: roleId,
      teamId: teamId,
    );
    final index = _users.indexWhere((u) => u.id == id);
    if (index != -1) {
      _users[index] = updatedUser;
      notifyListeners();
    }
  }

  Future<void> deleteUser(String id) async {
    await _repository.deleteUser(id);
    _users.removeWhere((u) => u.id == id);
    notifyListeners();
  }

  Future<void> createRole({required String name, required String description, required List<String> privileges}) async {
    final role = await _repository.createRole(name: name, description: description, privileges: privileges);
    _roles = [..._roles, role];
    notifyListeners();
  }

  Future<void> updateRole(String id, {String? name, String? description, List<String>? privileges}) async {
    final role = await _repository.updateRole(id, name: name, description: description, privileges: privileges);
    final index = _roles.indexWhere((r) => r.id == id);
    if (index != -1) {
      _roles[index] = role;
      notifyListeners();
    }
  }

  Future<void> deleteRole(String id) async {
    await _repository.deleteRole(id);
    _roles.removeWhere((r) => r.id == id);
    notifyListeners();
  }

  Future<void> createTeam({required String name, String? description}) async {
    final team = await _repository.createTeam(name: name, description: description);
    _teams = [..._teams, team];
    notifyListeners();
  }

  Future<void> updateTeam(String id, {String? name, String? description}) async {
    final team = await _repository.updateTeam(id, name: name, description: description);
    final index = _teams.indexWhere((t) => t.id == id);
    if (index != -1) {
      _teams[index] = team;
      notifyListeners();
    }
  }

  Future<void> deleteTeam(String id) async {
    await _repository.deleteTeam(id);
    _teams.removeWhere((t) => t.id == id);
    notifyListeners();
  }
}
