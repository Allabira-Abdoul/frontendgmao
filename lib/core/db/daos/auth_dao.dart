import 'package:drift/drift.dart';
import '../app_database.dart';
import '../tables.dart';

part 'auth_dao.g.dart';

@DriftAccessor(tables: [Users, Roles, RolePrivileges])
class AuthDao extends DatabaseAccessor<AppDatabase> with _$AuthDaoMixin {
  AuthDao(AppDatabase db) : super(db);

  // Save user locally for offline access
  Future<void> saveUser(User user) async {
    await into(users).insert(user, mode: InsertMode.insertOrReplace);
  }

  // Get the current user by ID
  Future<User?> getUserById(String id) {
    return (select(users)..where((t) => t.id.equals(id))).getSingleOrNull();
  }

  // Get all users
  Future<List<User>> getAllUsers() {
    return select(users).get();
  }

  // Save a role locally
  Future<void> saveRole(Role role) async {
    await into(roles).insert(role, mode: InsertMode.insertOrReplace);
  }

  // Save role privileges
  Future<void> saveRolePrivilege(RolePrivilege privilege) async {
    await into(rolePrivileges).insert(privilege, mode: InsertMode.insertOrReplace);
  }

  // Clear local auth data (on logout)
  Future<void> clearAuthData() async {
    await delete(users).go();
  }
}
