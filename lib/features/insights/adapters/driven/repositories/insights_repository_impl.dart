import '../../../domain/models/prediction.dart';
import '../../../domain/ports/insights_repository_port.dart';
import '../remote/insights_api_client.dart';

class InsightsRepositoryImpl implements InsightsRepositoryPort {
  final InsightsApiClient remoteClient;

  InsightsRepositoryImpl({required this.remoteClient});

  @override
  Future<List<Prediction>> getPredictions() {
    return remoteClient.getPredictions();
  }
}
