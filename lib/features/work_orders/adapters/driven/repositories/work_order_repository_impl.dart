import '../../../domain/models/work_order.dart';
import '../../../domain/ports/work_order_repository_port.dart';
import '../remote/work_order_api_client.dart';

class WorkOrderRepositoryImpl implements WorkOrderRepositoryPort {
  final WorkOrderApiClient remoteClient;

  WorkOrderRepositoryImpl({required this.remoteClient});

  @override
  Future<List<WorkOrder>> getWorkOrders() async {
    return await remoteClient.getWorkOrders();
  }

  @override
  Future<WorkOrder> createWorkOrder({
    required String title,
    String? description,
    required String assetId,
    required String priority,
    String? assignedTo,
  }) async {
    return await remoteClient.createWorkOrder(
      title: title,
      description: description,
      assetId: assetId,
      priority: priority,
      assignedTo: assignedTo,
    );
  }

  @override
  Future<WorkOrder> updateWorkOrder(
    String id, {
    String? title,
    String? description,
    String? status,
    String? priority,
    String? assignedTo,
  }) async {
    return await remoteClient.updateWorkOrder(
      id,
      title: title,
      description: description,
      status: status,
      priority: priority,
      assignedTo: assignedTo,
    );
  }

  @override
  Future<Intervention> addIntervention(
    String workOrderId, {
    required String description,
    required String performedBy,
  }) async {
    return await remoteClient.addIntervention(
      workOrderId,
      description: description,
      performedBy: performedBy,
    );
  }
}
