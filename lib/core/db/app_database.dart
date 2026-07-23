import 'dart:io';
import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:path_provider/path_provider.dart';
import 'package:path/path.dart' as p;
import 'package:sqlite3/sqlite3.dart';
import 'package:sqlite3_flutter_libs/sqlite3_flutter_libs.dart';
import 'tables.dart';

import 'daos/auth_dao.dart';
import 'daos/asset_dao.dart';

part 'app_database.g.dart';

@DriftDatabase(
  tables: [Users, Roles, RolePrivileges, Sites, Systems, Assets, Subsystems, Components, InventoryItems],
  daos: [AuthDao, AssetDao],
)
class AppDatabase extends _$AppDatabase {
  AppDatabase() : super(_openConnection());

  @override
  int get schemaVersion => 2; // Incremented for new Asset tables

  @override
  MigrationStrategy get migration => MigrationStrategy(
        onCreate: (Migrator m) {
          return m.createAll();
        },
        onUpgrade: (Migrator m, int from, int to) async {
          if (from < 2) {
            // Added Asset hierarchy tables in v2
            await m.createTable(sites);
            await m.createTable(systems);
            await m.createTable(assets);
            await m.createTable(subsystems);
            await m.createTable(components);
            await m.createTable(inventoryItems);
          }
        },
      );
}

LazyDatabase _openConnection() {
  return LazyDatabase(() async {
    final dbFolder = await getApplicationDocumentsDirectory();
    final file = File(p.join(dbFolder.path, 'gmao_offline.sqlite'));

    // Fix for older Android devices
    if (Platform.isAndroid) {
      await applyWorkaroundToOpenSqlite3OnOldAndroidVersions();
    }
    
    // Ensure sqlite3 bindings are active
    final cachebase = (await getTemporaryDirectory()).path;
    sqlite3.tempDirectory = cachebase;

    return NativeDatabase.createInBackground(file);
  });
}
