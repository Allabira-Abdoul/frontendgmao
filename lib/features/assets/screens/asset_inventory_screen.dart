import 'package:flutter/material.dart';
import 'package:get_it/get_it.dart';
import 'package:intl/intl.dart';

import 'package:frontend/core/theme.dart';
import 'package:frontend/core/widgets/error_retry_widget.dart';
import 'package:frontend/features/assets/domain/models/asset.dart';
import 'package:frontend/features/assets/adapters/driving/state/asset_notifier.dart';

class AssetInventoryScreen extends StatefulWidget {
  const AssetInventoryScreen({super.key});

  @override
  State<AssetInventoryScreen> createState() => _AssetInventoryScreenState();
}

class _AssetInventoryScreenState extends State<AssetInventoryScreen> {
  late final AssetNotifier _notifier;

  @override
  void initState() {
    super.initState();
    _notifier = GetIt.I<AssetNotifier>();
    _notifier.addListener(_onChanged);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_notifier.state == AssetState.initial) {
        _notifier.fetchAssets();
      }
    });
  }

  void _onChanged() {
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    _notifier.removeListener(_onChanged);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDesktop = MediaQuery.of(context).size.width >= 800;

    return Scaffold(
      appBar: isDesktop ? _buildDesktopTopBar(theme) : null,
      body: Padding(
        padding: EdgeInsets.all(isDesktop ? 32.0 : 16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildHeader(theme, isDesktop),
            const SizedBox(height: 24),
            _buildFilterBar(theme, isDesktop),
            const SizedBox(height: 16),
            Expanded(
              child: Card(
                child: _buildContent(theme, isDesktop),
              ),
            ),
          ],
        ),
      ),
    );
  }

  PreferredSizeWidget _buildDesktopTopBar(ThemeData theme) {
    return AppBar(
      backgroundColor: theme.scaffoldBackgroundColor,
      title: SizedBox(
        width: 400,
        child: TextField(
          decoration: InputDecoration(
            hintText: 'Search by name or code...',
            prefixIcon: const Icon(Icons.search),
            filled: true,
            fillColor: theme.cardTheme.color,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: BorderSide.none,
            ),
          ),
        ),
      ),
      actions: [
        IconButton(icon: const Icon(Icons.notifications_none), onPressed: () {}),
        IconButton(icon: const Icon(Icons.settings_outlined), onPressed: () {}),
        const Padding(
          padding: EdgeInsets.symmetric(horizontal: 16.0),
          child: CircleAvatar(
            backgroundColor: AppTheme.primaryOrange,
            child: Icon(Icons.person, color: Colors.white),
          ),
        ),
      ],
    );
  }

  Widget _buildHeader(ThemeData theme, bool isDesktop) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Asset Inventory',
                style: theme.textTheme.headlineMedium,
              ),
              const SizedBox(height: 4),
              Text(
                'Manage and track all facility assets across terminals.',
                style: theme.textTheme.bodyMedium,
              ),
            ],
          ),
        ),
        if (isDesktop)
          ElevatedButton.icon(
            onPressed: () {},
            icon: const Icon(Icons.add),
            label: const Text('Add New Asset'),
          ),
      ],
    );
  }

  Widget _buildFilterBar(ThemeData theme, bool isDesktop) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: theme.cardTheme.color,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: theme.dividerColor),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            children: [
              _buildFilterDropdown('Status: All'),
              const SizedBox(width: 8),
              _buildFilterDropdown('Category'),
              const SizedBox(width: 8),
              _buildFilterDropdown('Location'),
            ],
          ),
          if (isDesktop)
            Row(
              children: [
                const Icon(Icons.sort, size: 18, color: Colors.grey),
                const SizedBox(width: 8),
                Text('Sort by: Next Maintenance', style: theme.textTheme.bodyMedium),
              ],
            )
        ],
      ),
    );
  }

  Widget _buildFilterDropdown(String text) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: Theme.of(context).brightness == Brightness.light ? Colors.grey[100] : const Color(0xFF334155),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          Text(text, style: Theme.of(context).textTheme.bodySmall),
          const SizedBox(width: 4),
          const Icon(Icons.arrow_drop_down, size: 16),
        ],
      ),
    );
  }

  Widget _buildContent(ThemeData theme, bool isDesktop) {
    if (_notifier.state == AssetState.loading) {
      return const Center(child: CircularProgressIndicator(
        valueColor: AlwaysStoppedAnimation<Color>(AppTheme.primaryOrange),
      ));
    } else if (_notifier.state == AssetState.error) {
      return ErrorRetryWidget(
        message: _notifier.errorMessage ?? 'Failed to load assets.',
        onRetry: () => _notifier.fetchAssets(),
      );
    } else if (_notifier.assets.isEmpty) {
      return const Center(child: Text('No assets found.'));
    }

    if (!isDesktop) {
      return ListView.separated(
        itemCount: _notifier.assets.length,
        separatorBuilder: (_, _) => const Divider(height: 1),
        itemBuilder: (context, index) {
          final asset = _notifier.assets[index];
          return ListTile(
            title: Text(asset.name, style: const TextStyle(fontWeight: FontWeight.bold)),
            subtitle: Text(asset.code),
            trailing: _buildStatusPill(asset.status),
          );
        },
      );
    }

    return Column(
      children: [
        // Table Header
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
          decoration: BoxDecoration(
            color: theme.brightness == Brightness.light ? const Color(0xFFF8FAFC) : const Color(0xFF0F172A),
            borderRadius: const BorderRadius.vertical(top: Radius.circular(12)),
            border: Border(bottom: BorderSide(color: theme.dividerColor)),
          ),
          child: Row(
            children: [
              Expanded(flex: 3, child: Text('ASSET INFO', style: _headerStyle())),
              Expanded(flex: 2, child: Text('STATUS', style: _headerStyle())),
              Expanded(flex: 2, child: Text('CATEGORY', style: _headerStyle())),
              Expanded(flex: 2, child: Text('LOCATION', style: _headerStyle())),
              Expanded(flex: 2, child: Text('NEXT MAINT.', style: _headerStyle())),
              const SizedBox(width: 48, child: Text('ACTIONS', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.grey))),
            ],
          ),
        ),
        // Table Rows
        Expanded(
          child: ListView.separated(
            itemCount: _notifier.assets.length,
            separatorBuilder: (_, _) => const Divider(height: 1),
            itemBuilder: (context, index) {
              final asset = _notifier.assets[index];
              return _buildAssetRow(asset);
            },
          ),
        ),
        // Pagination footer
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
          decoration: BoxDecoration(
            border: Border(top: BorderSide(color: theme.dividerColor)),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('Showing 1-${_notifier.assets.length} of ${_notifier.assets.length} assets', style: theme.textTheme.bodySmall),
              Row(
                children: [
                  IconButton(icon: const Icon(Icons.chevron_left, size: 20), onPressed: () {}),
                  IconButton(icon: const Icon(Icons.chevron_right, size: 20), onPressed: () {}),
                ],
              )
            ],
          ),
        )
      ],
    );
  }

  TextStyle _headerStyle() => const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.grey);

  Widget _buildAssetRow(Asset asset) {
    // Generate a visual bar color for the left side of the row
    Color indicatorColor = AppTheme.statusOnline;
    if (asset.status == 'CRITICAL' || asset.status == 'DOWN') {
      indicatorColor = AppTheme.statusCritical;
    } else if (asset.status == 'UNDER_REPAIR' || asset.status == 'MAINTENANCE') {
      indicatorColor = AppTheme.statusWarning;
    }

    return Container(
      decoration: BoxDecoration(
        border: Border(left: BorderSide(color: indicatorColor, width: 4)),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
      child: Row(
        children: [
          Expanded(
            flex: 3,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(asset.name, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                const SizedBox(height: 4),
                Text(asset.code, style: const TextStyle(fontSize: 12, color: Colors.grey)),
              ],
            ),
          ),
          Expanded(
            flex: 2,
            child: Align(
              alignment: Alignment.centerLeft,
              child: _buildStatusPill(asset.status),
            ),
          ),
          Expanded(
            flex: 2,
            child: Text(asset.category, style: const TextStyle(fontSize: 13)),
          ),
          Expanded(
            flex: 2,
            child: Text(asset.location, style: const TextStyle(fontSize: 13, color: Colors.grey)),
          ),
          Expanded(
            flex: 2,
            child: Text(
              _formatDate(asset.updatedAt), 
              style: const TextStyle(fontSize: 13, color: AppTheme.primaryOrange, fontWeight: FontWeight.w500)
            ),
          ),
          SizedBox(
            width: 48,
            child: IconButton(
              icon: const Icon(Icons.more_vert, size: 20),
              onPressed: () {},
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatusPill(String status) {
    Color color;
    Color bgColor;
    
    switch (status.toUpperCase()) {
      case 'OPERATIONAL':
        color = AppTheme.statusOnline;
        bgColor = AppTheme.statusOnlineBg;
        break;
      case 'CRITICAL':
      case 'DOWN':
        color = AppTheme.statusCritical;
        bgColor = AppTheme.statusCriticalBg;
        break;
      case 'UNDER_REPAIR':
      case 'MAINTENANCE':
        color = AppTheme.statusWarning;
        bgColor = AppTheme.statusWarningBg;
        break;
      default:
        color = AppTheme.statusInfo;
        bgColor = AppTheme.statusInfoBg;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(4),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.circle, size: 8, color: color),
          const SizedBox(width: 6),
          Text(
            status.toUpperCase(),
            style: TextStyle(
              color: color,
              fontSize: 10,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }
  
  String _formatDate(DateTime? date) {
    if (date == null) return '-';
    return DateFormat('dd MMM yyyy').format(date);
  }
}

class CircularProgressColor extends StatelessWidget {
  const CircularProgressColor({super.key});

  @override
  Widget build(BuildContext context) {
    return const CircularProgressIndicator(
      valueColor: AlwaysStoppedAnimation<Color>(AppTheme.primaryOrange),
    );
  }
}
