// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'asset_dao.dart';

// ignore_for_file: type=lint
mixin _$AssetDaoMixin on DatabaseAccessor<AppDatabase> {
  $SitesTable get sites => attachedDatabase.sites;
  $SystemsTable get systems => attachedDatabase.systems;
  $AssetsTable get assets => attachedDatabase.assets;
  $SubsystemsTable get subsystems => attachedDatabase.subsystems;
  $InventoryItemsTable get inventoryItems => attachedDatabase.inventoryItems;
  $ComponentsTable get components => attachedDatabase.components;
  AssetDaoManager get managers => AssetDaoManager(this);
}

class AssetDaoManager {
  final _$AssetDaoMixin _db;
  AssetDaoManager(this._db);
  $$SitesTableTableManager get sites =>
      $$SitesTableTableManager(_db.attachedDatabase, _db.sites);
  $$SystemsTableTableManager get systems =>
      $$SystemsTableTableManager(_db.attachedDatabase, _db.systems);
  $$AssetsTableTableManager get assets =>
      $$AssetsTableTableManager(_db.attachedDatabase, _db.assets);
  $$SubsystemsTableTableManager get subsystems =>
      $$SubsystemsTableTableManager(_db.attachedDatabase, _db.subsystems);
  $$InventoryItemsTableTableManager get inventoryItems =>
      $$InventoryItemsTableTableManager(
        _db.attachedDatabase,
        _db.inventoryItems,
      );
  $$ComponentsTableTableManager get components =>
      $$ComponentsTableTableManager(_db.attachedDatabase, _db.components);
}
