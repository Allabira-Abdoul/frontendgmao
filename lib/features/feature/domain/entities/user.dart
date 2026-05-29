class User {
  final String id;
  final String email;
  final String role;
  final List<String> privileges;

  const User({
    required this.id,
    required this.email,
    required this.role,
    required this.privileges,
  });
}
