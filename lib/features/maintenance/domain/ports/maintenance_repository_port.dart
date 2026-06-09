import '../models/work_order.dart';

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
  });
  Future<void> syncOfflineActions();
  Future<void> startIntervention(String workOrderId, String interventionId);
  Future<void> submitMeasurement(String workOrderId, String interventionId, Map<String, dynamic> payload);
  Future<void> updateWorkOrderStatus(String workOrderId, String status);
  Future<void> createInspection(String workOrderId, Map<String, dynamic> data);
}
