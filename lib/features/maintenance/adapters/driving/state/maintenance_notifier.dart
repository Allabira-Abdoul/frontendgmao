import 'package:flutter/foundation.dart';
import '../../../domain/models/work_order.dart';
import '../../../domain/ports/maintenance_repository_port.dart';

class MaintenanceNotifier extends ChangeNotifier {
  final MaintenanceRepositoryPort _repository;

  MaintenanceNotifier(this._repository);

  List<WorkOrder> _workOrders = [];
  bool _isLoading = false;
  String? _error;

  List<WorkOrder> get workOrders => _workOrders;
  bool get isLoading => _isLoading;
  String? get error => _error;

  Future<void> fetchWorkOrders() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _workOrders = await _repository.getWorkOrders();
    } catch (e) {
      _error = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> createWorkOrder({
    required String title,
    String? description,
    required String assetId,
    required String priority,
    String? assignedTo,
    String? type,
    String? maintenanceCategory,
    String? maintenanceType,
  }) async {
    // Optimistic Update
    final newWo = WorkOrder(
      id: 'temp-${DateTime.now().millisecondsSinceEpoch}',
      title: title,
      description: description ?? '',
      assetId: assetId,
      assetName: 'Unknown Asset', // Typically we'd look this up locally
      type: type ?? 'INTERVENTION',
      priority: priority,
      status: 'PENDING',
      maintenanceCategory: maintenanceCategory ?? 'CORRECTIVE',
      maintenanceType: maintenanceType ?? 'CURATIVE',
      createdAt: DateTime.now(),
      updatedAt: DateTime.now(),
    );
    _workOrders = [newWo, ..._workOrders];
    notifyListeners();

    try {
      await _repository.createWorkOrder(
        title: title,
        description: description,
        assetId: assetId,
        priority: priority,
        assignedTo: assignedTo,
        type: type,
        maintenanceCategory: maintenanceCategory,
        maintenanceType: maintenanceType,
      );
      // Fetch fresh to get actual IDs
      fetchWorkOrders();
    } catch (e) {
      _error = 'Failed to create work order.';
      notifyListeners();
    }
  }

  Future<void> updateWorkOrderStatus(String workOrderId, String newStatus) async {
    // Optimistic Update
    final index = _workOrders.indexWhere((w) => w.id == workOrderId);
    if (index == -1) return;

    final originalStatus = _workOrders[index].status;
    _workOrders[index] = _workOrders[index].copyWith(status: newStatus);
    notifyListeners();

    try {
      // The repository will queue this action locally if offline, so it rarely "fails" locally.
      await _repository.updateWorkOrderStatus(workOrderId, newStatus);
    } catch (e) {
      // Rollback
      _workOrders[index] = _workOrders[index].copyWith(status: originalStatus);
      _error = 'Failed to update status. Action reverted.';
      notifyListeners();
    }
  }

  Future<void> startIntervention(String workOrderId, String interventionId) async {
    final index = _workOrders.indexWhere((w) => w.id == workOrderId);
    if (index == -1) return;

    // Optimistic Update: Mark the intervention as IN_PROGRESS or similar inside the JSON payload.
    // For simplicity, we just mark the parent work order as IN_PROGRESS.
    final originalStatus = _workOrders[index].status;
    _workOrders[index] = _workOrders[index].copyWith(status: 'IN_PROGRESS');
    notifyListeners();

    try {
      await _repository.startIntervention(workOrderId, interventionId);
    } catch (e) {
      _workOrders[index] = _workOrders[index].copyWith(status: originalStatus);
      _error = 'Failed to start intervention.';
      notifyListeners();
    }
  }

  Future<void> endIntervention(String workOrderId, String interventionId, Map<String, dynamic> data) async {
    final index = _workOrders.indexWhere((w) => w.id == workOrderId);
    if (index == -1) return;

    final originalStatus = _workOrders[index].status;
    _workOrders[index] = _workOrders[index].copyWith(status: 'COMPLETED');
    notifyListeners();

    try {
      // First submit measurements
      await _repository.submitMeasurement(workOrderId, interventionId, data);
      // Backend automatically marks it COMPLETED if it's an end intervention endpoint.
      // Or we manually update the order:
      await _repository.updateWorkOrderStatus(workOrderId, 'COMPLETED');
    } catch (e) {
      _workOrders[index] = _workOrders[index].copyWith(status: originalStatus);
      _error = 'Failed to end intervention.';
      notifyListeners();
    }
  }

  Future<void> createInspection(String workOrderId, Map<String, dynamic> data) async {
    final index = _workOrders.indexWhere((w) => w.id == workOrderId);
    if (index == -1) return;

    final originalStatus = _workOrders[index].status;
    _workOrders[index] = _workOrders[index].copyWith(status: 'COMPLETED');
    notifyListeners();

    try {
      await _repository.createInspection(workOrderId, data);
      await _repository.updateWorkOrderStatus(workOrderId, 'COMPLETED');
    } catch (e) {
      _workOrders[index] = _workOrders[index].copyWith(status: originalStatus);
      _error = 'Failed to create inspection.';
      notifyListeners();
    }
  }

  Future<void> submitMeasurement(String workOrderId, String interventionId, Map<String, dynamic> data) async {
    try {
      // Measurement is queued. We don't necessarily update the local UI list immediately for measurements, 
      // but we could if we wanted to show it as "Pending Sync".
      await _repository.submitMeasurement(workOrderId, interventionId, data);
    } catch (e) {
      _error = 'Failed to queue measurement.';
      notifyListeners();
    }
  }
}
