import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:frontend/core/network_client.dart';
import 'package:frontend/core/services/secure_storage_service.dart';
import 'package:frontend/features/authentication/adapters/driven/remote/api_auth_repository.dart';
import 'package:frontend/features/authentication/application/usecases/login_usecase.dart';
import 'package:frontend/features/authentication/adapters/driving/state/auth_notifier.dart';

// --- Core Services ---
final secureStorageProvider = Provider<SecureStorageService>((ref) {
  return SecureStorageService();
});

final networkClientProvider = Provider<NetworkClient>((ref) {
  final storage = ref.watch(secureStorageProvider);
  return NetworkClient(
    baseUrl: 'http://127.0.0.1:8200/api',
    secureStorage: storage,
    onLogout: () {
      ref.read(authNotifierProvider.notifier).logout();
    },
  );
});

// --- Authentication Providers ---
final authRepositoryProvider = Provider<ApiAuthRepository>((ref) {
  final client = ref.watch(networkClientProvider);
  return ApiAuthRepository(client);
});

final loginUseCaseProvider = Provider<LoginUseCase>((ref) {
  final repo = ref.watch(authRepositoryProvider);
  return LoginUseCase(repo);
});

final authNotifierProvider = ChangeNotifierProvider<AuthNotifier>((ref) {
  final loginUseCase = ref.watch(loginUseCaseProvider);
  final secureStorage = ref.watch(secureStorageProvider);
  return AuthNotifier(
    loginUseCase: loginUseCase,
    secureStorage: secureStorage,
  );
});
