import 'package:flutter/material.dart';
import '../../../domain/models/metric.dart';
import '../../../domain/models/prediction.dart';
import '../../../domain/ports/dashboard_repository_port.dart';

enum DashboardState { initial, loading, loaded, error }

class DashboardNotifier extends ChangeNotifier {
  final DashboardRepositoryPort _repository;

  DashboardNotifier({required DashboardRepositoryPort repository}) : _repository = repository;

  DashboardState _state = DashboardState.initial;
  DashboardState get state => _state;

  List<Metric> _metrics = [];
  List<Metric> get metrics => _metrics;

  List<Prediction> _predictions = [];
  List<Prediction> get predictions => _predictions;

  String? _errorMessage;
  String? get errorMessage => _errorMessage;

  Future<void> fetchDashboardData() async {
    _state = DashboardState.loading;
    notifyListeners();

    try {
      final results = await Future.wait([
        _repository.getMetrics(),
        _repository.getPredictions(),
      ]);
      
      _metrics = results[0] as List<Metric>;
      _predictions = results[1] as List<Prediction>;
      
      _state = DashboardState.loaded;
    } catch (e) {
      _errorMessage = e.toString();
      _state = DashboardState.error;
    } finally {
      notifyListeners();
    }
  }
}
