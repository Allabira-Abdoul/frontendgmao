import 'dart:convert';
import 'package:flutter/material.dart';
import '../../../../../core/services/secure_storage_service.dart';
import '../../../domain/entities/session.dart';
import '../../../domain/entities/user.dart';
import '../../../domain/ports/in_port.dart';
import '../../../../users/domain/ports/user_repository_port.dart';
import 'package:get_it/get_it.dart';

enum AuthStatus { initial, loading, authenticated, error }

class AuthNotifier extends ChangeNotifier {
  final LoginUseCasePort loginUseCase;
  final SecureStorageService secureStorage;

  AuthStatus _status = AuthStatus.initial;
  Session? _session;
  String? _errorMessage;
  bool _mustChangePassword = false;

  AuthNotifier({
    required this.loginUseCase,
    required this.secureStorage,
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
      final claims = _decodeJwtPayload(token);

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
        print('✅ Fetched profile for initialize. mustChangePassword: $_mustChangePassword');
      } catch (e) {
        print('❌ Error fetching profile during initialize: $e');
        _mustChangePassword = false;
      }

      _status = AuthStatus.authenticated;
      notifyListeners();
    }
  }

  Map<String, dynamic> _decodeJwtPayload(String token) {
    try {
      final parts = token.split('.');
      if (parts.length != 3) return {};

      var payload = parts[1];
      switch (payload.length % 4) {
        case 2:
          payload += '==';
          break;
        case 3:
          payload += '=';
          break;
      }
      payload = payload.replaceAll('-', '+').replaceAll('_', '/');

      final decoded = utf8.decode(base64.decode(payload));
      return json.decode(decoded) as Map<String, dynamic>;
    } catch (_) {
      return {};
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
        print('✅ Fetched profile for login. mustChangePassword: $_mustChangePassword');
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
    _session = null;
    _status = AuthStatus.initial;
    notifyListeners();
  }
}
