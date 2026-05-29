import '../entities/session.dart';

// Outbound Secondary Port defining required adapters storage/network capabilities
abstract class AuthRepositoryPort {
  Future<Session> authenticate(String email, String password);
  Future<void> saveSession(Session session);
  Future<Session?> getSavedSession();
  Future<void> clearSession();
}
