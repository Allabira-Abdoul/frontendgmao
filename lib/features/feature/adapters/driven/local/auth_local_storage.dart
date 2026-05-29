import '../../../domain/entities/session.dart';

class AuthLocalStorage {
  Session? _cachedSession;

  Future<void> writeSession(Session session) async {
    _cachedSession = session;
  }

  Future<Session?> readSession() async {
    return _cachedSession;
  }

  Future<void> removeSession() async {
    _cachedSession = null;
  }
}
