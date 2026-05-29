import 'dart:convert';
import '../../../../../core/network_client.dart';
import '../../../domain/models/work_order.dart';

class WorkOrderApiClient {
  final NetworkClient networkClient;

  WorkOrderApiClient({required this.networkClient});

  Future<List<WorkOrder>> getWorkOrders() async {
    final response = await networkClient.get('/maintenance/work-orders');
    
    if (response.statusCode == 200) {
      final decoded = json.decode(response.body);
      final List<dynamic> data = _extractList(decoded);
      return data.map((json) => WorkOrder.fromJson(json)).toList();
    } else {
      throw Exception('Failed to load work orders: ${response.statusCode}');
    }
  }

  Future<WorkOrder> createWorkOrder({
    required String title,
    String? description,
    required String assetId,
    required String priority,
    String? assignedTo,
  }) async {
    final response = await networkClient.post(
      '/maintenance/work-orders',
      data: {
        'title': title,
        if (description != null) 'description': description,
        'asset_id': assetId,
        'priority': priority,
        if (assignedTo != null) 'assigned_to': assignedTo,
      },
    );
    if (response.statusCode == 201) {
      return WorkOrder.fromJson(json.decode(response.body) as Map<String, dynamic>);
    }
    throw Exception('Failed to create work order: ${response.statusCode}');
  }

  Future<WorkOrder> updateWorkOrder(
    String id, {
    String? title,
    String? description,
    String? status,
    String? priority,
    String? assignedTo,
  }) async {
    final Map<String, dynamic> data = {};
    if (title != null) data['title'] = title;
    if (description != null) data['description'] = description;
    if (status != null) data['status'] = status;
    if (priority != null) data['priority'] = priority;
    if (assignedTo != null) data['assigned_to'] = assignedTo;

    final response = await networkClient.put(
      '/maintenance/work-orders/$id',
      data: data,
    );
    if (response.statusCode == 200) {
      return WorkOrder.fromJson(json.decode(response.body) as Map<String, dynamic>);
    }
    throw Exception('Failed to update work order: ${response.statusCode}');
  }

  Future<Intervention> addIntervention(
    String workOrderId, {
    required String description,
    required String performedBy,
  }) async {
    final response = await networkClient.post(
      '/maintenance/work-orders/$workOrderId/interventions',
      data: {
        'description': description,
        'performed_by': performedBy,
      },
    );
    if (response.statusCode == 201) {
      return Intervention.fromJson(json.decode(response.body) as Map<String, dynamic>);
    }
    throw Exception('Failed to add intervention: ${response.statusCode}');
  }

  List<dynamic> _extractList(dynamic decoded) {
    if (decoded is List) {
      return decoded;
    } else if (decoded is Map && decoded.containsKey('data')) {
      final data = decoded['data'];
      if (data is List) return data;
    }
    throw Exception('Unexpected JSON format: expected a List or {"data": [...]}');
  }
}
