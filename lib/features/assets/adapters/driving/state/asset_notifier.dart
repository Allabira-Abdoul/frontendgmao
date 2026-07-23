import 'package:flutter/material.dart';
import '../../../../../core/db/app_database.dart';
import '../../../../../core/db/daos/asset_dao.dart';
import '../../../../../core/state/view_state.dart';
import '../../driven/remote/asset_sync_service.dart';

class AssetNotifier extends ChangeNotifier {
  final AssetDao assetDao;
  final AssetSyncService syncService;

  AssetNotifier({
    required this.assetDao,
    required this.syncService,
  });

  ViewState _state = ViewState.initial;
  ViewState get state => _state;

  String? _errorMessage;
  String? get errorMessage => _errorMessage;

  List<Site> _sites = [];
  List<Site> get sites => _sites;

  List<Asset> _allAssets = [];
  List<Asset> get allAssets => _allAssets;

  Future<void> fetchAllAssets() async {
    _allAssets = await assetDao.getAllAssets();
    notifyListeners();
  }

  List<InventoryItem> _inventoryItems = [];
  List<InventoryItem> get inventoryItems => _inventoryItems;

  Future<void> loadInventoryItems() async {
    _inventoryItems = await assetDao.getAllInventoryItems();
    notifyListeners();
  }

  Future<void> consumeItem(String itemId, int amount) async {
    await assetDao.consumeInventoryItem(itemId, amount);
    await loadInventoryItems(); // refresh the list
  }

  // Caches for lazy loading the tree
  final Map<String, List<System>> _systemsBySite = {};
  final Map<String, List<Asset>> _assetsBySystem = {};
  final Map<String, List<Subsystem>> _subsystemsByAsset = {};
  final Map<String, List<Component>> _componentsBySubsystem = {};

  Future<void> loadOfflineData() async {
    _state = ViewState.loading;
    notifyListeners();

    try {
      _sites = await assetDao.getAllSites();
      _state = ViewState.loaded;
    } catch (e) {
      _errorMessage = 'Erreur de chargement hors-ligne : $e';
      _state = ViewState.error;
    } finally {
      notifyListeners();
    }
  }

  Future<void> syncFromCloud() async {
    _state = ViewState.loading;
    notifyListeners();

    try {
      await syncService.syncHierarchy();
      await loadOfflineData(); // Reload UI from local DB after sync
    } catch (e) {
      _errorMessage = 'Échec de la synchronisation : $e';
      _state = ViewState.error;
      notifyListeners();
    }
  }

  // --- Lazy Loading Methods for Tree View ---

  List<System>? getSystems(String siteId) => _systemsBySite[siteId];
  Future<void> loadSystems(String siteId) async {
    if (_systemsBySite.containsKey(siteId)) return;
    final sys = await assetDao.getSystemsForSite(siteId);
    _systemsBySite[siteId] = sys;
    notifyListeners();
  }

  List<Asset>? getAssets(String systemId) => _assetsBySystem[systemId];
  Future<void> loadAssets(String systemId) async {
    if (_assetsBySystem.containsKey(systemId)) return;
    final ast = await assetDao.getAssetsForSystem(systemId);
    _assetsBySystem[systemId] = ast;
    notifyListeners();
  }

  List<Subsystem>? getSubsystems(String assetId) => _subsystemsByAsset[assetId];
  Future<void> loadSubsystems(String assetId) async {
    if (_subsystemsByAsset.containsKey(assetId)) return;
    final subs = await assetDao.getSubsystemsForAsset(assetId);
    _subsystemsByAsset[assetId] = subs;
    notifyListeners();
  }

  List<Component>? getComponents(String subsystemId) => _componentsBySubsystem[subsystemId];
  Future<void> loadComponents(String subsystemId) async {
    if (_componentsBySubsystem.containsKey(subsystemId)) return;
    final comps = await assetDao.getComponentsForSubsystem(subsystemId);
    _componentsBySubsystem[subsystemId] = comps;
    notifyListeners();
  }

  Future<Asset?> scanAssetByCodeOrId(String codeOrId) async {
    // For simplicity, we assume the QR code contains the Asset ID.
    // Real-world scenarios might use the 'code' field. We try ID first.
    final asset = await assetDao.getAssetById(codeOrId);
    return asset;
  }
}
