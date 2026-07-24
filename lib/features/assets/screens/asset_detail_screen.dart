import 'package:flutter/material.dart';
import 'package:get_it/get_it.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/theme.dart';
import '../../../../core/db/app_database.dart';
import '../../../../core/db/daos/asset_dao.dart';
import '../adapters/driving/state/asset_notifier.dart';
import '../dialogs/edit_asset_dialog.dart';
import '../dialogs/bulk_import_subsystems_dialog.dart';

class AssetDetailScreen extends StatefulWidget {
  final String assetId;

  const AssetDetailScreen({Key? key, required this.assetId}) : super(key: key);

  @override
  State<AssetDetailScreen> createState() => _AssetDetailScreenState();
}

class _AssetDetailScreenState extends State<AssetDetailScreen> {
  final AssetDao _assetDao = GetIt.I<AssetDao>();
  final AssetNotifier _notifier = GetIt.I<AssetNotifier>();

  Asset? _asset;
  System? _system;
  Site? _site;
  List<Subsystem> _subsystems = [];
  Map<String, List<Component>> _componentsBySubsystem = {};
  bool _isLoading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadAssetDetails();
  }

  Future<void> _loadAssetDetails() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });

    try {
      final asset = await _assetDao.getAssetById(widget.assetId);
      if (asset == null) {
        setState(() {
          _error = "Actif introuvable.";
          _isLoading = false;
        });
        return;
      }

      System? system;
      Site? site;
      if (asset.systemId.isNotEmpty) {
        final sysList = await _assetDao.getAllSites(); // fetch sites to get parent
        final systems = await _assetDao.getSystemsForSite(""); // fallback query
        // Find system directly
        final allSystems = await (_assetDao.select(_assetDao.systems)..where((tbl) => tbl.id.equals(asset.systemId))).getSingleOrNull();
        system = allSystems;
        if (system != null && system.siteId.isNotEmpty) {
          site = await (_assetDao.select(_assetDao.sites)..where((tbl) => tbl.id.equals(system!.siteId))).getSingleOrNull();
        }
      }

      final subsystems = await _assetDao.getSubsystemsForAsset(widget.assetId);
      final Map<String, List<Component>> compsMap = {};
      for (var sub in subsystems) {
        final comps = await _assetDao.getComponentsForSubsystem(sub.id);
        compsMap[sub.id] = comps;
      }

      setState(() {
        _asset = asset;
        _system = system;
        _site = site;
        _subsystems = subsystems;
        _componentsBySubsystem = compsMap;
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _error = "Erreur lors du chargement des détails: $e";
        _isLoading = false;
      });
    }
  }

  Color _getStatusColor(String status) {
    switch (status.toUpperCase()) {
      case 'OPERATIONAL':
        return AppTheme.primaryGreen;
      case 'MAINTENANCE':
      case 'IN_MAINTENANCE':
        return AppTheme.statusWarning;
      case 'DOWN':
      case 'OUT_OF_SERVICE':
        return AppTheme.statusCritical;
      default:
        return Colors.grey;
    }
  }

  String _formatStatusLabel(String status) {
    switch (status.toUpperCase()) {
      case 'OPERATIONAL':
        return 'OPÉRATIONNEL';
      case 'MAINTENANCE':
      case 'IN_MAINTENANCE':
        return 'EN MAINTENANCE';
      case 'DOWN':
      case 'OUT_OF_SERVICE':
        return 'HORS SERVICE';
      default:
        return status;
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: Text(_asset?.name ?? 'Détails de l\'Actif'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => context.pop(),
        ),
        actions: [
          if (_asset != null)
            ElevatedButton.icon(
              onPressed: () async {
                final result = await showDialog<bool>(
                  context: context,
                  builder: (context) => EditAssetDialog(asset: _asset!),
                );
                if (result == true) {
                  await _loadAssetDetails();
                  await _notifier.fetchAllAssets();
                }
              },
              icon: const Icon(Icons.edit, size: 16),
              label: const Text('Modifier'),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppTheme.primaryGreen,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
              ),
            ),
          const SizedBox(width: 8),
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _loadAssetDetails,
            tooltip: 'Rafraîchir',
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _error != null
              ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(_error!, style: const TextStyle(color: Colors.red, fontSize: 16)),
                      const SizedBox(height: 16),
                      ElevatedButton(
                        onPressed: _loadAssetDetails,
                        child: const Text('Réessayer'),
                      ),
                    ],
                  ),
                )
              : _buildContent(context),
    );
  }

  Widget _buildContent(BuildContext context) {
    final asset = _asset!;
    final statusColor = _getStatusColor(asset.status);
    final rul = asset.rulPercentage;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(20.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header Card (Glassmorphism style)
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: AppTheme.cardDark,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: Colors.white10),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.2),
                  blurRadius: 10,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            asset.name,
                            style: const TextStyle(
                              fontSize: 22,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Row(
                            children: [
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                                decoration: BoxDecoration(
                                  color: Colors.white.withOpacity(0.1),
                                  borderRadius: BorderRadius.circular(6),
                                ),
                                child: Text(
                                  asset.code ?? 'SANS CODE',
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w600,
                                    fontSize: 12,
                                    color: Colors.white70,
                                  ),
                                ),
                              ),
                              if (_site != null) ...[
                                const SizedBox(width: 8),
                                Icon(Icons.location_on, size: 14, color: AppTheme.primaryGreen),
                                const SizedBox(width: 4),
                                Text(
                                  _site!.name,
                                  style: const TextStyle(fontSize: 12, color: Colors.white70),
                                ),
                              ],
                            ],
                          ),
                        ],
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                      decoration: BoxDecoration(
                        color: statusColor.withOpacity(0.15),
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(color: statusColor.withOpacity(0.5)),
                      ),
                      child: Row(
                        children: [
                          Container(
                            width: 8,
                            height: 8,
                            decoration: BoxDecoration(
                              color: statusColor,
                              shape: BoxShape.circle,
                            ),
                          ),
                          const SizedBox(width: 8),
                          Text(
                            _formatStatusLabel(asset.status),
                            style: TextStyle(
                              color: statusColor,
                              fontWeight: FontWeight.bold,
                              fontSize: 13,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 20),
                const Divider(color: Colors.white10),
                const SizedBox(height: 12),

                // Health & RUL Progress Indicator
                Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              const Text(
                                'Indice de Santé (RUL estimé)',
                                style: TextStyle(fontSize: 13, color: Colors.white70),
                              ),
                              Text(
                                '${rul.toStringAsFixed(1)}%',
                                style: TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.bold,
                                  color: _getRulColor(rul),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          ClipRRect(
                            borderRadius: BorderRadius.circular(8),
                            child: LinearProgressIndicator(
                              value: (rul / 100.0).clamp(0.0, 1.0),
                              minHeight: 8,
                              backgroundColor: Colors.white10,
                              valueColor: AlwaysStoppedAnimation<Color>(_getRulColor(rul)),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),

          const SizedBox(height: 24),

          // Action Buttons
          Row(
            children: [
              Expanded(
                child: ElevatedButton.icon(
                  onPressed: () {
                    // Quick Action: Create Work Order for this Asset
                    context.push('/work-orders');
                  },
                  icon: const Icon(Icons.build),
                  label: const Text('Créer Bon de Travail'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppTheme.primaryGreen,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              ElevatedButton.icon(
                onPressed: () => context.push('/qr_scanner'),
                icon: const Icon(Icons.qr_code_scanner),
                label: const Text('Scanner'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppTheme.cardDark,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                    side: const BorderSide(color: Colors.white10),
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(height: 24),

          // Metadata Grid Cards
          const Text(
            'Caractéristiques Techniques',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.white),
          ),
          const SizedBox(height: 12),
          GridView.count(
            crossAxisCount: MediaQuery.of(context).size.width > 900 ? 4 : 2,
            crossAxisSpacing: 12,
            mainAxisSpacing: 12,
            childAspectRatio: 2.8,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            children: [
              _buildInfoTile('Fabricant', asset.manufacturer ?? 'N/A', Icons.precision_manufacturing),
              _buildInfoTile('Modèle', asset.model ?? 'N/A', Icons.category),
              _buildInfoTile('Système Parent', _system?.name ?? 'N/A', Icons.account_tree),
              _buildInfoTile('Localisation / Site', _site?.name ?? 'N/A', Icons.location_on),
            ],
          ),

          const SizedBox(height: 28),

          // Subsystems and Components List
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Sous-systèmes & Composants',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.white),
              ),
              Row(
                children: [
                  OutlinedButton.icon(
                    onPressed: () async {
                      final result = await showDialog<bool>(
                        context: context,
                        builder: (context) => BulkImportSubsystemsDialog(
                          targetAssetId: asset.id,
                          targetAssetCode: asset.code,
                          targetAssetName: asset.name,
                        ),
                      );
                      if (result == true) {
                        await _loadAssetDetails();
                      }
                    },
                    icon: const Icon(Icons.account_tree, size: 16),
                    label: const Text('Import Composants (CSV)'),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AppTheme.statusWarning,
                      side: const BorderSide(color: Colors.white24),
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Chip(
                    label: Text('${_subsystems.length} sous-systèmes'),
                    backgroundColor: Colors.white.withOpacity(0.08),
                    labelStyle: const TextStyle(fontSize: 12, color: Colors.white70),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 12),

          if (_subsystems.isEmpty)
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: AppTheme.cardDark,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.white10),
              ),
              child: const Center(
                child: Text(
                  'Aucun sous-système enregistré pour cet actif.',
                  style: TextStyle(color: Colors.white54),
                ),
              ),
            )
          else
            ListView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: _subsystems.length,
              itemBuilder: (context, index) {
                final sub = _subsystems[index];
                final comps = _componentsBySubsystem[sub.id] ?? [];
                return _buildSubsystemCard(sub, comps);
              },
            ),
        ],
      ),
    );
  }

  Color _getRulColor(double rul) {
    if (rul >= 75) return AppTheme.primaryGreen;
    if (rul >= 40) return AppTheme.statusWarning;
    return AppTheme.statusCritical;
  }

  Widget _buildInfoTile(String title, String value, IconData icon) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppTheme.cardDark,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.white10),
      ),
      child: Row(
        children: [
          Icon(icon, size: 20, color: AppTheme.primaryGreen),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(title, style: const TextStyle(fontSize: 11, color: Colors.white54)),
                const SizedBox(height: 2),
                Text(
                  value,
                  style: const TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: Colors.white),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSubsystemCard(Subsystem sub, List<Component> components) {
    final criticalityColor = sub.criticality == 'HIGH'
        ? AppTheme.statusCritical
        : sub.criticality == 'MEDIUM'
            ? AppTheme.statusWarning
            : AppTheme.statusInfo;

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: AppTheme.cardDark,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.white10),
      ),
      child: ExpansionTile(
        leading: Icon(Icons.build_circle, color: criticalityColor),
        title: Text(sub.name, style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.white)),
        subtitle: Text('Criticité: ${sub.criticality}', style: TextStyle(fontSize: 12, color: criticalityColor)),
        children: [
          if (components.isEmpty)
            const Padding(
              padding: EdgeInsets.all(12.0),
              child: Text('Aucun composant installé.', style: TextStyle(fontSize: 12, color: Colors.white54)),
            )
          else
            Column(
              children: components.map((comp) {
                return ListTile(
                  dense: true,
                  leading: const Icon(Icons.settings, size: 18, color: Colors.white54),
                  title: Text(comp.name, style: const TextStyle(fontSize: 13, color: Colors.white)),
                  subtitle: Text('S/N: ${comp.serialNumber ?? "Non renseigné"} - Statut: ${comp.status}',
                      style: const TextStyle(fontSize: 11, color: Colors.white54)),
                  trailing: Icon(Icons.check_circle, size: 16, color: _getStatusColor(comp.status)),
                );
              }).toList(),
            ),
        ],
      ),
    );
  }
}
