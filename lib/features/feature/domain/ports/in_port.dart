import '../entities/session.dart';

// Inbound Primary Port contract mapping Login usecases
abstract class LoginUseCasePort {
  Future<Session> login(String email, String password);
}
