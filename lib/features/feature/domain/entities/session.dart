import 'user.dart';

class Session {
  final String token;
  final User user;
  final DateTime expiredAt;

  const Session({
    required this.token,
    required this.user,
    required this.expiredAt,
  });
}
