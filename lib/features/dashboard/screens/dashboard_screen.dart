import 'package:flutter/material.dart';
import 'package:get_it/get_it.dart';
import 'package:fl_chart/fl_chart.dart';

import 'package:frontend/core/theme.dart';
import 'package:frontend/core/widgets/error_retry_widget.dart';
import 'package:frontend/features/work_orders/domain/models/work_order.dart';
import 'package:frontend/features/work_orders/adapters/driving/state/work_order_notifier.dart';
import 'package:frontend/features/dashboard/adapters/driving/state/dashboard_notifier.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  late final DashboardNotifier _notifier;
  late final WorkOrderNotifier _workOrderNotifier;

  @override
  void initState() {
    super.initState();
    _notifier = GetIt.I<DashboardNotifier>();
    _workOrderNotifier = GetIt.I<WorkOrderNotifier>();
    _notifier.addListener(_onChanged);
    _workOrderNotifier.addListener(_onChanged);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_notifier.state == DashboardState.initial) {
        _notifier.fetchDashboardData();
      }
      if (_workOrderNotifier.state == WorkOrderState.initial) {
        _workOrderNotifier.fetchWorkOrders();
      }
    });
  }

  void _onChanged() {
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    _notifier.removeListener(_onChanged);
    _workOrderNotifier.removeListener(_onChanged);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDesktop = MediaQuery.of(context).size.width >= 800;
    
    return Scaffold(
      appBar: isDesktop ? _buildDesktopTopBar() : null,
      body: ListenableBuilder(
        listenable: _notifier,
        builder: (context, _) {
          if (_notifier.state == DashboardState.loading) {
            return const Center(child: CircularProgressIndicator(
              valueColor: AlwaysStoppedAnimation<Color>(AppTheme.primaryGreen),
            ));
          }

          if (_notifier.state == DashboardState.error) {
            return ErrorRetryWidget(
              message: _notifier.errorMessage ?? 'Failed to load dashboard data.',
              onRetry: () => _notifier.fetchDashboardData(),
              icon: Icons.dashboard_outlined,
            );
          }

          if (isDesktop) {
            return _buildDesktopDashboard(context);
          } else {
            return _buildMobileDashboard(context);
          }
        },
      ),
    );
  }

  PreferredSizeWidget _buildDesktopTopBar() {
    final theme = Theme.of(context);
    return AppBar(
      backgroundColor: theme.scaffoldBackgroundColor,
      title: SizedBox(
        width: 300,
        child: TextField(
          decoration: InputDecoration(
            hintText: 'Search assets, orders...',
            prefixIcon: const Icon(Icons.search),
            filled: true,
            fillColor: theme.cardTheme.color,
            contentPadding: EdgeInsets.zero,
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
            backgroundColor: AppTheme.primaryGreen,
            child: Icon(Icons.person, color: Colors.white),
          ),
        ),
      ],
    );
  }

  Widget _buildDesktopDashboard(BuildContext context) {
    final theme = Theme.of(context);
    
    return SingleChildScrollView(
      padding: const EdgeInsets.all(32.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Executive Overview', style: theme.textTheme.headlineMedium),
                  const SizedBox(height: 4),
                  Text('Real-time terminal operations and predictive insights.', style: theme.textTheme.bodyMedium),
                ],
              ),
              OutlinedButton.icon(
                onPressed: () => _notifier.fetchDashboardData(),
                icon: const Icon(Icons.refresh, size: 16),
                label: const Text('Last updated: Just now'),
              ),
            ],
          ),
          const SizedBox(height: 32),
          
          // KPI Cards Row
          Row(
            children: [
              Expanded(
                child: _buildKpiCard(
                  title: 'CPU UTILIZATION',
                  value: '45.2%',
                  subtext: '2.1%',
                  subtextColor: AppTheme.statusOnline,
                  icon: Icons.memory,
                  iconColor: Colors.grey,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: _buildKpiCard(
                  title: 'MEAN TIME TO REPAIR',
                  value: '120.5m',
                  subtext: '8.4%',
                  subtextColor: AppTheme.statusWarning,
                  icon: Icons.timer,
                  iconColor: AppTheme.statusWarning,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: _buildKpiCard(
                  title: 'ACTIVE ASSETS',
                  value: '2,450',
                  subtext: '/ 2,462 Total',
                  subtextColor: Colors.grey,
                  icon: Icons.inventory_2,
                  iconColor: Colors.grey,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: _buildKpiCard(
                  title: 'OPEN WORK ORDERS',
                  value: '18',
                  subtext: '5 High Priority',
                  subtextColor: AppTheme.statusCritical,
                  icon: Icons.assignment_late,
                  iconColor: AppTheme.statusCritical,
                  borderColor: AppTheme.statusCritical,
                ),
              ),
            ],
          ),
          const SizedBox(height: 32),
          
          // Chart and Sidebar Row
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Chart Area
              Expanded(
                flex: 2,
                child: Card(
                  child: Padding(
                    padding: const EdgeInsets.all(24.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Wrap(
                          spacing: 16,
                          runSpacing: 8,
                          crossAxisAlignment: WrapCrossAlignment.center,
                          children: [
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text('Predictive Maintenance Insights', style: theme.textTheme.titleLarge),
                                const SizedBox(height: 4),
                                const Text('Failure probability over next 72 hours', style: TextStyle(color: Colors.grey)),
                              ],
                            ),
                            Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Icon(Icons.square, size: 12, color: AppTheme.primaryGreenDark),
                                const SizedBox(width: 4),
                                const Text('Hydraulic Systems', style: TextStyle(fontSize: 12)),
                                const SizedBox(width: 16),
                                Icon(Icons.square, size: 12, color: Colors.grey.withValues(alpha: 0.3)),
                                const SizedBox(width: 4),
                                const Text('Conveyor Belts', style: TextStyle(fontSize: 12)),
                              ],
                            ),
                          ],
                        ),
                        const SizedBox(height: 32),
                        SizedBox(
                          height: 300,
                          child: _buildPredictiveChart(),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 32),
              
              // Right Sidebar Area
              Expanded(
                flex: 1,
                child: Column(
                  children: [
                    // Alerts
                    ListenableBuilder(
                      listenable: _workOrderNotifier,
                      builder: (context, _) {
                        final workOrders = _workOrderNotifier.workOrders;
                        final alerts = workOrders.where((wo) => 
                            (wo.priority == 'CRITICAL' && wo.status != 'COMPLETED') || 
                            (wo.maintenanceCategory == 'PREVENTIVE' && wo.status == 'PENDING')
                        ).take(5).toList();

                        return Card(
                          child: Padding(
                            padding: const EdgeInsets.all(20.0),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                  children: [
                                    Row(
                                      children: [
                                        const Icon(Icons.warning_amber_rounded, color: AppTheme.statusCritical),
                                        const SizedBox(width: 8),
                                        Text('Pending Alerts', style: theme.textTheme.titleLarge),
                                      ],
                                    ),
                                    if (alerts.isNotEmpty)
                                      Container(
                                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                        decoration: BoxDecoration(color: AppTheme.statusCritical, borderRadius: BorderRadius.circular(12)),
                                        child: Text('${alerts.length} NEW', style: const TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.bold)),
                                      ),
                                  ],
                                ),
                                const SizedBox(height: 16),
                                if (alerts.isEmpty)
                                  const Text('No critical anomalies or preventive maintenance due.', style: TextStyle(color: Colors.grey))
                                else
                                  ...alerts.map((alert) => Padding(
                                    padding: const EdgeInsets.only(bottom: 12.0),
                                    child: _buildAlertItem(
                                      'WO-${alert.id.split('-').first.toUpperCase()}', 
                                      alert.title, 
                                      'Asset: ${alert.asset.name}', 
                                      alert.priority == 'CRITICAL' ? 'ANOMALY/URGENT' : 'PREVENTIVE DUE'
                                    ),
                                  )).toList(),
                              ],
                            ),
                          ),
                        );
                      }
                    ),
                    const SizedBox(height: 24),
                    
                    // API Health
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.all(20.0),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('API SERVICES HEALTH', style: theme.textTheme.bodySmall?.copyWith(fontWeight: FontWeight.bold, color: Colors.grey)),
                            const SizedBox(height: 16),
                            _buildHealthItem('Auth Services', true),
                            const Divider(height: 24),
                            _buildHealthItem('Asset Database', true),
                            const Divider(height: 24),
                            _buildHealthItem('Maintenance API', false),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildKpiCard({
    required String title,
    required String value,
    required String subtext,
    required Color subtextColor,
    required IconData icon,
    required Color iconColor,
    Color? borderColor,
  }) {
    return Card(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(color: borderColor ?? const Color(0xFFE5E7EB)),
      ),
      child: Container(
        decoration: borderColor != null
            ? BoxDecoration(border: Border(left: BorderSide(color: borderColor, width: 4)), borderRadius: BorderRadius.circular(12))
            : null,
        padding: const EdgeInsets.all(20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Flexible(
                  child: Text(
                    title,
                    style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.grey),
                    overflow: TextOverflow.ellipsis,
                    maxLines: 2,
                  ),
                ),
                const SizedBox(width: 8),
                Container(
                  padding: const EdgeInsets.all(4),
                  decoration: BoxDecoration(color: iconColor.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(4)),
                  child: Icon(icon, size: 16, color: iconColor),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Row(
              crossAxisAlignment: CrossAxisAlignment.baseline,
              textBaseline: TextBaseline.alphabetic,
              children: [
                Flexible(
                  child: Text(
                    value,
                    style: const TextStyle(fontSize: 28, fontWeight: FontWeight.bold),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                const SizedBox(width: 8),
                Flexible(
                  child: Text(
                    subtext,
                    style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: subtextColor),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAlertItem(String id, String title, String location, String severity) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Theme.of(context).brightness == Brightness.light ? const Color(0xFFF8FAFC) : const Color(0xFF0F172A),
        border: const Border(left: BorderSide(color: AppTheme.statusWarning, width: 4)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Flexible(
                child: Text(
                  id,
                  style: const TextStyle(fontSize: 12, color: Colors.grey),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                color: severity == 'URGENT' ? AppTheme.statusCriticalBg : AppTheme.statusWarningBg,
                child: Text(severity, style: TextStyle(
                  fontSize: 10, fontWeight: FontWeight.bold, 
                  color: severity == 'URGENT' ? AppTheme.statusCritical : AppTheme.statusWarning
                )),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            title,
            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
            overflow: TextOverflow.ellipsis,
            maxLines: 2,
          ),
          const SizedBox(height: 4),
          Row(
            children: [
              const Icon(Icons.location_on_outlined, size: 12, color: Colors.grey),
              const SizedBox(width: 4),
              Expanded(
                child: Text(
                  location,
                  style: const TextStyle(fontSize: 12, color: Colors.grey),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildHealthItem(String name, bool isHealthy) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Flexible(
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.api, size: 16, color: isHealthy ? Colors.grey : AppTheme.statusCritical),
              const SizedBox(width: 8),
              Flexible(
                child: Text(
                  name,
                  style: TextStyle(color: isHealthy ? null : AppTheme.statusCritical),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(width: 8),
        Icon(Icons.circle, size: 10, color: isHealthy ? AppTheme.statusOnline : AppTheme.statusCritical),
      ],
    );
  }

  Widget _buildPredictiveChart() {
    return LineChart(
      LineChartData(
        gridData: const FlGridData(show: true, drawVerticalLine: false),
        titlesData: FlTitlesData(
          show: true,
          rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
          topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
          leftTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
          bottomTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              getTitlesWidget: (value, meta) {
                switch (value.toInt()) {
                  case 0: return const Text('Now', style: TextStyle(color: Colors.grey, fontSize: 10));
                  case 2: return const Text('+12h', style: TextStyle(color: Colors.grey, fontSize: 10));
                  case 4: return const Text('+24h', style: TextStyle(color: Colors.grey, fontSize: 10));
                  case 6: return const Text('+48h', style: TextStyle(color: Colors.grey, fontSize: 10));
                  case 8: return const Text('+72h', style: TextStyle(color: Colors.grey, fontSize: 10));
                }
                return const Text('');
              },
            ),
          ),
        ),
        borderData: FlBorderData(show: false),
        minX: 0,
        maxX: 8,
        minY: 0,
        maxY: 10,
        lineBarsData: [
          LineChartBarData(
            spots: const [
              FlSpot(0, 1), FlSpot(2, 1.5), FlSpot(4, 3), FlSpot(6, 8), FlSpot(8, 9),
            ],
            isCurved: true,
            color: AppTheme.primaryGreenDark,
            barWidth: 3,
            isStrokeCapRound: true,
            dotData: FlDotData(
              show: true,
              checkToShowDot: (spot, barData) => spot.x == 6,
              getDotPainter: (spot, percent, barData, index) => FlDotCirclePainter(
                radius: 8, color: AppTheme.statusCritical, strokeWidth: 0,
              ),
            ),
            belowBarData: BarAreaData(
              show: true,
              color: AppTheme.primaryGreenDark.withValues(alpha: 0.1),
            ),
          ),
          LineChartBarData(
            spots: const [
              FlSpot(0, 2), FlSpot(2, 1.8), FlSpot(4, 2), FlSpot(6, 1.9), FlSpot(8, 2.5),
            ],
            isCurved: true,
            color: Colors.grey.withValues(alpha: 0.5),
            barWidth: 2,
            dotData: const FlDotData(show: false),
          ),
        ],
      ),
    );
  }

  Widget _buildMobileDashboard(BuildContext context) {
    return SingleChildScrollView(
      child: Column(
        children: [
          // Header Card
          Container(
            padding: const EdgeInsets.all(24),
            color: Theme.of(context).scaffoldBackgroundColor,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Hello, Tech', style: Theme.of(context).textTheme.headlineMedium),
                    const SizedBox(height: 4),
                    const Row(
                      children: [
                        Icon(Icons.circle, size: 8, color: AppTheme.statusOnline),
                        SizedBox(width: 6),
                        Text('Terminal A - Zone 3', style: TextStyle(color: Colors.grey)),
                      ],
                    ),
                  ],
                ),
                Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    color: Colors.blueGrey,
                    borderRadius: BorderRadius.circular(8),
                    image: const DecorationImage(
                      image: NetworkImage('https://i.pravatar.cc/150?img=11'),
                    ),
                  ),
                ),
              ],
            ),
          ),
          
          // Quick Actions
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16.0),
            child: Row(
              children: [
                Expanded(child: _buildQuickActionCard('Scan Asset', Icons.qr_code_scanner, AppTheme.primaryGreen, false)),
                const SizedBox(width: 12),
                Expanded(child: _buildQuickActionCard('New Work', Icons.add_circle_outline, AppTheme.primaryGreenDark, true)),
                const SizedBox(width: 12),
                Expanded(child: _buildQuickActionCard('Report', Icons.warning_amber_rounded, AppTheme.statusCritical, false)),
              ],
            ),
          ),
          
          const SizedBox(height: 24),
          
          // Zone Status
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16.0),
            child: Card(
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text('Zone Status', style: Theme.of(context).textTheme.titleLarge),
                        const Text('View Map', style: TextStyle(color: AppTheme.primaryGreenDark, fontWeight: FontWeight.bold)),
                      ],
                    ),
                    const SizedBox(height: 16),
                    Row(
                      children: [
                        Expanded(
                          child: Row(
                            children: [
                              Container(
                                padding: const EdgeInsets.all(12),
                                decoration: BoxDecoration(color: AppTheme.statusCriticalBg, borderRadius: BorderRadius.circular(8)),
                                child: const Icon(Icons.warning_amber, color: AppTheme.statusCritical),
                              ),
                              const SizedBox(width: 12),
                              const Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text('2', style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
                                  Text('Critical', style: TextStyle(color: Colors.grey, fontSize: 12)),
                                ],
                              )
                            ],
                          ),
                        ),
                        Container(width: 1, height: 40, color: Colors.grey.withValues(alpha: 0.3)),
                        const SizedBox(width: 16),
                        Expanded(
                          child: Row(
                            children: [
                              Container(
                                padding: const EdgeInsets.all(12),
                                decoration: BoxDecoration(color: AppTheme.statusOnlineBg, borderRadius: BorderRadius.circular(8)),
                                child: const Icon(Icons.check_circle_outline, color: AppTheme.statusOnline),
                              ),
                              const SizedBox(width: 12),
                              const Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text('45', style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
                                  Text('Online', style: TextStyle(color: Colors.grey, fontSize: 12)),
                                ],
                              )
                            ],
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
          
          const SizedBox(height: 24),
          
          // My Tasks from WorkOrderNotifier
          ListenableBuilder(
            listenable: _workOrderNotifier,
            builder: (context, _) {
              final tasks = _workOrderNotifier.workOrders;
              return Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text('My Tasks', style: Theme.of(context).textTheme.titleLarge),
                        Text('${tasks.length} Pending', style: const TextStyle(color: Colors.grey)),
                      ],
                    ),
                    const SizedBox(height: 16),
                    ...tasks.take(3).map((order) => _buildMobileTaskCard(order)),
                  ],
                ),
              );
            }
          ),
          
          const SizedBox(height: 24),
        ],
      ),
    );
  }

  Widget _buildQuickActionCard(String title, IconData icon, Color color, bool isPrimary) {
    return Card(
      color: isPrimary ? color : Theme.of(context).cardTheme.color,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 16.0),
        child: Column(
          children: [
            Icon(icon, color: isPrimary ? Colors.white : color),
            const SizedBox(height: 8),
            Text(
              title,
              style: TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 12,
                color: isPrimary ? Colors.white : Theme.of(context).textTheme.bodyLarge?.color,
              ),
            ),
          ],
        ),
      ),
    );
  }
  
  Widget _buildMobileTaskCard(WorkOrder order) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Container(
        decoration: BoxDecoration(
          border: Border(left: BorderSide(
            color: order.status == 'IN_PROGRESS' ? AppTheme.primaryGreen : (order.status == 'PENDING' ? AppTheme.statusCritical : AppTheme.statusOnline),
            width: 4,
          )),
        ),
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Flexible(
                  child: Text(
                    'WO-${order.id.split('-').first.toUpperCase()}',
                    style: const TextStyle(color: Colors.grey, fontSize: 12),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                const SizedBox(width: 8),
                if (order.status == 'IN_PROGRESS')
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(color: AppTheme.primaryGreen, borderRadius: BorderRadius.circular(4)),
                    child: const Text('IN PROGRESS', style: TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.bold)),
                  )
                else if (order.status == 'PENDING')
                  const Icon(Icons.error_outline, color: AppTheme.statusCritical, size: 16)
              ],
            ),
            const SizedBox(height: 8),
            Text(
              order.title,
              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
              overflow: TextOverflow.ellipsis,
              maxLines: 2,
            ),
            const SizedBox(height: 4),
            Row(
              children: [
                const Icon(Icons.location_on_outlined, size: 14, color: Colors.grey),
                const SizedBox(width: 4),
                Expanded(
                  child: Text(
                    'Asset: ${order.asset.name}',
                    style: const TextStyle(color: Colors.grey, fontSize: 12),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                if (order.status == 'IN_PROGRESS')
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: Colors.grey.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: const Row(
                      children: [
                        Icon(Icons.timer_outlined, size: 12),
                        SizedBox(width: 4),
                        Text('45m elapsed', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 10)),
                      ],
                    ),
                  )
                else if (order.status == 'PENDING')
                  const Text('DUE NOW', style: TextStyle(color: AppTheme.statusCritical, fontWeight: FontWeight.bold, fontSize: 12))
                else
                  const Text('COMPLETED', style: TextStyle(color: AppTheme.statusOnline, fontWeight: FontWeight.bold, fontSize: 12)),
                
                SizedBox(
                  height: 32,
                  child: ElevatedButton(
                    onPressed: () {},
                    style: ElevatedButton.styleFrom(
                      backgroundColor: order.status == 'IN_PROGRESS' ? Colors.black : Colors.white,
                      foregroundColor: order.status == 'IN_PROGRESS' ? Colors.white : Colors.black,
                      side: order.status == 'IN_PROGRESS' ? BorderSide.none : const BorderSide(color: Colors.grey),
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                    ),
                    child: Text(order.status == 'IN_PROGRESS' ? 'Update' : 'Start', style: const TextStyle(fontSize: 12)),
                  ),
                ),
              ],
            )
          ],
        ),
      ),
    );
  }
}
