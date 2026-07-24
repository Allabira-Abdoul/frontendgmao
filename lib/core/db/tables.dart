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
  TextColumn get siteId => text().nullable()(); // Added for Multi-Tenant/Site Isolation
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

// ---------------------------------------------------------------------------
// ASSET HIERARCHY TABLES (5 Levels)
// ---------------------------------------------------------------------------

class Sites extends Table {
  TextColumn get id => text()(); // UUID as string
  TextColumn get name => text()();
  TextColumn get location => text().nullable()();
  TextColumn get description => text().nullable()();
  DateTimeColumn get createdAt => dateTime().nullable()();
  DateTimeColumn get updatedAt => dateTime().nullable()();

  @override
  Set<Column> get primaryKey => {id};
}

class Systems extends Table {
  TextColumn get id => text()(); // UUID as string
  TextColumn get siteId => text().references(Sites, #id)();
  TextColumn get name => text()();
  TextColumn get description => text().nullable()();
  TextColumn get status => text().withDefault(const Constant('OPERATIONAL'))();
  DateTimeColumn get createdAt => dateTime().nullable()();
  DateTimeColumn get updatedAt => dateTime().nullable()();

  @override
  Set<Column> get primaryKey => {id};
}

class Assets extends Table {
  TextColumn get id => text()(); // UUID as string
  TextColumn get systemId => text().references(Systems, #id)();
  TextColumn get name => text()();
  TextColumn get code => text().nullable()();
  TextColumn get model => text().nullable()();
  TextColumn get manufacturer => text().nullable()();
  TextColumn get status => text().withDefault(const Constant('OPERATIONAL'))();
  RealColumn get rulPercentage => real().withDefault(const Constant(100.0))();
  DateTimeColumn get createdAt => dateTime().nullable()();
  DateTimeColumn get updatedAt => dateTime().nullable()();

  @override
  Set<Column> get primaryKey => {id};
}

class Subsystems extends Table {
  TextColumn get id => text()(); // UUID as string
  TextColumn get assetId => text().references(Assets, #id)();
  TextColumn get name => text()();
  TextColumn get description => text().nullable()();
  TextColumn get criticality => text().withDefault(const Constant('MEDIUM'))();
  DateTimeColumn get createdAt => dateTime().nullable()();
  DateTimeColumn get updatedAt => dateTime().nullable()();

  @override
  Set<Column> get primaryKey => {id};
}

class InventoryItems extends Table {
  TextColumn get id => text()(); // UUID as string
  TextColumn get itemType => text()(); // 'SPARE_PART' or 'CONSUMABLE'
  TextColumn get partNumber => text()();
  TextColumn get name => text()();
  TextColumn get category => text().nullable()();
  IntColumn get stockQuantity => integer().withDefault(const Constant(0))();
  IntColumn get reorderPoint => integer().withDefault(const Constant(0))();
  IntColumn get supplierLeadTimeDays => integer().withDefault(const Constant(0))();
  TextColumn get unitOfMeasure => text().withDefault(const Constant('unit'))();
  DateTimeColumn get createdAt => dateTime().nullable()();
  DateTimeColumn get updatedAt => dateTime().nullable()();

  @override
  Set<Column> get primaryKey => {id};
}

class Components extends Table {
  TextColumn get id => text()(); // UUID as string
  TextColumn get subsystemId => text().references(Subsystems, #id)();
  TextColumn get inventoryItemId => text().references(InventoryItems, #id)();
  TextColumn get name => text()();
  TextColumn get serialNumber => text().nullable()();
  TextColumn get status => text().withDefault(const Constant('OPERATIONAL'))();
  DateTimeColumn get installedAt => dateTime().nullable()();
  DateTimeColumn get createdAt => dateTime().nullable()();
  DateTimeColumn get updatedAt => dateTime().nullable()();

  @override
  Set<Column> get primaryKey => {id};
}
