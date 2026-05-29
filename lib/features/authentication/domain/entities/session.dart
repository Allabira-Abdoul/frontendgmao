import 'user.dart';

class Session {
  final String token;
  final String refreshToken;
  final User user;
  final DateTime expiredAt;

  const Session({
    required this.token,
    required this.refreshToken,
    required this.user,
    required this.expiredAt,
  });
}
