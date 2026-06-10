import 'dart:convert';
import '../../../../../core/network_client.dart';
import '../../../domain/models/work_order.dart';

class MaintenanceApiClient {
  final NetworkClient networkClient;

  MaintenanceApiClient({required this.networkClient});

  Future<List<WorkOrder>> getWorkOrders() async {
    final response = await networkClient.get('/maintenance/work-orders');
    if (response.statusCode == 200) {
      final List<dynamic> body = jsonDecode(response.body);
      return body.map((e) => WorkOrder.fromMap(e as Map<String, dynamic>)).toList();
    }
    throw Exception('Failed to fetch work orders: ${response.body}');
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
    final response = await networkClient.post(
      '/maintenance/work-orders',
      data: {
        'title': title,
        if (description != null) 'description': description,
        'asset_id': assetId,
        'priority': priority,
        if (assignedTo != null) 'assigned_to': assignedTo,
        if (type != null) 'type': type,
        if (maintenanceCategory != null) 'maintenance_category': maintenanceCategory,
        if (maintenanceType != null) 'maintenance_type': maintenanceType,
        if (scheduledAt != null) 'scheduled_at': scheduledAt.toUtc().toIso8601String(),
        if (isMetricMeasurement != null) 'is_metric_measurement': isMetricMeasurement,
      },
    );
    if (response.statusCode != 200 && response.statusCode != 201) {
      throw Exception('Failed to create work order: ${response.body}');
    }
  }

  Future<void> startWorkOrder(String workOrderId) async {
    final response = await networkClient.post(
      '/maintenance/work-orders/$workOrderId/start',
    );
    if (response.statusCode != 200) {
      throw Exception('Failed to start work order: ${response.body}');
    }
  }

  Future<String> createIntervention(String workOrderId, Map<String, dynamic> data) async {
    final response = await networkClient.post(
      '/maintenance/work-orders/$workOrderId/interventions',
      data: data,
    );
    if (response.statusCode != 200 && response.statusCode != 201) {
      throw Exception('Failed to create intervention: ${response.body}');
    }
    final body = jsonDecode(response.body);
    return body['id'];
  }

  Future<void> startIntervention(String workOrderId, String interventionId) async {
    final response = await networkClient.post(
      '/maintenance/work-orders/$workOrderId/interventions/$interventionId/start',
    );
    if (response.statusCode != 200) {
      throw Exception('Failed to start intervention: ${response.body}');
    }
  }

  Future<void> updateIntervention(String workOrderId, String interventionId, Map<String, dynamic> data) async {
    final response = await networkClient.put(
      '/maintenance/work-orders/$workOrderId/interventions/$interventionId',
      data: data,
    );
    if (response.statusCode != 200) {
      throw Exception('Failed to update intervention: ${response.body}');
    }
  }

  Future<void> endIntervention(String workOrderId, String interventionId) async {
    final response = await networkClient.post(
      '/maintenance/work-orders/$workOrderId/interventions/$interventionId/end',
    );
    if (response.statusCode != 200) {
      throw Exception('Failed to end intervention: ${response.body}');
    }
  }

  Future<String> createInspection(String workOrderId, Map<String, dynamic> data) async {
    final response = await networkClient.post(
      '/maintenance/work-orders/$workOrderId/inspections',
      data: data,
    );
    if (response.statusCode != 200 && response.statusCode != 201) {
      throw Exception('Failed to create inspection: ${response.body}');
    }
    final body = jsonDecode(response.body);
    return body['id'];
  }

  Future<void> startInspection(String workOrderId, String inspectionId) async {
    final response = await networkClient.post(
      '/maintenance/work-orders/$workOrderId/inspections/$inspectionId/start',
    );
    if (response.statusCode != 200) {
      throw Exception('Failed to start inspection: ${response.body}');
    }
  }

  Future<void> updateInspection(String workOrderId, String inspectionId, Map<String, dynamic> data) async {
    final response = await networkClient.put(
      '/maintenance/work-orders/$workOrderId/inspections/$inspectionId',
      data: data,
    );
    if (response.statusCode != 200) {
      throw Exception('Failed to update inspection: ${response.body}');
    }
  }

  Future<void> endInspection(String workOrderId, String inspectionId) async {
    final response = await networkClient.post(
      '/maintenance/work-orders/$workOrderId/inspections/$inspectionId/end',
    );
    if (response.statusCode != 200) {
      throw Exception('Failed to end inspection: ${response.body}');
    }
  }

  Future<void> updateWorkOrderStatus(String workOrderId, String status) async {
    final response = await networkClient.put(
      '/maintenance/work-orders/$workOrderId',
      data: {'status': status},
    );
    if (response.statusCode != 200) {
      throw Exception('Failed to update work order status: ${response.body}');
    }
  }
}
