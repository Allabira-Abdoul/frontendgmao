import '../models/work_order.dart';
import '../models/maintenance_schedule.dart';
import '../models/counter_reading.dart';
import '../models/defect_alert.dart';

abstract class MaintenanceRepositoryPort {
  Future<List<WorkOrder>> getWorkOrders();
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
  });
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
  });
  Future<void> syncOfflineActions();
  Future<void> startWorkOrder(String workOrderId);
  
  Future<String> createIntervention(String workOrderId, Map<String, dynamic> data);
  Future<void> startIntervention(String workOrderId, String interventionId);
  Future<void> updateIntervention(String workOrderId, String interventionId, Map<String, dynamic> data);
  Future<void> endIntervention(String workOrderId, String interventionId);

  Future<String> createInspection(String workOrderId, Map<String, dynamic> data);
  Future<void> startInspection(String workOrderId, String inspectionId);
  Future<void> updateInspection(String workOrderId, String inspectionId, Map<String, dynamic> data);
  Future<void> endInspection(String workOrderId, String inspectionId);

  Future<void> updateWorkOrderStatus(String workOrderId, String status);

  Future<List<MaintenanceSchedule>> getAssetSchedules(String assetId);
  Future<List<MaintenanceSchedule>> getAllSchedules();
  Future<void> createSchedule(Map<String, dynamic> data);
  Future<List<CounterReading>> getAssetReadings(String assetId);
  Future<void> createReading(Map<String, dynamic> data);

  Future<void> createDefectAlert(String assetId, String title, String description, List<int> imageBytes, String filename);
  Future<List<DefectAlert>> getAllDefectAlerts();
  Future<void> reviewDefectAlert(String id, String status, {String? reviewNotes});
}
