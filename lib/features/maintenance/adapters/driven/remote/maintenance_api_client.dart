import 'dart:convert';
import '../../../../../core/network_client.dart';
import 'package:http/http.dart' as http;
import '../../../domain/models/work_order.dart';
import '../../../domain/models/maintenance_schedule.dart';
import '../../../domain/models/counter_reading.dart';
import '../../../domain/models/defect_alert.dart';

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
    String? maintenanceCategory,
    String? maintenanceType,
    DateTime? scheduledStartDate,
    DateTime? scheduledEndDate,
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
        if (maintenanceCategory != null) 'maintenance_category': maintenanceCategory,
        if (maintenanceType != null) 'maintenance_type': maintenanceType,
        if (scheduledStartDate != null) 'scheduled_start_date': scheduledStartDate.toUtc().toIso8601String(),
        if (scheduledEndDate != null) 'scheduled_end_date': scheduledEndDate.toUtc().toIso8601String(),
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

  Future<String> createInspection(Map<String, dynamic> data) async {
    final response = await networkClient.post(
      '/maintenance/inspections',
      data: data,
    );
    if (response.statusCode != 200 && response.statusCode != 201) {
      throw Exception('Failed to create inspection: ${response.body}');
    }
    final body = jsonDecode(response.body);
    return body['id'];
  }

  Future<void> startInspection(String inspectionId) async {
    final response = await networkClient.post(
      '/maintenance/inspections/$inspectionId/start',
    );
    if (response.statusCode != 200) {
      throw Exception('Failed to start inspection: ${response.body}');
    }
  }

  Future<void> updateInspection(String inspectionId, Map<String, dynamic> data) async {
    final response = await networkClient.put(
      '/maintenance/inspections/$inspectionId',
      data: data,
    );
    if (response.statusCode != 200) {
      throw Exception('Failed to update inspection: ${response.body}');
    }
  }

  Future<void> endInspection(String inspectionId) async {
    final response = await networkClient.post(
      '/maintenance/inspections/$inspectionId/end',
    );
    if (response.statusCode != 200) {
      throw Exception('Failed to end inspection: ${response.body}');
    }
  }

  Future<void> updateWorkOrder(
    String workOrderId, {
    required String title,
    String? description,
    required String assetId,
    required String priority,
    String? assignedTo,
    String? maintenanceCategory,
    String? maintenanceType,
    DateTime? scheduledStartDate,
    DateTime? scheduledEndDate,
    bool? isMetricMeasurement,
    required String status,
  }) async {
    final response = await networkClient.put(
      '/maintenance/work-orders/$workOrderId',
      data: {
        'title': title,
        if (description != null) 'description': description,
        'asset_id': assetId,
        'priority': priority,
        if (assignedTo != null) 'assigned_to': assignedTo,
        if (maintenanceCategory != null) 'maintenance_category': maintenanceCategory,
        if (maintenanceType != null) 'maintenance_type': maintenanceType,
        if (scheduledStartDate != null) 'scheduled_start_date': scheduledStartDate.toUtc().toIso8601String(),
        if (scheduledEndDate != null) 'scheduled_end_date': scheduledEndDate.toUtc().toIso8601String(),
        if (isMetricMeasurement != null) 'is_metric_measurement': isMetricMeasurement,
        'status': status,
      },
    );
    if (response.statusCode != 200) {
      throw Exception('Failed to update work order: ${response.body}');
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

  Future<List<MaintenanceSchedule>> getAssetSchedules(String assetId) async {
    final response = await networkClient.get('/maintenance/schedules/asset/$assetId');
    if (response.statusCode == 200) {
      final List<dynamic> body = jsonDecode(response.body);
      return body.map((e) => MaintenanceSchedule.fromJson(e as Map<String, dynamic>)).toList();
    }
    throw Exception('Failed to fetch schedules: ${response.body}');
  }

  Future<void> createSchedule(Map<String, dynamic> data) async {
    final response = await networkClient.post(
      '/maintenance/schedules',
      data: data,
    );
    if (response.statusCode != 200 && response.statusCode != 201) {
      throw Exception('Failed to create schedule: ${response.body}');
    }
  }

  Future<List<CounterReading>> getAssetReadings(String assetId) async {
    final response = await networkClient.get('/maintenance/readings/asset/$assetId');
    if (response.statusCode == 200) {
      final List<dynamic> body = jsonDecode(response.body);
      return body.map((e) => CounterReading.fromJson(e as Map<String, dynamic>)).toList();
    }
    throw Exception('Failed to fetch readings: ${response.body}');
  }

  Future<List<Map<String, dynamic>>> getAllSchedules() async {
    final response = await networkClient.get('/maintenance/schedules');
    if (response.statusCode == 200) {
      return List<Map<String, dynamic>>.from(jsonDecode(response.body));
    }
    throw Exception('Failed to get all schedules: ${response.statusCode}');
  }

  Future<void> createReading(Map<String, dynamic> data) async {
    final response = await networkClient.post(
      '/maintenance/readings',
      data: data,
    );
    if (response.statusCode != 200 && response.statusCode != 201) {
      throw Exception('Failed to record counter reading: ${response.body}');
    }
  }

  // ---------------------------------------------------------------------------
  // Defect Alerts
  // ---------------------------------------------------------------------------

  Future<void> createDefectAlert(String assetId, String title, String description, List<int> imageBytes, String filename) async {
    final request = http.MultipartRequest('POST', Uri.parse('/maintenance/alerts'));
    request.fields['asset_id'] = assetId;
    request.fields['title'] = title;
    request.fields['description'] = description;
    
    request.files.add(http.MultipartFile.fromBytes(
      'image',
      imageBytes,
      filename: filename,
    ));

    final response = await networkClient.sendMultipart(request);
    if (response.statusCode != 200 && response.statusCode != 201) {
      final resStr = await response.stream.bytesToString();
      throw Exception('Failed to create defect alert: $resStr');
    }
  }

  Future<List<DefectAlert>> getAllDefectAlerts() async {
    final response = await networkClient.get('/maintenance/alerts');
    if (response.statusCode == 200) {
      final List<dynamic> body = jsonDecode(response.body);
      return body.map((e) => DefectAlert.fromJson(e as Map<String, dynamic>)).toList();
    }
    throw Exception('Failed to fetch defect alerts: ${response.body}');
  }

  Future<void> reviewDefectAlert(String id, String status, {String? reviewNotes}) async {
    final response = await networkClient.put(
      '/maintenance/alerts/$id/review',
      data: {
        'status': status,
        if (reviewNotes != null) 'review_notes': reviewNotes,
      },
    );
    if (response.statusCode != 200) {
      throw Exception('Failed to review defect alert: ${response.body}');
    }
  }
}
