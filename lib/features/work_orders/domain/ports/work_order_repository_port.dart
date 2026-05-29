import '../models/work_order.dart';

abstract class WorkOrderRepositoryPort {
  Future<List<WorkOrder>> getWorkOrders();
  
  Future<WorkOrder> createWorkOrder({
    required String title,
    String? description,
    required String assetId,
    required String priority,
    String? assignedTo,
  });

  Future<WorkOrder> updateWorkOrder(
    String id, {
    String? title,
    String? description,
    String? status,
    String? priority,
    String? assignedTo,
  });

  Future<Intervention> addIntervention(
    String workOrderId, {
    required String description,
    required String performedBy,
  });
}
