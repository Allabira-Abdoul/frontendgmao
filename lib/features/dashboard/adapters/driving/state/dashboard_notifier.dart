import '../../../../../core/state/view_state.dart';
import 'package:flutter/material.dart';
import '../../../domain/models/metric.dart';
import '../../../domain/models/prediction.dart';
import '../../../domain/ports/dashboard_repository_port.dart';

class DashboardNotifier extends ChangeNotifier {
  final DashboardRepositoryPort _repository;

  DashboardNotifier({required DashboardRepositoryPort repository}) : _repository = repository;

  ViewState _state = ViewState.initial;
  ViewState get state => _state;

  List<Metric> _metrics = [];
  List<Metric> get metrics => _metrics;

  List<Prediction> _predictions = [];
  List<Prediction> get predictions => _predictions;

  String? _errorMessage;
  String? get errorMessage => _errorMessage;

  Future<void> fetchDashboardData() async {
    _state = ViewState.loading;
    notifyListeners();

    try {
      final results = await Future.wait([
        _repository.getMetrics(),
        _repository.getPredictions(),
      ]);
      
      _metrics = results[0] as List<Metric>;
      _predictions = results[1] as List<Prediction>;
      
      _state = ViewState.loaded;
    } catch (e) {
      _errorMessage = e.toString();
      _state = ViewState.error;
    } finally {
      notifyListeners();
    }
  }
}
