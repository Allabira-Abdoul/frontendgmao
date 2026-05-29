import 'dart:convert';
import '../../../../../core/network_client.dart';

class AuthApiClient {
  final NetworkClient networkClient;

  AuthApiClient({required this.networkClient});

  /// Authenticates the user against the auth microservice.
  /// Returns the parsed response body as a map on success.
  /// Throws an [Exception] on HTTP errors.
  Future<Map<String, dynamic>> postAuthentication(
    String email,
    String password,
  ) async {
    final response = await networkClient.post(
      '/auth/sessions',
      data: {'email': email, 'password': password},
    );

    if (response.statusCode == 200 || response.statusCode == 201) {
      return json.decode(response.body) as Map<String, dynamic>;
    } else {
      final body = json.decode(response.body);
      final message = body is Map ? (body['message'] ?? body['error'] ?? 'Authentication failed') : 'Authentication failed';
      throw Exception('$message (${response.statusCode})');
    }
  }
}
