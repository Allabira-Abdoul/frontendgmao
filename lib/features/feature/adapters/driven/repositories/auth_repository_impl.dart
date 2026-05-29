import '../../../domain/entities/session.dart';
import '../../../domain/entities/user.dart';
import '../../../domain/ports/out_port.dart';
import '../local/auth_local_storage.dart';
import '../remote/auth_api_client.dart';

class AuthRepositoryImpl implements AuthRepositoryPort {
  final AuthApiClient remoteClient;
  final AuthLocalStorage localStorage;

  AuthRepositoryImpl({
    required this.remoteClient,
    required this.localStorage,
  });

  @override
  Future<Session> authenticate(String email, String password) async {
    final response = await remoteClient.postAuthentication(email, password);

    final userData = response['user'] as Map<String, dynamic>;
    final user = User(
      id: userData['id'] as String,
      email: userData['email'] as String,
      role: userData['role'] as String,
      privileges: List<String>.from(userData['privileges'] as List),
    );

    return Session(
      token: response['token'] as String,
      user: user,
      expiredAt: DateTime.parse(response['expired_at'] as String),
    );
  }

  @override
  Future<void> saveSession(Session session) async {
    await localStorage.writeSession(session);
  }

  @override
  Future<Session?> getSavedSession() async {
    return await localStorage.readSession();
  }

  @override
  Future<void> clearSession() async {
    await localStorage.removeSession();
  }
}
