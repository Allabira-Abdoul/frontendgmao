import 'dart:convert';
import '../../../../../core/utils/jwt/jwt_decoder.dart';
import 'package:flutter/material.dart';
import '../../../../../core/services/secure_storage_service.dart';
import '../../../../../core/db/app_database.dart' as db;
import '../../../../../core/db/daos/auth_dao.dart';
import '../../../domain/entities/session.dart';
import '../../../domain/entities/user.dart';
import '../../../domain/ports/in_port.dart';
import '../../../../users/domain/ports/user_repository_port.dart';
import 'package:get_it/get_it.dart';

enum AuthStatus { initial, loading, authenticated, error }

class AuthNotifier extends ChangeNotifier {
  final LoginUseCasePort loginUseCase;
  final SecureStorageService secureStorage;
  final AuthDao authDao;

  AuthStatus _status = AuthStatus.initial;
  Session? _session;
  String? _errorMessage;
  bool _mustChangePassword = false;

  AuthNotifier({
    required this.loginUseCase,
    required this.secureStorage,
    required this.authDao,
  }) {
    _initialize();
  }

  AuthStatus get status => _status;
  Session? get session => _session;
  String? get errorMessage => _errorMessage;
  bool get mustChangePassword => _mustChangePassword;

  void markPasswordChanged() {
    _mustChangePassword = false;
    notifyListeners();
  }

  Future<void> _initialize() async {
    final token = await secureStorage.getAccessToken();
    final refreshToken = await secureStorage.getRefreshToken();
    final userData = await secureStorage.getUserData();

    if (token != null && refreshToken != null && userData['id'] != null && userData['email'] != null) {
      final claims = JwtDecoder.decodePayload(token);

      _session = Session(
        token: token,
        refreshToken: refreshToken,
        user: User(
          id: userData['id']!,
          email: userData['email']!,
          role: claims['role'] as String? ?? '',
          privileges: List<String>.from(claims['privileges'] as List? ?? []),
        ),
        expiredAt: DateTime.now().add(const Duration(hours: 1)),
      );

      try {
        final userRepo = GetIt.I<UserRepositoryPort>();
        final profile = await userRepo.getCurrentUser();
        _mustChangePassword = profile.mustChangePassword;
      } catch (e) {
        // Fallback to local DB if offline
        final localUser = await authDao.getUserById(userData['id']!);
        if (localUser != null) {
          _mustChangePassword = localUser.mustChangePassword;
        } else {
          _mustChangePassword = false;
        }
      }

      _status = AuthStatus.authenticated;
      notifyListeners();
    }
  }

  Future<void> login(String email, String password) async {
    _status = AuthStatus.loading;
    _errorMessage = null;
    notifyListeners();

    try {
      _session = await loginUseCase.login(email, password);
      await secureStorage.saveTokens(
        accessToken: _session!.token,
        refreshToken: _session!.refreshToken,
      );
      await secureStorage.saveUser(
        userId: _session!.user.id,
        userEmail: _session!.user.email,
      );

      try {
        final userRepo = GetIt.I<UserRepositoryPort>();
        final profile = await userRepo.getCurrentUser();
        _mustChangePassword = profile.mustChangePassword;
        
        // Save to offline db
        if (profile.role != null) {
           await authDao.saveRole(db.Role(
              id: profile.role!.id,
              name: profile.role!.name,
              description: profile.role!.description,
           ));
           for (var p in profile.role!.privileges) {
             await authDao.saveRolePrivilege(db.RolePrivilege(
               roleId: profile.role!.id,
               privilege: p,
             ));
           }
        }

        await authDao.saveUser(db.User(
          id: profile.id,
          userType: 'TODO', // Handled by backend, not always in profile
          fullName: profile.fullName,
          email: profile.email,
          mustChangePassword: profile.mustChangePassword,
          status: profile.status,
          roleId: profile.role?.id ?? '',
          teamId: profile.team?.id,
        ));

      } catch (e) {
        print('❌ Error fetching profile during login: $e');
        _mustChangePassword = false;
      }

      _status = AuthStatus.authenticated;
    } catch (e) {
      _status = AuthStatus.error;
      _errorMessage = e.toString().replaceAll('Exception: ', '');
    }

    notifyListeners();
  }

  Future<void> logout() async {
    await secureStorage.clearAll();
    await authDao.clearAuthData();
    _session = null;
    _status = AuthStatus.initial;
    notifyListeners();
  }
}
