import 'package:flutter/foundation.dart';
import '../../../domain/models/work_order.dart';
import '../../../domain/models/maintenance_schedule.dart';
import '../../../domain/models/counter_reading.dart';
import '../../../domain/models/defect_alert.dart';
import '../../../domain/ports/maintenance_repository_port.dart';

class MaintenanceNotifier extends ChangeNotifier {
  final MaintenanceRepositoryPort _repository;

  MaintenanceNotifier(this._repository);

  List<WorkOrder> _workOrders = [];
  List<MaintenanceSchedule> _assetSchedules = [];
  List<CounterReading> _assetReadings = [];
  List<MaintenanceSchedule> _allSchedules = [];
  List<DefectAlert> _defectAlerts = [];
  bool _isLoading = false;
  String? _error;

  List<WorkOrder> get workOrders => _workOrders;
  List<MaintenanceSchedule> get assetSchedules => _assetSchedules;
  List<CounterReading> get assetReadings => _assetReadings;
  List<MaintenanceSchedule> get allSchedules => _allSchedules;
  List<DefectAlert> get defectAlerts => _defectAlerts;
  bool get isLoading => _isLoading;
  String? get error => _error;

  Future<void> fetchWorkOrders() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _workOrders = await _repository.getWorkOrders();
      _allSchedules = await _repository.getAllSchedules();
      _defectAlerts = await _repository.getAllDefectAlerts();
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
    DateTime? scheduledAt,
    bool? isMetricMeasurement,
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
      scheduledAt: scheduledAt,
      isMetricMeasurement: isMetricMeasurement ?? false,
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
        scheduledAt: scheduledAt,
        isMetricMeasurement: isMetricMeasurement,
      );
      // Fetch fresh to get actual IDs
      fetchWorkOrders();
    } catch (e) {
      _error = 'Failed to create work order.';
      notifyListeners();
    }
  }

  Future<void> updateWorkOrder(
    String workOrderId, {
    required String title,
    String? description,
    required String assetId,
    required String priority,
    String? assignedTo,
    String? type,
    String? maintenanceCategory,
    String? maintenanceType,
    DateTime? scheduledAt,
    bool? isMetricMeasurement,
    required String status,
  }) async {
    try {
      await _repository.updateWorkOrder(
        workOrderId,
        title: title,
        description: description,
        assetId: assetId,
        priority: priority,
        assignedTo: assignedTo,
        type: type,
        maintenanceCategory: maintenanceCategory,
        maintenanceType: maintenanceType,
        scheduledAt: scheduledAt,
        isMetricMeasurement: isMetricMeasurement,
        status: status,
      );
      // Fetch fresh to get actual IDs
      fetchWorkOrders();
    } catch (e) {
      _error = 'Failed to update work order.';
      notifyListeners();
      rethrow;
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

  Future<String?> startWork(String workOrderId) async {
    final index = _workOrders.indexWhere((w) => w.id == workOrderId);
    if (index == -1) return null;

    final originalStatus = _workOrders[index].status;
    _workOrders[index] = _workOrders[index].copyWith(status: 'IN_PROGRESS');
    notifyListeners();

    try {
      await _repository.startWorkOrder(workOrderId);
      
      final type = _workOrders[index].type;
      
      if (type == 'INTERVENTION') {
        final invId = await _repository.createIntervention(workOrderId, {
          'description': 'Started intervention',
          'performed_by': '00000000-0000-0000-0000-000000000000', // Mock UUID
        });
        await _repository.startIntervention(workOrderId, invId);
        return invId;
      } else {
        final insId = await _repository.createInspection(workOrderId, {
          'observations': 'Started inspection',
          'performed_by': '00000000-0000-0000-0000-000000000000', // Mock UUID
        });
        await _repository.startInspection(workOrderId, insId);
        return insId;
      }
    } catch (e) {
      _workOrders[index] = _workOrders[index].copyWith(status: originalStatus);
      _error = 'Failed to start work.';
      notifyListeners();
      return null;
    }
  }

  Future<void> completeIntervention(String workOrderId, String interventionId, Map<String, dynamic> data) async {
    final index = _workOrders.indexWhere((w) => w.id == workOrderId);
    if (index == -1) return;

    final originalStatus = _workOrders[index].status;
    _workOrders[index] = _workOrders[index].copyWith(status: 'COMPLETED');
    notifyListeners();

    try {
      await _repository.updateIntervention(workOrderId, interventionId, data);
      await _repository.endIntervention(workOrderId, interventionId);
    } catch (e) {
      _workOrders[index] = _workOrders[index].copyWith(status: originalStatus);
      _error = 'Failed to end intervention.';
      notifyListeners();
    }
  }

  Future<void> completeInspection(String workOrderId, String inspectionId, Map<String, dynamic> data) async {
    final index = _workOrders.indexWhere((w) => w.id == workOrderId);
    if (index == -1) return;

    final originalStatus = _workOrders[index].status;
    _workOrders[index] = _workOrders[index].copyWith(status: 'COMPLETED');
    notifyListeners();

    try {
      await _repository.updateInspection(workOrderId, inspectionId, data);
      await _repository.endInspection(workOrderId, inspectionId);
    } catch (e) {
      _workOrders[index] = _workOrders[index].copyWith(status: originalStatus);
      _error = 'Failed to end inspection.';
      notifyListeners();
    }
  }

  Future<void> fetchAssetSchedulesAndReadings(String assetId) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final results = await Future.wait([
        _repository.getAssetSchedules(assetId),
        _repository.getAssetReadings(assetId),
      ]);
      _assetSchedules = results[0] as List<MaintenanceSchedule>;
      _assetReadings = results[1] as List<CounterReading>;
    } catch (e) {
      _error = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> createSchedule(Map<String, dynamic> data) async {
    try {
      await _repository.createSchedule(data);
      if (data.containsKey('asset_id')) {
        await fetchAssetSchedulesAndReadings(data['asset_id']);
      }
    } catch (e) {
      _error = 'Failed to create schedule: $e';
      notifyListeners();
    }
  }

  Future<void> createReading(Map<String, dynamic> data) async {
    try {
      await _repository.createReading(data);
      if (data.containsKey('asset_id')) {
        await fetchAssetSchedulesAndReadings(data['asset_id']);
      }
    } catch (e) {
      _error = 'Failed to log reading: $e';
      notifyListeners();
    }
  }

  // ---------------------------------------------------------------------------
  // Defect Alerts
  // ---------------------------------------------------------------------------

  Future<void> fetchDefectAlerts() async {
    _isLoading = true;
    _error = null;
    notifyListeners();
    try {
      _defectAlerts = await _repository.getAllDefectAlerts();
    } catch (e) {
      _error = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> createDefectAlert(String assetId, String title, String description, List<int> imageBytes, String filename) async {
    _isLoading = true;
    _error = null;
    notifyListeners();
    try {
      await _repository.createDefectAlert(assetId, title, description, imageBytes, filename);
      await fetchDefectAlerts();
    } catch (e) {
      _error = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> reviewDefectAlert(String id, String status, {String? reviewNotes}) async {
    _isLoading = true;
    _error = null;
    notifyListeners();
    try {
      await _repository.reviewDefectAlert(id, status, reviewNotes: reviewNotes);
      await fetchDefectAlerts();
      // Also fetch work orders because an approved alert creates a WO
      if (status == 'APPROVED') {
        _workOrders = await _repository.getWorkOrders();
      }
    } catch (e) {
      _error = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
}
