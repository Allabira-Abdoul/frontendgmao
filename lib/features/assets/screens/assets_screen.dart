import 'package:flutter/material.dart';
import 'package:get_it/get_it.dart';
import '../../../../core/theme.dart';
import '../../../../core/state/view_state.dart';
import '../adapters/driving/state/asset_notifier.dart';
import '../../../../core/db/app_database.dart';
import 'package:go_router/go_router.dart';

class AssetsScreen extends StatefulWidget {
  const AssetsScreen({Key? key}) : super(key: key);

  @override
  _AssetsScreenState createState() => _AssetsScreenState();
}

class _AssetsScreenState extends State<AssetsScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      GetIt.I<AssetNotifier>().loadOfflineData();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.backgroundLight,
      appBar: AppBar(
        title: const Text('Explorateur d\'Actifs'),
        actions: [
          IconButton(
            icon: const Icon(Icons.sync),
            tooltip: 'Synchroniser',
            onPressed: () {
              GetIt.I<AssetNotifier>().syncFromCloud();
            },
          ),
        ],
      ),
      body: ListenableBuilder(
        listenable: GetIt.I<AssetNotifier>(),
        builder: (context, child) {
          final notifier = GetIt.I<AssetNotifier>();
          if (notifier.state == ViewState.loading) {
            return const Center(child: CircularProgressIndicator());
          }
          if (notifier.state == ViewState.error) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(notifier.errorMessage ?? 'Erreur', style: const TextStyle(color: Colors.red)),
                  const SizedBox(height: 16),
                  ElevatedButton(
                    onPressed: () => notifier.loadOfflineData(),
                    child: const Text('Réessayer'),
                  )
                ],
              ),
            );
          }

          if (notifier.sites.isEmpty) {
            return const Center(child: Text('Aucun actif. Veuillez synchroniser.'));
          }

          return RefreshIndicator(
            onRefresh: () => notifier.syncFromCloud(),
            child: ListView.builder(
              itemCount: notifier.sites.length,
              itemBuilder: (context, index) {
                final site = notifier.sites[index];
                return _buildSiteNode(context, notifier, site);
              },
            ),
          );
        },
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          // Naviguer vers l'écran scanner
          context.push('/qr_scanner');
        },
        icon: const Icon(Icons.qr_code_scanner),
        label: const Text('Scanner'),
      ),
    );
  }

  Widget _buildSiteNode(BuildContext context, AssetNotifier notifier, Site site) {
    return ExpansionTile(
      leading: const Icon(Icons.location_city, color: AppTheme.primaryGreen),
      title: Text(site.name, style: const TextStyle(fontWeight: FontWeight.bold)),
      subtitle: Text('Site - ${site.location ?? ""}'),
      onExpansionChanged: (expanded) {
        if (expanded) notifier.loadSystems(site.id);
      },
      children: [
        Builder(
          builder: (context) {
            final systems = notifier.getSystems(site.id);
            if (systems == null) return const Padding(padding: EdgeInsets.all(8.0), child: CircularProgressIndicator());
            if (systems.isEmpty) return const Padding(padding: EdgeInsets.all(8.0), child: Text('Aucun système'));
            return Column(
              children: systems.map((sys) => _buildSystemNode(context, notifier, sys)).toList(),
            );
          },
        ),
      ],
    );
  }

  Widget _buildSystemNode(BuildContext context, AssetNotifier notifier, System sys) {
    return Padding(
      padding: const EdgeInsets.only(left: 16.0),
      child: ExpansionTile(
        leading: const Icon(Icons.domain, color: AppTheme.statusInfo),
        title: Text(sys.name, style: const TextStyle(fontWeight: FontWeight.w600)),
        subtitle: Text('Système - ${sys.status}'),
        onExpansionChanged: (expanded) {
          if (expanded) notifier.loadAssets(sys.id);
        },
        children: [
          Builder(
            builder: (context) {
              final assets = notifier.getAssets(sys.id);
              if (assets == null) return const Padding(padding: EdgeInsets.all(8.0), child: CircularProgressIndicator());
              if (assets.isEmpty) return const Padding(padding: EdgeInsets.all(8.0), child: Text('Aucun actif'));
              return Column(
                children: assets.map((asset) => _buildAssetNode(context, notifier, asset)).toList(),
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildAssetNode(BuildContext context, AssetNotifier notifier, Asset asset) {
    return Padding(
      padding: const EdgeInsets.only(left: 16.0),
      child: ExpansionTile(
        leading: const Icon(Icons.directions_car, color: AppTheme.statusWarning),
        title: Text(asset.name, style: const TextStyle(fontWeight: FontWeight.w500)),
        subtitle: Text('${asset.code ?? "N/A"} - ${asset.status}'),
        onExpansionChanged: (expanded) {
          if (expanded) notifier.loadSubsystems(asset.id);
        },
        children: [
          Builder(
            builder: (context) {
              final subsystems = notifier.getSubsystems(asset.id);
              if (subsystems == null) return const Padding(padding: EdgeInsets.all(8.0), child: CircularProgressIndicator());
              if (subsystems.isEmpty) return const Padding(padding: EdgeInsets.all(8.0), child: Text('Aucun sous-système'));
              return Column(
                children: subsystems.map((sub) => _buildSubsystemNode(context, notifier, sub)).toList(),
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildSubsystemNode(BuildContext context, AssetNotifier notifier, Subsystem sub) {
    return Padding(
      padding: const EdgeInsets.only(left: 16.0),
      child: ExpansionTile(
        leading: const Icon(Icons.build_circle, color: Colors.orange),
        title: Text(sub.name),
        subtitle: Text('Critique: ${sub.criticality}'),
        onExpansionChanged: (expanded) {
          if (expanded) notifier.loadComponents(sub.id);
        },
        children: [
          Builder(
            builder: (context) {
              final components = notifier.getComponents(sub.id);
              if (components == null) return const Padding(padding: EdgeInsets.all(8.0), child: CircularProgressIndicator());
              if (components.isEmpty) return const Padding(padding: EdgeInsets.all(8.0), child: Text('Aucun composant'));
              return Column(
                children: components.map((comp) => _buildComponentNode(context, comp)).toList(),
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildComponentNode(BuildContext context, Component comp) {
    return Padding(
      padding: const EdgeInsets.only(left: 48.0, top: 4.0, bottom: 4.0),
      child: ListTile(
        leading: const Icon(Icons.settings, size: 20, color: Colors.grey),
        title: Text(comp.name, style: const TextStyle(fontSize: 14)),
        subtitle: Text('S/N: ${comp.serialNumber ?? "N/A"} - ${comp.status}', style: const TextStyle(fontSize: 12)),
        dense: true,
      ),
    );
  }
}
