import '../models/metric.dart';
import '../models/prediction.dart';

abstract class DashboardRepositoryPort {
  Future<List<Metric>> getMetrics();
  Future<List<Prediction>> getPredictions();
}
