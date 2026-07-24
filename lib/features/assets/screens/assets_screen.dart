import 'package:flutter/material.dart';
import 'package:get_it/get_it.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/theme.dart';
import '../../../../core/state/view_state.dart';
import '../adapters/driving/state/asset_notifier.dart';
import '../../../../core/db/app_database.dart';
import '../dialogs/create_asset_dialog.dart';
import '../dialogs/bulk_import_asset_dialog.dart';

class AssetsScreen extends StatefulWidget {
  const AssetsScreen({Key? key}) : super(key: key);

  @override
  _AssetsScreenState createState() => _AssetsScreenState();
}

class _AssetsScreenState extends State<AssetsScreen> {
  late final AssetNotifier _notifier;
  final TextEditingController _searchController = TextEditingController();

  String _searchQuery = '';
  String? _selectedSiteId;

  @override
  void initState() {
    super.initState();
    _notifier = GetIt.I<AssetNotifier>();
    _searchController.addListener(_onSearchChanged);
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      await _notifier.loadOfflineData();
      await _notifier.fetchAllAssets();
      if (_notifier.sites.isNotEmpty) {
        setState(() {
          _selectedSiteId = _notifier.sites.first.id;
        });
        _notifier.loadSystems(_notifier.sites.first.id);
      }
    });
  }

  @override
  void dispose() {
    _searchController.removeListener(_onSearchChanged);
    _searchController.dispose();
    super.dispose();
  }

  void _onSearchChanged() {
    setState(() {
      _searchQuery = _searchController.text.trim().toLowerCase();
    });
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

  Color _getRulColor(double rul) {
    if (rul >= 75) return AppTheme.primaryGreen;
    if (rul >= 40) return AppTheme.statusWarning;
    return AppTheme.statusCritical;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Explorateur d\'Actifs'),
        actions: [
          OutlinedButton.icon(
            onPressed: () async {
              final result = await showDialog<bool>(
                context: context,
                builder: (context) => BulkImportAssetDialog(
                  availableSites: _notifier.sites,
                  initialSiteId: _selectedSiteId,
                ),
              );
              if (result == true) {
                await _notifier.fetchAllAssets();
              }
            },
            icon: const Icon(Icons.file_upload, size: 16),
            label: const Text('Import Actifs (CSV)'),
            style: OutlinedButton.styleFrom(
              foregroundColor: Colors.white,
              side: const BorderSide(color: Colors.white24),
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            ),
          ),
          const SizedBox(width: 8),
          ElevatedButton.icon(
            onPressed: () async {
              final result = await showDialog<bool>(
                context: context,
                builder: (context) => CreateAssetDialog(
                  availableSites: _notifier.sites,
                  initialSiteId: _selectedSiteId,
                ),
              );
              if (result == true) {
                await _notifier.fetchAllAssets();
              }
            },
            icon: const Icon(Icons.add, size: 16),
            label: const Text('Nouvel Actif'),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppTheme.primaryGreen,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
            ),
          ),
          const SizedBox(width: 8),
          IconButton(
            icon: const Icon(Icons.sync),
            tooltip: 'Synchroniser',
            onPressed: () async {
              await _notifier.syncFromCloud();
              await _notifier.fetchAllAssets();
            },
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: ListenableBuilder(
        listenable: _notifier,
        builder: (context, child) {
          if (_notifier.state == ViewState.loading) {
            return const Center(child: CircularProgressIndicator());
          }
          if (_notifier.state == ViewState.error) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(_notifier.errorMessage ?? 'Erreur', style: const TextStyle(color: Colors.red)),
                  const SizedBox(height: 16),
                  ElevatedButton(
                    onPressed: () => _notifier.loadOfflineData(),
                    child: const Text('Réessayer'),
                  )
                ],
              ),
            );
          }

          if (_notifier.sites.isEmpty) {
            return const Center(child: Text('Aucun actif. Veuillez synchroniser.'));
          }

          final sites = _notifier.sites;
          final isMultiSite = sites.length > 1;

          // Filter assets based on search query & site selection
          final filteredAssets = _notifier.allAssets.where((asset) {
            final matchesQuery = _searchQuery.isEmpty ||
                asset.name.toLowerCase().contains(_searchQuery) ||
                (asset.code != null && asset.code!.toLowerCase().contains(_searchQuery)) ||
                (asset.manufacturer != null && asset.manufacturer!.toLowerCase().contains(_searchQuery)) ||
                (asset.model != null && asset.model!.toLowerCase().contains(_searchQuery));

            return matchesQuery;
          }).toList();

          return Column(
            children: [
              // Top Filters Header Card
              Container(
                padding: const EdgeInsets.all(16),
                decoration: const BoxDecoration(
                  color: AppTheme.cardDark,
                  border: Border(bottom: BorderSide(color: Colors.white10)),
                ),
                child: Column(
                  children: [
                    Row(
                      children: [
                        // Search Bar
                        Expanded(
                          child: TextField(
                            controller: _searchController,
                            decoration: InputDecoration(
                              hintText: 'Rechercher un actif par nom, code, modèle...',
                              hintStyle: const TextStyle(color: Colors.white38, fontSize: 14),
                              prefixIcon: const Icon(Icons.search, color: Colors.white54),
                              suffixIcon: _searchQuery.isNotEmpty
                                  ? IconButton(
                                      icon: const Icon(Icons.clear, color: Colors.white54),
                                      onPressed: () => _searchController.clear(),
                                    )
                                  : null,
                              filled: true,
                              fillColor: Colors.black.withOpacity(0.2),
                              contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(10),
                                borderSide: const BorderSide(color: Colors.white10),
                              ),
                              enabledBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(10),
                                borderSide: const BorderSide(color: Colors.white10),
                              ),
                              focusedBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(10),
                                borderSide: BorderSide(color: AppTheme.primaryGreen.withOpacity(0.5)),
                              ),
                            ),
                          ),
                        ),

                        const SizedBox(width: 12),

                        // Site Filter (Dropdown if SuperAdmin / Multi-site, Badge if single assigned site)
                        if (isMultiSite)
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 12),
                            decoration: BoxDecoration(
                              color: Colors.black.withOpacity(0.2),
                              borderRadius: BorderRadius.circular(10),
                              border: Border.all(color: Colors.white10),
                            ),
                            child: DropdownButtonHideUnderline(
                              child: DropdownButton<String?>(
                                value: _selectedSiteId,
                                hint: const Text('Tous les sites', style: TextStyle(color: Colors.white70)),
                                dropdownColor: AppTheme.cardDark,
                                items: [
                                  const DropdownMenuItem<String?>(
                                    value: null,
                                    child: Text('Tous les sites', style: TextStyle(color: Colors.white)),
                                  ),
                                  ...sites.map((site) {
                                    return DropdownMenuItem<String?>(
                                      value: site.id,
                                      child: Text(site.name, style: const TextStyle(color: Colors.white)),
                                    );
                                  }).toList(),
                                ],
                                onChanged: (value) {
                                  setState(() {
                                    _selectedSiteId = value;
                                  });
                                },
                              ),
                            ),
                          )
                        else
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                            decoration: BoxDecoration(
                              color: AppTheme.primaryGreen.withOpacity(0.15),
                              borderRadius: BorderRadius.circular(10),
                              border: Border.all(color: AppTheme.primaryGreen.withOpacity(0.3)),
                            ),
                            child: Row(
                              children: [
                                Icon(Icons.location_city, size: 18, color: AppTheme.primaryGreen),
                                const SizedBox(width: 8),
                                Text(
                                  sites.first.name,
                                  style: TextStyle(
                                    color: AppTheme.primaryGreen,
                                    fontWeight: FontWeight.bold,
                                    fontSize: 13,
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

              // Asset Cards Grid / List
              Expanded(
                child: filteredAssets.isEmpty
                    ? Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Icon(Icons.inventory_2_outlined, size: 48, color: Colors.white24),
                            const SizedBox(height: 12),
                            Text(
                              _searchQuery.isNotEmpty
                                  ? 'Aucun actif ne correspond à "${_searchQuery}"'
                                  : 'Aucun actif trouvé.',
                              style: const TextStyle(color: Colors.white54, fontSize: 14),
                            ),
                          ],
                        ),
                      )
                    : RefreshIndicator(
                        onRefresh: () async {
                          await _notifier.syncFromCloud();
                          await _notifier.fetchAllAssets();
                        },
                        child: GridView.builder(
                          padding: const EdgeInsets.all(16),
                          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: MediaQuery.of(context).size.width > 1200
                                ? 3
                                : MediaQuery.of(context).size.width > 750
                                    ? 2
                                    : 1,
                            crossAxisSpacing: 16,
                            mainAxisSpacing: 16,
                            mainAxisExtent: 160,
                          ),
                          itemCount: filteredAssets.length,
                          itemBuilder: (context, index) {
                            final asset = filteredAssets[index];
                            return _buildAssetCard(context, asset);
                          },
                        ),
                      ),
              ),
            ],
          );
        },
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => context.push('/qr_scanner'),
        icon: const Icon(Icons.qr_code_scanner),
        label: const Text('Scanner QR'),
        backgroundColor: AppTheme.primaryGreen,
      ),
    );
  }

  Widget _buildAssetCard(BuildContext context, Asset asset) {
    final statusColor = _getStatusColor(asset.status);
    final rulColor = _getRulColor(asset.rulPercentage);

    return InkWell(
      onTap: () {
        // Navigate to dedicated Asset Detail Screen
        context.push('/assets/${asset.id}');
      },
      borderRadius: BorderRadius.circular(14),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppTheme.cardDark,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: Colors.white10),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.15),
              blurRadius: 6,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            // Top Row: Code & Status
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.08),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Text(
                    asset.code ?? 'NO-CODE',
                    style: const TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.bold,
                      color: Colors.white70,
                    ),
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: statusColor.withOpacity(0.15),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: statusColor.withOpacity(0.4)),
                  ),
                  child: Text(
                    asset.status,
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.bold,
                      color: statusColor,
                    ),
                  ),
                ),
              ],
            ),

            // Middle: Asset Name & Model
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  asset.name,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 2),
                Text(
                  '${asset.manufacturer ?? "GSE"} ${asset.model != null ? "- ${asset.model}" : ""}',
                  style: const TextStyle(fontSize: 12, color: Colors.white54),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),

            // Bottom: RUL Progress Bar & Arrow Icon
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text('Santé (RUL)', style: TextStyle(fontSize: 11, color: Colors.white54)),
                          Text(
                            '${asset.rulPercentage.toStringAsFixed(0)}%',
                            style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: rulColor),
                          ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(4),
                        child: LinearProgressIndicator(
                          value: (asset.rulPercentage / 100.0).clamp(0.0, 1.0),
                          minHeight: 5,
                          backgroundColor: Colors.white10,
                          valueColor: AlwaysStoppedAnimation<Color>(rulColor),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                Icon(Icons.chevron_right, color: AppTheme.primaryGreen, size: 20),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
