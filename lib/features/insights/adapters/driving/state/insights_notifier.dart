import 'package:flutter/foundation.dart';
import '../../../domain/models/prediction.dart';
import '../../../domain/ports/insights_repository_port.dart';

enum InsightsStatus { initial, loading, loaded, error }

class InsightsNotifier extends ChangeNotifier {
  final InsightsRepositoryPort repository;

  InsightsNotifier({required this.repository});

  InsightsStatus _status = InsightsStatus.initial;
  List<Prediction> _predictions = [];
  String _error = '';

  InsightsStatus get status => _status;
  List<Prediction> get predictions => _predictions;
  String get error => _error;

  // Derived KPI helpers
  int get criticalCount =>
      _predictions.where((p) => p.failureProbability >= 70).length;
  int get elevatedCount =>
      _predictions.where((p) => p.failureProbability >= 40 && p.failureProbability < 70).length;

  Future<void> loadPredictions() async {
    _status = InsightsStatus.loading;
    notifyListeners();
    try {
      _predictions = await repository.getPredictions();
      _status = InsightsStatus.loaded;
    } catch (e) {
      _error = e.toString();
      _status = InsightsStatus.error;
    }
    notifyListeners();
  }
}
