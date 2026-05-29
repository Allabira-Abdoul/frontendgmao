import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../core/theme.dart';
import '../../main.dart';
import '../authentication/adapters/driving/state/auth_notifier.dart';

class ResponsiveLayoutShell extends StatelessWidget {
  final int currentIndex;
  final Widget child;

  const ResponsiveLayoutShell({
    super.key,
    required this.currentIndex,
    required this.child,
  });

  void _onNavigationItemSelected(BuildContext context, int index) {
    switch (index) {
      case 0:
        context.go('/dashboard');
        break;
      case 1:
        context.go('/assets');
        break;
      case 2:
        context.go('/work-orders');
        break;
      case 3:
        context.go('/insights');
        break;
      case 4:
        context.go('/users');
        break;
      case 5:
        context.go('/audit');
        break;
    }
  }

  String _getPathForIndex(int index) {
    switch (index) {
      case 0: return '/dashboard';
      case 1: return '/assets';
      case 2: return '/work-orders';
      case 3: return '/insights';
      case 4: return '/users';
      case 5: return '/audit';
      default: return '/dashboard';
    }
  }

  @override
  Widget build(BuildContext context) {
    final privileges = sl<AuthNotifier>().session?.user.privileges ?? [];
    final currentPath = _getPathForIndex(currentIndex);

    final List<Map<String, dynamic>> bottomNavData = [
      {'path': '/dashboard', 'icon': Icons.home_outlined, 'activeIcon': Icons.home, 'label': 'Home'},
    ];
    if (privileges.contains('ASSET_VIEW')) {
      bottomNavData.add({'path': '/assets', 'icon': Icons.inventory_2_outlined, 'activeIcon': Icons.inventory_2, 'label': 'Assets'});
    }
    if (privileges.contains('WORKORDER_VIEW')) {
      bottomNavData.add({'path': '/work-orders', 'icon': Icons.assignment_outlined, 'activeIcon': Icons.assignment, 'label': 'Orders'});
    }
    if (privileges.contains('ANALYTICS_VIEW')) {
      bottomNavData.add({'path': '/insights', 'icon': Icons.insights_outlined, 'activeIcon': Icons.insights, 'label': 'Insights'});
    }

    int activeBottomIndex = bottomNavData.indexWhere((data) => data['path'] == currentPath);
    if (activeBottomIndex == -1) activeBottomIndex = 0;

    return LayoutBuilder(
      builder: (context, constraints) {
        if (constraints.maxWidth < 800) {
          // Mobile Layout
          return Scaffold(
            appBar: AppBar(
              leading: IconButton(
                icon: const Icon(Icons.menu),
                onPressed: () {},
              ),
              title: const Text('SkyOps CMMS'),
              actions: [
                IconButton(
                  icon: const Icon(Icons.notifications_none),
                  onPressed: () {},
                ),
                IconButton(
                  icon: const Icon(Icons.settings_outlined),
                  onPressed: () {},
                ),
                IconButton(
                  icon: const Icon(Icons.logout),
                  onPressed: () => _confirmLogout(context),
                ),
              ],
            ),
            body: child,
            bottomNavigationBar: BottomNavigationBar(
              currentIndex: activeBottomIndex,
              onTap: (index) {
                if (index >= 0 && index < bottomNavData.length) {
                  context.go(bottomNavData[index]['path'] as String);
                }
              },
              selectedItemColor: AppTheme.primaryOrange,
              unselectedItemColor: Colors.grey,
              type: BottomNavigationBarType.fixed,
              items: bottomNavData.map((data) => BottomNavigationBarItem(
                icon: Icon(data['icon'] as IconData),
                activeIcon: Icon(data['activeIcon'] as IconData),
                label: data['label'] as String,
              )).toList(),
            ),
          );
        } else {
          // Desktop Layout
          return Scaffold(
            body: Row(
              children: [
                _DesktopSidebar(
                  currentIndex: currentIndex,
                  onItemSelected: (index) => _onNavigationItemSelected(context, index),
                  privileges: privileges,
                ),
                Expanded(
                  child: Container(
                    color: Theme.of(context).scaffoldBackgroundColor,
                    child: child,
                  ),
                ),
              ],
            ),
          );
        }
      },
    );
  }

  void _confirmLogout(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Confirm Logout'),
        content: const Text('Are you sure you want to log out of your account?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.of(context).pop();
              sl<AuthNotifier>().logout();
            },
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            child: const Text('Logout', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }
}

class _DesktopSidebar extends StatelessWidget {
  final int currentIndex;
  final ValueChanged<int> onItemSelected;
  final List<String> privileges;

