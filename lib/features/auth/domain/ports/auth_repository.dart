import 'package:frontend/features/auth/domain/entities/user_session.dart';

abstract class AuthRepository {
  Future<UserSession> login(String email, String password);
  Future<void> logout();
  Future<String> refreshToken();
}
