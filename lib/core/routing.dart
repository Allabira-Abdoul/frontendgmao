import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../features/authentication/adapters/driving/state/auth_notifier.dart';
import '../features/authentication/adapters/driving/desktop/screens/login_screen.dart' as desktop;
import '../features/authentication/adapters/driving/mobile/screens/login_screen.dart' as mobile;
import '../features/dashboard/screens/dashboard_screen.dart';
import '../features/work_orders/screens/work_orders_screen.dart' as old_work_orders;
import '../features/maintenance/screens/work_orders_screen.dart';
import '../features/maintenance/screens/maintenance_execution_screen.dart';
import '../features/assets/screens/assets_screen.dart';
import '../features/insights/screens/insights_screen.dart';
import '../features/responsive/responsive_layout_shell.dart';
import '../features/assets/screens/assets_screen.dart';
import '../features/assets/screens/equipment_detail_screen.dart';
import '../features/authentication/adapters/driving/shared/change_password_screen.dart';
import '../features/users/screens/users_screen.dart';
import '../features/audit/screens/audit_screen.dart';

final GlobalKey<NavigatorState> _rootNavigatorKey = GlobalKey<NavigatorState>();
final GlobalKey<NavigatorState> _shellNavigatorKey = GlobalKey<NavigatorState>();

GoRouter createRouter(AuthNotifier authNotifier) {
  return GoRouter(
    navigatorKey: _rootNavigatorKey,
    initialLocation: '/dashboard',
    refreshListenable: authNotifier,
    redirect: (context, state) {
      final isLoggedIn = authNotifier.status == AuthStatus.authenticated;
      final isLoggingIn = state.matchedLocation == '/login';

      if (!isLoggedIn && !isLoggingIn) return '/login';
      
      if (isLoggedIn) {
        if (authNotifier.mustChangePassword && state.matchedLocation != '/change-password') {
          return '/change-password';
        }
        if (!authNotifier.mustChangePassword && state.matchedLocation == '/change-password') {
          return '/dashboard';
        }

        if (isLoggingIn) return '/dashboard';

        final privileges = authNotifier.session?.user.privileges ?? [];
        final loc = state.matchedLocation;
        
        if (loc.startsWith('/assets') && !privileges.contains('ASSET_VIEW')) return '/dashboard';
        if (loc.startsWith('/work-orders') && !privileges.contains('WORKORDER_VIEW')) return '/dashboard';
        if (loc.startsWith('/insights') && !privileges.contains('ANALYTICS_VIEW')) return '/dashboard';
        if (loc.startsWith('/users') && !privileges.contains('USER_VIEW')) return '/dashboard';
        if (loc.startsWith('/audit') && !(privileges.contains('SYSTEM_AUDIT_VIEW') || privileges.contains('AUDIT_LOG_VIEW'))) return '/dashboard';
      }

      return null;
    },
    routes: [
      GoRoute(
        path: '/login',
        builder: (context, state) {
          return LayoutBuilder(
            builder: (context, constraints) {
              if (constraints.maxWidth < 800) {
                return mobile.MobileLoginScreen(notifier: authNotifier);
              }
              return desktop.DesktopLoginScreen(notifier: authNotifier);
            },
          );
        },
      ),
      GoRoute(
        path: '/change-password',
        builder: (context, state) => const ChangePasswordScreen(),
      ),
      GoRoute(
        path: '/assets/:id',
        builder: (context, state) {
          final id = state.pathParameters['id']!;
          return EquipmentDetailScreen(equipmentId: id);
        },
      ),
      ShellRoute(
        navigatorKey: _shellNavigatorKey,
        builder: (context, state, child) {
          return ResponsiveLayoutShell(
            currentIndex: _calculateSelectedIndex(state.matchedLocation),
            child: child,
          );
        },
        routes: [
          GoRoute(
            path: '/dashboard',
            builder: (context, state) => const Center(child: Text('Dashboard (Pending Phase 3)')),
          ),
          GoRoute(
            path: '/assets',
            builder: (context, state) => const AssetsScreen(),
          ),
          GoRoute(
            path: '/work-orders',
            builder: (context, state) => const WorkOrdersScreen(),
          ),
          GoRoute(
            path: '/work-orders/:id/execute',
            builder: (context, state) {
              final id = state.pathParameters['id']!;
              return InterventionExecutionScreen(workOrderId: id);
            },
          ),
          GoRoute(
            path: '/insights',
            builder: (context, state) => const InsightsScreen(),
          ),
          GoRoute(
            path: '/users',
            builder: (context, state) => const UsersScreen(),
          ),
          GoRoute(
            path: '/audit',
            builder: (context, state) => const AuditScreen(),
          ),
        ],
      ),
    ],
  );
}

int _calculateSelectedIndex(String location) {
  if (location.startsWith('/dashboard')) return 0;
  if (location.startsWith('/assets')) return 1;
  if (location.startsWith('/work-orders')) return 2;
  if (location.startsWith('/insights')) return 3;
  if (location.startsWith('/users')) return 4;
  if (location.startsWith('/audit')) return 5;
  return 0;
}
