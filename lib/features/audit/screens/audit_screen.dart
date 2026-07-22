import '../../../core/state/view_state.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../../core/theme.dart';
import '../../../core/widgets/error_retry_widget.dart';
import '../../audit/adapters/driving/state/audit_notifier.dart';
import '../../audit/domain/models/audit_log.dart';
import '../../../main.dart' show sl;

class AuditScreen extends StatefulWidget {
  const AuditScreen({super.key});

  @override
  State<AuditScreen> createState() => _AuditScreenState();
}

class _AuditScreenState extends State<AuditScreen> {
  late final AuditNotifier _notifier;
  String _serviceFilter = 'All Services';
  String _actionFilter = 'All Actions';
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';

  @override
  void initState() {
    super.initState();
    _notifier = sl<AuditNotifier>();
    _notifier.addListener(_onNotifierChanged);
    if (_notifier.status == ViewState.initial) {
      _notifier.loadLogs();
    }
  }

  void _onNotifierChanged() {
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    _notifier.removeListener(_onNotifierChanged);
    _searchController.dispose();
    super.dispose();
  }

  List<AuditLog> get _filteredLogs {
    return _notifier.logs.where((log) {
      final q = _searchQuery.toLowerCase();
      final matchSearch = q.isEmpty ||
          log.serviceName.toLowerCase().contains(q) ||
          log.action.toLowerCase().contains(q) ||
          log.details.toLowerCase().contains(q) ||
          (log.userName?.toLowerCase().contains(q) ?? false);
      final matchService =
          _serviceFilter == 'All Services' || log.serviceName == _serviceFilter;
      final matchAction =
          _actionFilter == 'All Actions' || log.action.startsWith(_actionFilter);
      return matchSearch && matchService && matchAction;
    }).toList();
  }

  List<String> get _serviceOptions {
    final services = {'All Services'};
    for (final log in _notifier.logs) {
      services.add(log.serviceName);
    }
    return services.toList();
  }

  static const List<String> _actionCategories = [
    'All Actions',
    'USER_',
    'ASSET_',
    'WORKORDER_',
    'MAINTENANCE_',
    'ROLE_',
  ];

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'System Audit Logs',
                          style: theme.textTheme.headlineMedium,
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Chronological record of system events and user actions.',
                          style: theme.textTheme.bodyMedium,
                        ),
                      ],
                    ),
                  ),
                  // Export button
                  OutlinedButton.icon(
                    onPressed: () {},
                    icon: const Icon(Icons.download_outlined, size: 18),
                    label: const Text('Export'),
                  ),
                ],
              ),
              const SizedBox(height: 20),

              // Filter bar
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _searchController,
                      onChanged: (v) => setState(() => _searchQuery = v),
                      decoration: const InputDecoration(
                        hintText: 'Search logs...',
                        prefixIcon: Icon(Icons.search, size: 20),
                        contentPadding:
                            EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  _CompactDropdown(
                    value: _serviceFilter,
                    items: _serviceOptions,
                    onChanged: (v) =>
                        setState(() => _serviceFilter = v ?? 'All Services'),
                  ),
                  const SizedBox(width: 8),
                  _CompactDropdown(
                    value: _actionFilter,
                    items: _actionCategories,
                    onChanged: (v) =>
                        setState(() => _actionFilter = v ?? 'All Actions'),
                  ),
                ],
              ),
              const SizedBox(height: 16),

              // Table
              Expanded(
                child: Card(
                  child: _buildLogsTable(context),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildLogsTable(BuildContext context) {
    if (_notifier.status == ViewState.loading) {
      return const Center(child: CircularProgressIndicator(
        valueColor: AlwaysStoppedAnimation<Color>(AppTheme.primaryGreen),
      ));
    }
    if (_notifier.status == ViewState.error) {
      return ErrorRetryWidget(
        message: _notifier.error,
        onRetry: () => _notifier.loadLogs(),
        icon: Icons.receipt_long_outlined,
      );
    }

    final logs = _filteredLogs;
    if (logs.isEmpty) {
      return const Center(
          child: Text('No audit logs found.',
              style: TextStyle(color: Colors.grey)));
    }

    return Column(
      children: [
        // Table header
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          child: Row(
            children: const [
              _ColHeader('TIMESTAMP', flex: 3),
              _ColHeader('SERVICE', flex: 3),
              _ColHeader('ACTION', flex: 2),
              _ColHeader('DETAILS', flex: 5),
              _ColHeader('USER', flex: 2),
            ],
          ),
        ),
        const Divider(height: 1),
        Expanded(
          child: ListView.separated(
            itemCount: logs.length,
            separatorBuilder: (_, __) =>
                const Divider(height: 1, indent: 16, endIndent: 16),
            itemBuilder: (context, i) => _AuditLogRow(log: logs[i]),
          ),
        ),
        // Footer
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          child: Row(
            children: [
              Text(
                'Showing 1 to ${logs.length} of ${_notifier.logs.length} entries',
                style: Theme.of(context).textTheme.bodyMedium,
              ),
            ],
          ),
        ),
      ],
    );
  }
}

