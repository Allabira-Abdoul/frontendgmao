import '../models/prediction.dart';

abstract class InsightsRepositoryPort {
  Future<List<Prediction>> getPredictions();
}
