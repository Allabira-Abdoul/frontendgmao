import 'dart:convert';
import '../../../../../core/network_client.dart';
import '../../../domain/models/prediction.dart';

class InsightsApiClient {
  final NetworkClient networkClient;

  InsightsApiClient({required this.networkClient});

  Future<List<Prediction>> getPredictions() async {
    final response = await networkClient.get('/prediction/predictions');
    if (response.statusCode == 200) {
      final List<dynamic> data = json.decode(response.body);
      return data
          .map((e) => Prediction.fromJson(e as Map<String, dynamic>))
          .toList();
    }
    throw Exception('Failed to load predictions: ${response.statusCode}');
  }
}