// ─── Widgets ──────────────────────────────────────────────────────────────────

class _AuditLogRow extends StatelessWidget {
  final AuditLog log;

  const _AuditLogRow({required this.log});

  @override
  Widget build(BuildContext context) {
    final ts = DateFormat('yyyy-MM-dd HH:mm:ss').format(log.performedAt.toLocal());
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      child: Row(
        children: [
          Expanded(
            flex: 3,
            child: Text(ts,
                style: const TextStyle(
                    fontSize: 12,
                    fontFamily: 'monospace',
                    color: Colors.grey)),
          ),
          Expanded(
            flex: 3,
            child: Text(log.serviceName,
                style: const TextStyle(fontSize: 13),
                overflow: TextOverflow.ellipsis),
          ),
          Expanded(
            flex: 2,
            child: _ActionBadge(action: log.action),
          ),
          Expanded(
            flex: 5,
            child: Text(log.details,
                style: const TextStyle(fontSize: 13, color: Colors.grey),
                overflow: TextOverflow.ellipsis,
                maxLines: 2),
          ),
          Expanded(
            flex: 2,
            child: Text(
              log.userName ?? 'SYSTEM',
              style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }
}

class _ActionBadge extends StatelessWidget {
  final String action;
  const _ActionBadge({required this.action});

  @override
  Widget build(BuildContext context) {
    Color bg, fg;
    if (action.contains('LOGIN') || action.contains('CREATE')) {
      bg = AppTheme.statusOnlineBg;
      fg = AppTheme.statusOnline;
    } else if (action.contains('UPDATE') || action.contains('ASSIGN')) {
      bg = AppTheme.statusWarningBg;
      fg = AppTheme.statusWarning;
    } else if (action.contains('DELETE') || action.contains('ATTEMPT') ||
        action.contains('LOST') || action.contains('FAIL')) {
      bg = AppTheme.statusCriticalBg;
      fg = AppTheme.statusCritical;
    } else {
      bg = AppTheme.statusInfoBg;
      fg = AppTheme.statusInfo;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(4),
      ),
      child: Text(
        action,
        style: TextStyle(
            color: fg,
            fontSize: 10,
            fontWeight: FontWeight.w700,
            letterSpacing: 0.3),
        overflow: TextOverflow.ellipsis,
      ),
    );
  }
}

class _ColHeader extends StatelessWidget {
  final String label;
  final int flex;
  const _ColHeader(this.label, {required this.flex});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      flex: flex,
      child: Text(
        label,
        style: const TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.w700,
            color: Colors.grey,
            letterSpacing: 0.5),
      ),
    );
  }
}

class _CompactDropdown extends StatelessWidget {
  final String value;
  final List<String> items;
  final ValueChanged<String?> onChanged;

  const _CompactDropdown({
    required this.value,
    required this.items,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 44,
      padding: const EdgeInsets.symmetric(horizontal: 10),
      decoration: BoxDecoration(
        border: Border.all(color: const Color(0xFFD1D5DB)),
        borderRadius: BorderRadius.circular(8),
        color: Theme.of(context).colorScheme.surface,
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          value: value,
          icon: const Icon(Icons.keyboard_arrow_down, size: 16),
          style: const TextStyle(fontSize: 13),
          items: items
              .map((e) => DropdownMenuItem(
                  value: e,
                  child:
                      Text(e, style: const TextStyle(fontSize: 13))))
              .toList(),
          onChanged: onChanged,
        ),
      ),
    );
  }
}
