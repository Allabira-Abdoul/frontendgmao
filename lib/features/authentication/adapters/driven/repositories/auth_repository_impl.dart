import 'dart:convert';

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

    // The backend returns: {id, user_id, access_token, refresh_token, access_expired_at, refresh_expired_at, created_at}
    // User details are embedded in the JWT payload.
    final token = response['access_token'] as String;
    final refreshToken = response['refresh_token'] as String;
    final expiredAt = DateTime.parse(response['access_expired_at'] as String);

    // Decode user claims from JWT payload (second segment, base64url encoded).
    final claims = _decodeJwtPayload(token);

    final user = User(
      id: (response['user_id'] ?? claims['user_id'] ?? '') as String,
      email: (claims['email'] ?? email) as String,
      role: (claims['role'] ?? '') as String,
      privileges: List<String>.from(claims['privileges'] as List? ?? []),
    );

    return Session(
      token: token,
      refreshToken: refreshToken,
      user: user,
      expiredAt: expiredAt,
    );
  }

  /// Decodes the payload section of a JWT (without verifying the signature).
  Map<String, dynamic> _decodeJwtPayload(String token) {
    try {
      final parts = token.split('.');
      if (parts.length != 3) return {};

      // JWT uses base64url encoding (no padding). Add padding if needed.
      var payload = parts[1];
      switch (payload.length % 4) {
        case 2:
          payload += '==';
          break;
        case 3:
          payload += '=';
          break;
      }
      // Replace base64url chars with standard base64 chars.
      payload = payload.replaceAll('-', '+').replaceAll('_', '/');

      final decoded = utf8.decode(base64.decode(payload));
      return json.decode(decoded) as Map<String, dynamic>;
    } catch (_) {
      return {};
    }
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
