import '../../../domain/models/metric.dart';
import '../../../domain/models/prediction.dart';
import '../../../domain/ports/dashboard_repository_port.dart';
import '../remote/dashboard_api_client.dart';

class DashboardRepositoryImpl implements DashboardRepositoryPort {
  final DashboardApiClient remoteClient;

  DashboardRepositoryImpl({required this.remoteClient});

  @override
  Future<List<Metric>> getMetrics() async {
    return await remoteClient.getMetrics();
  }

  @override
  Future<List<Prediction>> getPredictions() async {
    return await remoteClient.getPredictions();
  }
}
