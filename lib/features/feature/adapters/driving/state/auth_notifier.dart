import 'package:flutter/material.dart';
import '../../../domain/entities/session.dart';
import '../../../domain/ports/in_port.dart';

enum AuthStatus { initial, loading, authenticated, error }

class AuthNotifier extends ChangeNotifier {
  final LoginUseCasePort loginUseCase;

  AuthStatus _status = AuthStatus.initial;
  Session? _session;
  String? _errorMessage;

  AuthNotifier({required this.loginUseCase});

  AuthStatus get status => _status;
  Session? get session => _session;
  String? get errorMessage => _errorMessage;

  Future<void> login(String email, String password) async {
    _status = AuthStatus.loading;
    _errorMessage = null;
    notifyListeners();

    try {
      _session = await loginUseCase.login(email, password);
      _status = AuthStatus.authenticated;
    } catch (e) {
      _status = AuthStatus.error;
      _errorMessage = e.toString().replaceAll('Exception: ', '');
    }

    notifyListeners();
  }

  void logout() {
    _session = null;
    _status = AuthStatus.initial;
    notifyListeners();
  }
}
