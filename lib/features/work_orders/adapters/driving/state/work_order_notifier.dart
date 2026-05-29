import 'package:flutter/material.dart';
import '../../../domain/models/work_order.dart';
import '../../../domain/ports/work_order_repository_port.dart';

enum WorkOrderState { initial, loading, loaded, error }

class WorkOrderNotifier extends ChangeNotifier {
  final WorkOrderRepositoryPort _repository;

  WorkOrderNotifier({required WorkOrderRepositoryPort repository}) : _repository = repository;

  WorkOrderState _state = WorkOrderState.initial;
  WorkOrderState get state => _state;

  List<WorkOrder> _workOrders = [];
  List<WorkOrder> get workOrders => _workOrders;

  String? _errorMessage;
  String? get errorMessage => _errorMessage;

  Future<void> fetchWorkOrders() async {
    _state = WorkOrderState.loading;
    notifyListeners();

    try {
      _workOrders = await _repository.getWorkOrders();
      _state = WorkOrderState.loaded;
    } catch (e) {
      _errorMessage = e.toString();
      _state = WorkOrderState.error;
    } finally {
      notifyListeners();
    }
  }

  Future<void> createOrder({
    required String title,
    String? description,
    required String assetId,
    required String priority,
    String? assignedTo,
  }) async {
    final newOrder = await _repository.createWorkOrder(
      title: title,
      description: description,
      assetId: assetId,
      priority: priority,
      assignedTo: assignedTo,
    );
    _workOrders = [newOrder, ..._workOrders];
    notifyListeners();
  }

  Future<void> updateOrder(
    String id, {
    String? title,
    String? description,
    String? status,
    String? priority,
    String? assignedTo,
  }) async {
    final updatedOrder = await _repository.updateWorkOrder(
      id,
      title: title,
      description: description,
      status: status,
      priority: priority,
      assignedTo: assignedTo,
    );
    final index = _workOrders.indexWhere((o) => o.id == id);
    if (index != -1) {
      _workOrders[index] = updatedOrder;
      notifyListeners();
    }
  }

  Future<void> logIntervention(
    String workOrderId, {
    required String description,
    required String performedBy,
  }) async {
    try {
      final newIntervention = await _repository.addIntervention(
        workOrderId,
        description: description,
        performedBy: performedBy,
      );
      
      final index = _workOrders.indexWhere((o) => o.id == workOrderId);
      if (index != -1) {
        final order = _workOrders[index];
        final updatedInterventions = [...order.interventions, newIntervention];
        final updatedOrder = WorkOrder(
          id: order.id,
          title: order.title,
          description: order.description,
          asset: order.asset,
          priority: order.priority,
          status: order.status,
          assignedTo: order.assignedTo,
          interventions: updatedInterventions,
          createdAt: order.createdAt,
          updatedAt: order.updatedAt,
        );
        _workOrders[index] = updatedOrder;
        notifyListeners();
      }
    } catch (e) {
      _errorMessage = e.toString();
      _state = WorkOrderState.error;
      notifyListeners();
    }
  }
}
