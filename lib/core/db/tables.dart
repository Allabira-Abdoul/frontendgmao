import 'package:drift/drift.dart';

// Represents the roles table in Drift, matching the backend PostgreSQL model
class Roles extends Table {
  TextColumn get id => text()(); // UUID as string
  TextColumn get name => text().unique()();
  TextColumn get description => text().nullable()();
  DateTimeColumn get createdAt => dateTime().nullable()();
  DateTimeColumn get updatedAt => dateTime().nullable()();

  @override
  Set<Column> get primaryKey => {id};
}

// Represents the users table in Drift with Single Table Inheritance (STI) support
class Users extends Table {
  TextColumn get id => text()(); // UUID as string
  TextColumn get userType => text()(); // SUPERADMIN, TECHNICIAN, SUPERVISOR, VIEWER
  TextColumn get fullName => text()();
  TextColumn get email => text().unique()();
  BoolColumn get mustChangePassword => boolean().withDefault(const Constant(false))();
  TextColumn get status => text().withDefault(const Constant('ACTIVE'))();
  TextColumn get roleId => text().references(Roles, #id)();
  TextColumn get teamId => text().nullable()();
  TextColumn get location => text().nullable()();
  DateTimeColumn get createdAt => dateTime().nullable()();
  DateTimeColumn get updatedAt => dateTime().nullable()();

  @override
  Set<Column> get primaryKey => {id};
}

// Represents the role privileges
class RolePrivileges extends Table {
  TextColumn get roleId => text().references(Roles, #id)();
  TextColumn get privilege => text()();

  @override
  Set<Column> get primaryKey => {roleId, privilege};
}
