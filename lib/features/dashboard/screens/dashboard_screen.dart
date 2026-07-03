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
    // WidgetsBinding.instance.addPostFrameCallback((_) {
    //   if (_notifier.state == DashboardState.initial) {
    //     _notifier.fetchDashboardData();
    //   }
    //   if (_workOrderNotifier.state == WorkOrderState.initial) {
    //     _workOrderNotifier.fetchWorkOrders();
    //   }
    // });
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
      body: isDesktop ? _buildDesktopDashboard(context) : _buildMobileDashboard(context),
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
                  Text('Aperçu exécutif', style: theme.textTheme.headlineMedium),
                  const SizedBox(height: 4),
                  Text('Opérations du terminal en temps réel.', style: theme.textTheme.bodyMedium),
                ],
              ),
              OutlinedButton.icon(
                onPressed: () => _notifier.fetchDashboardData(),
                icon: const Icon(Icons.refresh, size: 16),
                label: const Text("Dernière mise à jour : à l'instant"),
              ),
            ],
          ),
          const SizedBox(height: 32),
          
          // KPI Cards Row
          Row(
            children: [
              Expanded(
                child: _buildKpiCard(
                  title: 'DISPONIBILITÉ SYSTÈME',
                  value: '99.8%',
                  subtext: 'Cible 99,9%',
                  subtextColor: Colors.grey,
                  icon: Icons.check_circle_outline,
                  iconColor: AppTheme.statusOnline,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: _buildKpiCard(
                  title: 'TEMPS MOYEN ENTRE PANNES',
                  value: '450h',
                  subtext: '↑ 12h',
                  subtextColor: AppTheme.statusOnline,
                  icon: Icons.update,
                  iconColor: AppTheme.primaryGreenDark,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: _buildKpiCard(
                  title: 'TEMPS MOYEN DE RÉPARATION',
                  value: '3.5h',
                  subtext: '8.4%',
                  subtextColor: AppTheme.statusWarning,
                  icon: Icons.timer,
                  iconColor: AppTheme.statusWarning,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: _buildKpiCard(
                  title: 'ÉQUIPEMENTS ACTIFS',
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
                  title: 'BONS DE TRAVAIL OUVERTS',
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

              
              // Right Sidebar Area
              Expanded(
                flex: 1,
                child: Column(
                  children: [
                    // Alerts
                    Card(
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
                                    Text('Alertes en attente', style: Theme.of(context).textTheme.titleLarge),
                                  ],
                                ),
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                  decoration: BoxDecoration(color: AppTheme.statusCritical, borderRadius: BorderRadius.circular(12)),
                                  child: const Text('2 NOUVELLES', style: TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.bold)),
                                ),
                              ],
                            ),
                            const SizedBox(height: 16),
                            Padding(
                              padding: const EdgeInsets.only(bottom: 12.0),
                              child: _buildAlertItem(
                                'WO-9A2B', 
                                'Baisse de pression hydraulique détectée', 
                                'Équipement: Moteur de convoyeur A', 
                                'ANOMALY/URGENT'
                              ),
                            ),
                            Padding(
                              padding: const EdgeInsets.only(bottom: 12.0),
                              child: _buildAlertItem(
                                'WO-4F1C', 
                                'Lubrification programmée', 
                                "Équipement: Unité d'emballage B", 
                                'PREVENTIVE DUE'
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 24),
                    
                    // API Health
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.all(20.0),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('SANTÉ DES SERVICES API', style: theme.textTheme.bodySmall?.copyWith(fontWeight: FontWeight.bold, color: Colors.grey)),
                            const SizedBox(height: 16),
                            _buildHealthItem("Services d'authentification", true),
                            const Divider(height: 24),
                            _buildHealthItem("Base de données d'équipements", true),
                            const Divider(height: 24),
                            _buildHealthItem('API de maintenance', false),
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
                    Text('Bonjour, Tech', style: Theme.of(context).textTheme.headlineMedium),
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
                Expanded(child: _buildQuickActionCard('Scanner équip.', Icons.qr_code_scanner, AppTheme.primaryGreen, false)),
                const SizedBox(width: 12),
                Expanded(child: _buildQuickActionCard('Nouv. Travail', Icons.add_circle_outline, AppTheme.primaryGreenDark, true)),
                const SizedBox(width: 12),
                Expanded(child: _buildQuickActionCard('Signaler', Icons.warning_amber_rounded, AppTheme.statusCritical, false)),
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
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text('My Tasks', style: Theme.of(context).textTheme.titleLarge),
                    const Text('2 Pending', style: TextStyle(color: Colors.grey)),
                  ],
                ),
                const SizedBox(height: 16),
                _buildStaticMobileTaskCard('WO-9A2B', 'IN_PROGRESS', 'Baisse de pression hydraulique détectée', 'Conveyor Motor A'),
                _buildStaticMobileTaskCard('WO-4F1C', 'PENDING', 'Lubrification programmée', 'Packaging Unit B'),
              ],
            ),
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
  
  Widget _buildStaticMobileTaskCard(String id, String status, String title, String assetName) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Container(
        decoration: BoxDecoration(
          border: Border(left: BorderSide(
            color: status == 'IN_PROGRESS' ? AppTheme.primaryGreen : (status == 'PENDING' ? AppTheme.statusCritical : AppTheme.statusOnline),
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
                    id,
                    style: const TextStyle(color: Colors.grey, fontSize: 12),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                const SizedBox(width: 8),
                if (status == 'IN_PROGRESS')
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(color: AppTheme.primaryGreen, borderRadius: BorderRadius.circular(4)),
                    child: const Text('IN PROGRESS', style: TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.bold)),
                  )
                else if (status == 'PENDING')
                  const Icon(Icons.error_outline, color: AppTheme.statusCritical, size: 16)
              ],
            ),
            const SizedBox(height: 8),
            Text(
              title,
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
                    'Asset: $assetName',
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
                if (status == 'IN_PROGRESS')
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
                else if (status == 'PENDING')
                  const Text('DUE NOW', style: TextStyle(color: AppTheme.statusCritical, fontWeight: FontWeight.bold, fontSize: 12))
                else
                  const Text('COMPLETED', style: TextStyle(color: AppTheme.statusOnline, fontWeight: FontWeight.bold, fontSize: 12)),
                
                SizedBox(
                  height: 32,
                  child: ElevatedButton(
                    onPressed: () {},
                    style: ElevatedButton.styleFrom(
                      backgroundColor: status == 'IN_PROGRESS' ? Colors.black : Colors.white,
                      foregroundColor: status == 'IN_PROGRESS' ? Colors.white : Colors.black,
                      side: status == 'IN_PROGRESS' ? BorderSide.none : const BorderSide(color: Colors.grey),
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                    ),
                    child: Text(status == 'IN_PROGRESS' ? 'Update' : 'Start', style: const TextStyle(fontSize: 12)),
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
