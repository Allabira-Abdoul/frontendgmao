import 'dart:convert';
import '../../../../../core/network_client.dart';
import '../../../domain/models/audit_log.dart';

class AuditApiClient {
  final NetworkClient networkClient;

  AuditApiClient({required this.networkClient});

  Future<List<AuditLog>> getAuditLogs() async {
    final response = await networkClient.get('/audit/audit-logs');
    if (response.statusCode == 200) {
      final decoded = json.decode(response.body);
      final List<dynamic> data = _extractList(decoded);
      return data
          .map((e) => AuditLog.fromJson(e as Map<String, dynamic>))
          .toList();
    }
    throw Exception('Failed to load audit logs: ${response.statusCode}');
  }

  List<dynamic> _extractList(dynamic decoded) {
    if (decoded is List) {
      return decoded;
    } else if (decoded is Map && decoded.containsKey('data')) {
      final data = decoded['data'];
      if (data is List) return data;
    }
    throw Exception('Unexpected JSON format: expected a List or {"data": [...]}');
  }
}
