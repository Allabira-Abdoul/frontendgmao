import 'package:drift/drift.dart' hide Component;
import '../app_database.dart';
import '../tables.dart';

part 'asset_dao.g.dart';

@DriftAccessor(tables: [Sites, Systems, Assets, Subsystems, Components, InventoryItems])
class AssetDao extends DatabaseAccessor<AppDatabase> with _$AssetDaoMixin {
  AssetDao(AppDatabase db) : super(db);

  // --- Read Operations (Offline Tree View) ---

  Future<List<Site>> getAllSites() {
    return select(sites).get();
  }

  Future<List<Asset>> getAllAssets() {
    return select(assets).get();
  }

  Future<List<System>> getSystemsForSite(String siteId) {
    return (select(systems)..where((tbl) => tbl.siteId.equals(siteId))).get();
  }

  Future<List<Asset>> getAssetsForSystem(String systemId) {
    return (select(assets)..where((tbl) => tbl.systemId.equals(systemId))).get();
  }

  Future<List<Subsystem>> getSubsystemsForAsset(String assetId) {
    return (select(subsystems)..where((tbl) => tbl.assetId.equals(assetId))).get();
  }

  Future<List<Component>> getComponentsForSubsystem(String subsystemId) {
    return (select(components)..where((tbl) => tbl.subsystemId.equals(subsystemId))).get();
  }

  Future<Asset?> getAssetById(String assetId) {
    return (select(assets)..where((tbl) => tbl.id.equals(assetId))).getSingleOrNull();
  }

  Future<InventoryItem?> getInventoryItemById(String itemId) {
    return (select(inventoryItems)..where((tbl) => tbl.id.equals(itemId))).getSingleOrNull();
  }

  Future<List<InventoryItem>> getAllInventoryItems() {
    return select(inventoryItems).get();
  }

  Future<void> consumeInventoryItem(String itemId, int amount) async {
    final item = await getInventoryItemById(itemId);
    if (item != null) {
      final newQuantity = (item.stockQuantity - amount).clamp(0, 9999999);
      await (update(inventoryItems)..where((tbl) => tbl.id.equals(itemId)))
          .write(InventoryItemsCompanion(stockQuantity: Value(newQuantity)));
    }
  }

  // --- Write Operations (Sync from API) ---

  Future<void> clearAllAssetData() async {
    await transaction(() async {
      await delete(components).go();
      await delete(subsystems).go();
      await delete(assets).go();
      await delete(systems).go();
      await delete(sites).go();
      await delete(inventoryItems).go();
    });
  }

  Future<void> insertSite(Site site) {
    return into(sites).insert(site, mode: InsertMode.insertOrReplace);
  }

  Future<void> insertSystem(System sys) {
    return into(systems).insert(sys, mode: InsertMode.insertOrReplace);
  }

  Future<void> insertAsset(Asset asset) {
    return into(assets).insert(asset, mode: InsertMode.insertOrReplace);
  }

  Future<void> insertSubsystem(Subsystem sub) {
    return into(subsystems).insert(sub, mode: InsertMode.insertOrReplace);
  }

  Future<void> insertComponent(Component comp) {
    return into(components).insert(comp, mode: InsertMode.insertOrReplace);
  }

  Future<void> insertInventoryItem(InventoryItem item) {
    return into(inventoryItems).insert(item, mode: InsertMode.insertOrReplace);
  }
}
