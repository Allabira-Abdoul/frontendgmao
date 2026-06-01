class UserSession {
  final String id;
  final String email;
  final List<String> privileges;
  final String token;

  UserSession({
    required this.id,
    required this.email,
    required this.privileges,
    required this.token,
  });
}
