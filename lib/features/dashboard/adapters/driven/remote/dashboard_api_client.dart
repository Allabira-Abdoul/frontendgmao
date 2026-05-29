import 'dart:convert';
import '../../../../../core/network_client.dart';
import '../../../domain/models/metric.dart';
import '../../../domain/models/prediction.dart';

class DashboardApiClient {
  final NetworkClient networkClient;

  DashboardApiClient({required this.networkClient});

  Future<List<Metric>> getMetrics() async {
    final response = await networkClient.get('/analytics/metrics');
    
    if (response.statusCode == 200) {
      final decoded = json.decode(response.body);
      final List<dynamic> data = _extractList(decoded);
      return data.map((json) => Metric.fromJson(json)).toList();
    } else {
      throw Exception('Failed to load metrics: ${response.statusCode}');
    }
  }

  Future<List<Prediction>> getPredictions() async {
    final response = await networkClient.get('/prediction/predictions');
    
    if (response.statusCode == 200) {
      final decoded = json.decode(response.body);
      final List<dynamic> data = _extractList(decoded);
      return data.map((json) => Prediction.fromJson(json)).toList();
    } else {
      throw Exception('Failed to load predictions: ${response.statusCode}');
    }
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
