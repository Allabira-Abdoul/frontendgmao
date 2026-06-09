import 'package:flutter/material.dart';
import 'package:get_it/get_it.dart';

import 'core/network_client.dart';
import 'core/theme.dart';
import 'core/routing.dart';
import 'core/services/secure_storage_service.dart';
import 'features/authentication/adapters/driven/local/auth_local_storage.dart';
import 'features/authentication/adapters/driven/remote/auth_api_client.dart';
import 'features/authentication/adapters/driven/repositories/auth_repository_impl.dart';
import 'features/authentication/adapters/driving/state/auth_notifier.dart';
import 'features/authentication/application/usecases/login_usecase.dart';
import 'features/authentication/domain/ports/in_port.dart';
import 'features/authentication/domain/ports/out_port.dart';

import 'features/assets/adapters/driven/remote/asset_api_client.dart';
import 'features/assets/adapters/driven/repositories/asset_repository_impl.dart';
import 'features/assets/adapters/driving/state/asset_notifier.dart';
import 'features/assets/domain/ports/asset_repository_port.dart';

import 'features/work_orders/adapters/driven/remote/work_order_api_client.dart';
import 'features/work_orders/adapters/driven/repositories/work_order_repository_impl.dart';
import 'features/work_orders/adapters/driving/state/work_order_notifier.dart';
import 'features/work_orders/adapters/driving/state/work_order_notifier.dart';
import 'features/work_orders/domain/ports/work_order_repository_port.dart';

import 'features/maintenance/adapters/driven/remote/maintenance_api_client.dart';
import 'features/maintenance/adapters/driven/persistence/maintenance_local_db.dart';
import 'features/maintenance/adapters/driven/repositories/maintenance_repository_impl.dart';
import 'features/maintenance/adapters/driving/state/maintenance_notifier.dart';
import 'features/maintenance/domain/ports/maintenance_repository_port.dart';

import 'features/dashboard/adapters/driven/remote/dashboard_api_client.dart';
import 'features/dashboard/adapters/driven/repositories/dashboard_repository_impl.dart';
import 'features/dashboard/adapters/driving/state/dashboard_notifier.dart';
import 'features/dashboard/domain/ports/dashboard_repository_port.dart';

import 'features/users/adapters/driven/remote/user_api_client.dart';
import 'features/users/adapters/driven/repositories/user_repository_impl.dart';
import 'features/users/adapters/driving/state/user_notifier.dart';
import 'features/users/domain/ports/user_repository_port.dart';

import 'features/audit/adapters/driven/remote/audit_api_client.dart';
import 'features/audit/adapters/driven/repositories/audit_repository_impl.dart';
import 'features/audit/adapters/driving/state/audit_notifier.dart';
import 'features/audit/domain/ports/audit_repository_port.dart';

import 'features/insights/adapters/driven/remote/insights_api_client.dart';
import 'features/insights/adapters/driven/repositories/insights_repository_impl.dart';
import 'features/insights/adapters/driving/state/insights_notifier.dart';
import 'features/insights/domain/ports/insights_repository_port.dart';

final sl = GetIt.instance;

