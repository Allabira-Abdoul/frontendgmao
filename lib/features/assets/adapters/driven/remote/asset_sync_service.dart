import 'dart:convert';
import 'package:frontend/core/network_client.dart';
import 'package:frontend/core/db/daos/asset_dao.dart';
import 'package:frontend/features/assets/domain/models/asset_dtos.dart';

class AssetSyncService {
  final NetworkClient networkClient;
  final AssetDao assetDao;

  AssetSyncService({
    required this.networkClient,
    required this.assetDao,
  });

  /// Fetches all sites and their complete hierarchy, saving it to offline SQLite.
  Future<void> syncHierarchy() async {
    // 1. Get all sites
    final response = await networkClient.get('/asset/sites');
    if (response.statusCode != 200) {
      throw Exception('Failed to fetch sites for sync');
    }

    final List<dynamic> sitesData = json.decode(response.body);
    
    // Clear old data to prevent orphans
    await assetDao.clearAllAssetData();

    // 2. For each site, fetch the full hierarchy and insert it
    for (var siteMap in sitesData) {
      final siteId = siteMap['id'] as String;
      
      final hierarchyResp = await networkClient.get('/asset/sites/$siteId/hierarchy');
      if (hierarchyResp.statusCode == 200) {
        final hierarchyData = json.decode(hierarchyResp.body) as Map<String, dynamic>;
        await _insertHierarchy(hierarchyData);
      }
    }
  }

  Future<void> _insertHierarchy(Map<String, dynamic> siteMap) async {
    final site = AssetDtos.parseSite(siteMap);
    await assetDao.insertSite(site);

    final systemsList = siteMap['systems'] as List<dynamic>? ?? [];
    for (var sysMap in systemsList) {
      final system = AssetDtos.parseSystem(sysMap);
      await assetDao.insertSystem(system);

      final assetsList = sysMap['assets'] as List<dynamic>? ?? [];
      for (var assetMap in assetsList) {
        final asset = AssetDtos.parseAsset(assetMap);
        await assetDao.insertAsset(asset);

        final subsysList = assetMap['subsystems'] as List<dynamic>? ?? [];
        for (var subMap in subsysList) {
          final subsystem = AssetDtos.parseSubsystem(subMap);
          await assetDao.insertSubsystem(subsystem);

          final compsList = subMap['components'] as List<dynamic>? ?? [];
          for (var compMap in compsList) {
            // Check if there's an embedded inventory item
            if (compMap['inventory_item'] != null) {
              final invItem = AssetDtos.parseInventoryItem(compMap['inventory_item']);
              await assetDao.insertInventoryItem(invItem);
            }

            final component = AssetDtos.parseComponent(compMap);
            await assetDao.insertComponent(component);
          }
        }
      }
    }
  }
}
