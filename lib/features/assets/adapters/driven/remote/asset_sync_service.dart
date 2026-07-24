import 'dart:convert';
import '../../../../../core/network_client.dart';
import '../../../../../core/db/daos/asset_dao.dart';
import '../../../domain/models/asset_dtos.dart';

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

  /// Creates a new system under a site on the remote backend and updates local DB.
  Future<Map<String, dynamic>> createSystem(String siteId, String name, String description) async {
    final response = await networkClient.post(
      '/asset/systems',
      data: {
        'site_id': siteId,
        'name': name,
        'description': description,
      },
    );

    if (response.statusCode != 201 && response.statusCode != 200) {
      final body = json.decode(response.body);
      throw Exception(body['error'] ?? 'Échec de la création du système');
    }

    final systemData = json.decode(response.body) as Map<String, dynamic>;
    final system = AssetDtos.parseSystem(systemData);
    await assetDao.insertSystem(system);
    return systemData;
  }

  /// Creates a new asset on the remote backend and inserts it into local DB.
  Future<Map<String, dynamic>> createAsset({
    required String systemId,
    required String name,
    String? code,
    String? model,
    String? manufacturer,
  }) async {
    final response = await networkClient.post(
      '/asset/assets',
      data: {
        'system_id': systemId,
        'name': name,
        'code': code ?? '',
        'model': model ?? '',
        'manufacturer': manufacturer ?? '',
      },
    );

    if (response.statusCode != 201 && response.statusCode != 200) {
      final body = json.decode(response.body);
      throw Exception(body['error'] ?? 'Échec de la création de l\'équipement');
    }

    final assetData = json.decode(response.body) as Map<String, dynamic>;
    final asset = AssetDtos.parseAsset(assetData);
    await assetDao.insertAsset(asset);
    return assetData;
  }

  /// Updates an existing asset on the remote backend and updates local DB.
  Future<Map<String, dynamic>> updateAsset(
    String assetId, {
    String? name,
    String? code,
    String? model,
    String? manufacturer,
    String? status,
  }) async {
    final body = <String, dynamic>{};
    if (name != null) body['name'] = name;
    if (code != null) body['code'] = code;
    if (model != null) body['model'] = model;
    if (manufacturer != null) body['manufacturer'] = manufacturer;
    if (status != null) body['status'] = status;

    final response = await networkClient.put('/asset/assets/$assetId', data: body);

    if (response.statusCode != 200) {
      final resBody = json.decode(response.body);
      throw Exception(resBody['error'] ?? 'Échec de la modification de l\'équipement');
    }

    final assetData = json.decode(response.body) as Map<String, dynamic>;
    final asset = AssetDtos.parseAsset(assetData);
    await assetDao.insertAsset(asset);
    return assetData;
  }

  /// Creates a new subsystem for an asset on remote backend and updates local DB.
  Future<Map<String, dynamic>> createSubsystem({
    required String assetId,
    required String name,
    String? description,
    String? criticality,
  }) async {
    final response = await networkClient.post(
      '/asset/subsystems',
      data: {
        'asset_id': assetId,
        'name': name,
        'description': description ?? '',
        'criticality': criticality ?? 'MEDIUM',
      },
    );

    if (response.statusCode != 201 && response.statusCode != 200) {
      final body = json.decode(response.body);
      throw Exception(body['error'] ?? 'Échec de la création du sous-système');
    }

    final subData = json.decode(response.body) as Map<String, dynamic>;
    final subsystem = AssetDtos.parseSubsystem(subData);
    await assetDao.insertSubsystem(subsystem);
    return subData;
  }

  /// Creates a new component under a subsystem on remote backend and updates local DB.
  Future<Map<String, dynamic>> createComponent({
    required String subsystemId,
    required String name,
    String? serialNumber,
    String? inventoryItemId,
  }) async {
    final Map<String, dynamic> data = {
      'subsystem_id': subsystemId,
      'name': name,
      'serial_number': serialNumber ?? '',
    };
    if (inventoryItemId != null && inventoryItemId.isNotEmpty && inventoryItemId != '00000000-0000-0000-0000-000000000000') {
      data['inventory_item_id'] = inventoryItemId;
    }

    final response = await networkClient.post('/asset/components', data: data);

    if (response.statusCode != 201 && response.statusCode != 200) {
      final body = json.decode(response.body);
      throw Exception(body['error'] ?? 'Échec de la création du composant');
    }

    final compData = json.decode(response.body) as Map<String, dynamic>;
    final component = AssetDtos.parseComponent(compData);
    await assetDao.insertComponent(component);
    return compData;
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