void setupDependencyInjection() {
  // Core Dependencies
  sl.registerLazySingleton<NetworkClient>(
    () => NetworkClient(
      baseUrl: 'http://127.0.0.1:8200/api',
      secureStorage: sl<SecureStorageService>(),
      onLogout: () {
        sl<AuthNotifier>().logout();
      },
    ),
  );

  sl.registerLazySingleton<SecureStorageService>(() => SecureStorageService());

  // Driven Infrastructure Adapters (Secondary)
  sl.registerLazySingleton<AuthApiClient>(
    () => AuthApiClient(networkClient: sl<NetworkClient>()),
  );
  sl.registerLazySingleton<AuthLocalStorage>(() => AuthLocalStorage());
  sl.registerLazySingleton<AuthRepositoryPort>(
    () => AuthRepositoryImpl(
      remoteClient: sl<AuthApiClient>(),
      localStorage: sl<AuthLocalStorage>(),
    ),
  );

  // Application / Domain Core Use Cases
  sl.registerLazySingleton<LoginUseCasePort>(
    () => LoginUseCase(authRepository: sl<AuthRepositoryPort>()),
  );

  // --- Asset Dependencies ---
  sl.registerLazySingleton<AssetApiClient>(
    () => AssetApiClient(networkClient: sl<NetworkClient>()),
  );
  sl.registerLazySingleton<AssetRepositoryPort>(
    () => AssetRepositoryImpl(apiClient: sl<AssetApiClient>()),
  );
  sl.registerFactory<AssetNotifier>(
    () => AssetNotifier(repository: sl<AssetRepositoryPort>()),
  );

  // --- Work Order Dependencies ---
  sl.registerLazySingleton<WorkOrderApiClient>(
    () => WorkOrderApiClient(networkClient: sl<NetworkClient>()),
  );
  sl.registerLazySingleton<WorkOrderRepositoryPort>(
    () => WorkOrderRepositoryImpl(remoteClient: sl<WorkOrderApiClient>()),
  );
  sl.registerFactory<WorkOrderNotifier>(
    () => WorkOrderNotifier(repository: sl<WorkOrderRepositoryPort>()),
  );

  // --- Maintenance Dependencies ---
  sl.registerLazySingleton<MaintenanceApiClient>(
    () => MaintenanceApiClient(networkClient: sl<NetworkClient>()),
  );
  sl.registerLazySingleton<MaintenanceLocalDb>(
    () => MaintenanceLocalDb(),
  );
  sl.registerLazySingleton<MaintenanceRepositoryPort>(
    () => MaintenanceRepositoryImpl(sl<MaintenanceApiClient>(), sl<MaintenanceLocalDb>()),
  );
  sl.registerFactory<MaintenanceNotifier>(
    () => MaintenanceNotifier(sl<MaintenanceRepositoryPort>()),
  );

  // --- Dashboard Dependencies ---
  sl.registerLazySingleton<DashboardApiClient>(
    () => DashboardApiClient(networkClient: sl<NetworkClient>()),
  );
  sl.registerLazySingleton<DashboardRepositoryPort>(
    () => DashboardRepositoryImpl(remoteClient: sl<DashboardApiClient>()),
  );
  sl.registerFactory<DashboardNotifier>(
    () => DashboardNotifier(repository: sl<DashboardRepositoryPort>()),
  );

  // --- User Management Dependencies ---
  sl.registerLazySingleton<UserApiClient>(
    () => UserApiClient(networkClient: sl<NetworkClient>()),
  );
  sl.registerLazySingleton<UserRepositoryPort>(
    () => UserRepositoryImpl(remoteClient: sl<UserApiClient>()),
  );
  sl.registerFactory<UserNotifier>(
    () => UserNotifier(repository: sl<UserRepositoryPort>()),
  );

  // --- Audit Dependencies ---
  sl.registerLazySingleton<AuditApiClient>(
    () => AuditApiClient(networkClient: sl<NetworkClient>()),
  );
  sl.registerLazySingleton<AuditRepositoryPort>(
    () => AuditRepositoryImpl(remoteClient: sl<AuditApiClient>()),
  );
  sl.registerFactory<AuditNotifier>(
    () => AuditNotifier(repository: sl<AuditRepositoryPort>()),
  );

  // --- Predictive Insights Dependencies ---
  sl.registerLazySingleton<InsightsApiClient>(
    () => InsightsApiClient(networkClient: sl<NetworkClient>()),
  );
  sl.registerLazySingleton<InsightsRepositoryPort>(
    () => InsightsRepositoryImpl(remoteClient: sl<InsightsApiClient>()),
  );
  sl.registerFactory<InsightsNotifier>(
    () => InsightsNotifier(repository: sl<InsightsRepositoryPort>()),
  );

  // Driving Adapters State Notifiers (Primary)
  sl.registerLazySingleton<AuthNotifier>(
    () => AuthNotifier(
      loginUseCase: sl<LoginUseCasePort>(),
      secureStorage: sl<SecureStorageService>(),
    ),
  );
}

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  setupDependencyInjection();
  runApp(const MyApp());
}

class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  late final _router = createRouter(sl<AuthNotifier>());

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: 'SkyOps CMMS',
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      themeMode: ThemeMode.system,
      debugShowCheckedModeBanner: false,
      routerConfig: _router,
    );
  }
}

