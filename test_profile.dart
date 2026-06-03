import 'dart:convert';
import 'package:http/http.dart' as http;

void main() async {
  // Login as admin
  final loginRes = await http.post(
    Uri.parse('http://127.0.0.1:8200/api/auth/sessions'),
    headers: {'Content-Type': 'application/json'},
    body: json.encode({'email': 'admin@gmao.local', 'password': 'password123'}),
  );

  print('Login: ${loginRes.statusCode}');
  if (loginRes.statusCode != 201 && loginRes.statusCode != 200) {
    print('Failed to login: ${loginRes.body}');
    return;
  }

  final decodedLogin = json.decode(loginRes.body);
  final token = decodedLogin['data']['access_token'];
  print('Got token: ${token.substring(0, 10)}...');

  final profileRes = await http.get(
    Uri.parse('http://127.0.0.1:8200/api/user/users/me'),
    headers: {'Authorization': 'Bearer $token'},
  );

  print('Profile: ${profileRes.statusCode}');
  print('Profile Body: ${profileRes.body}');
}
