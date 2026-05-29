import '../../domain/entities/session.dart';
import '../../domain/ports/in_port.dart';
import '../../domain/ports/out_port.dart';

// LoginUseCase coordinates port integrations
class LoginUseCase implements LoginUseCasePort {
  final AuthRepositoryPort authRepository;

  LoginUseCase({required this.authRepository});

  @override
  Future<Session> login(String email, String password) async {
    // Standard domain business rules can be validated here
    if (email.isEmpty || !email.contains('@')) {
      throw Exception('Invalid email format');
    }
    if (password.length < 4) {
      throw Exception('Password must contain at least 4 characters');
    }

    final session = await authRepository.authenticate(email, password);
    await authRepository.saveSession(session);
    return session;
  }
}