  const _DesktopSidebar({
    required this.currentIndex,
    required this.onItemSelected,
    required this.privileges,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    
    return Container(
      width: 260,
      color: theme.brightness == Brightness.light ? const Color(0xFFF1F5F9) : const Color(0xFF1E293B), // Slate 100 or 800
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Header Logo Area
          Padding(
            padding: const EdgeInsets.all(20.0),
            child: Row(
              children: [
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: AppTheme.primaryOrange,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Icon(Icons.flight_takeoff, color: Colors.white),
                ),
                const SizedBox(width: 12),
                const Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'SkyOps Terminal A',
                        style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                      ),
                      SizedBox(height: 4),
                      Row(
                        children: [
                          Icon(Icons.circle, color: AppTheme.statusOnline, size: 8),
                          SizedBox(width: 6),
                          Text('Operational Status: Normal', style: TextStyle(fontSize: 10, color: Colors.grey)),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          
          const Divider(height: 1),
          
          // New Work Order Button
          if (privileges.contains('WORKORDER_CREATE'))
            Padding(
              padding: const EdgeInsets.all(20.0),
              child: ElevatedButton.icon(
                onPressed: () {},
                icon: const Icon(Icons.add),
                label: const Text('New Work Order'),
                style: ElevatedButton.styleFrom(
                  minimumSize: const Size(double.infinity, 48),
                ),
              ),
            ),
          
          // Navigation Items
          Expanded(
            child: ListView(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              children: [
                _SidebarItem(
                  icon: Icons.dashboard_outlined,
                  activeIcon: Icons.dashboard,
                  title: 'Dashboard',
                  isSelected: currentIndex == 0,
                  onTap: () => onItemSelected(0),
                ),
                if (privileges.contains('ASSET_VIEW'))
                  _SidebarItem(
                    icon: Icons.inventory_2_outlined,
                    activeIcon: Icons.inventory_2,
                    title: 'Asset Inventory',
                    isSelected: currentIndex == 1,
                    onTap: () => onItemSelected(1),
                  ),
                if (privileges.contains('WORKORDER_VIEW'))
                  _SidebarItem(
                    icon: Icons.build_outlined,
                    activeIcon: Icons.build,
                    title: 'Work Orders',
                    isSelected: currentIndex == 2,
                    onTap: () => onItemSelected(2),
                  ),
                if (privileges.contains('ANALYTICS_VIEW'))
                  _SidebarItem(
                    icon: Icons.insights_outlined,
                    activeIcon: Icons.insights,
                    title: 'Predictive Insights',
                    isSelected: currentIndex == 3,
                    onTap: () => onItemSelected(3),
                  ),
                if (privileges.contains('USER_VIEW') || privileges.contains('SYSTEM_AUDIT_VIEW') || privileges.contains('AUDIT_LOG_VIEW')) ...[
                  const SizedBox(height: 4),
                  const Padding(
                    padding: EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                    child: Text('ADMINISTRATION',
                        style: TextStyle(fontSize: 10, fontWeight: FontWeight.w700, color: Colors.grey, letterSpacing: 0.8)),
                  ),
                  if (privileges.contains('USER_VIEW'))
                    _SidebarItem(
                      icon: Icons.manage_accounts_outlined,
                      activeIcon: Icons.manage_accounts,
                      title: 'User Management',
                      isSelected: currentIndex == 4,
                      onTap: () => onItemSelected(4),
                    ),
                  if (privileges.contains('SYSTEM_AUDIT_VIEW') || privileges.contains('AUDIT_LOG_VIEW'))
                    _SidebarItem(
                      icon: Icons.security_outlined,
                      activeIcon: Icons.security,
                      title: 'System Audit',
                      isSelected: currentIndex == 5,
                      onTap: () => onItemSelected(5),
                    ),
                ],
              ],
            ),
          ),
          
          const Divider(height: 1),
          
          // Bottom Actions
          Padding(
            padding: const EdgeInsets.all(12.0),
            child: Column(
              children: [
                _SidebarItem(
                  icon: Icons.help_outline,
                  activeIcon: Icons.help,
                  title: 'Support',
                  isSelected: false,
                  onTap: () {},
                ),
                _SidebarItem(
                  icon: Icons.settings_outlined,
                  activeIcon: Icons.settings,
                  title: 'Settings',
                  isSelected: false,
                  onTap: () {},
                ),
                _SidebarItem(
                  icon: Icons.logout,
                  activeIcon: Icons.logout,
                  title: 'Logout',
                  isSelected: false,
                  onTap: () {
                    showDialog(
                      context: context,
                      builder: (context) => AlertDialog(
                        title: const Text('Confirm Logout'),
                        content: const Text('Are you sure you want to log out of your account?'),
                        actions: [
                          TextButton(
                            onPressed: () => Navigator.of(context).pop(),
                            child: const Text('Cancel'),
                          ),
                          ElevatedButton(
                            onPressed: () {
                              Navigator.of(context).pop();
                              sl<AuthNotifier>().logout();
                            },
                            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
                            child: const Text('Logout', style: TextStyle(color: Colors.white)),
                          ),
                        ],
                      ),
                    );
                  },
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _SidebarItem extends StatelessWidget {
  final IconData icon;
  final IconData activeIcon;
  final String title;
  final bool isSelected;
  final VoidCallback onTap;

  const _SidebarItem({
    required this.icon,
    required this.activeIcon,
    required this.title,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
        decoration: BoxDecoration(
          color: isSelected ? (Theme.of(context).brightness == Brightness.light ? Colors.white : const Color(0xFF334155)) : Colors.transparent,
          borderRadius: BorderRadius.circular(8),
          border: isSelected 
              ? Border(left: BorderSide(color: AppTheme.primaryOrange, width: 3))
              : null,
          boxShadow: isSelected && Theme.of(context).brightness == Brightness.light
              ? [BoxShadow(color: Colors.black.withValues(alpha: 0.05), blurRadius: 4, offset: const Offset(0, 2))]
              : null,
        ),
        child: Row(
          children: [
            Icon(
              isSelected ? activeIcon : icon,
              color: isSelected ? AppTheme.primaryOrange : Colors.grey,
              size: 20,
            ),
            const SizedBox(width: 16),
            Text(
              title,
              style: TextStyle(
                color: isSelected 
                    ? (Theme.of(context).brightness == Brightness.light ? Colors.black87 : Colors.white)
                    : Colors.grey,
                fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
