import 'dart:convert';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:connectivity_plus/connectivity_plus.dart';

import '../../../domain/models/work_order.dart';
import '../../../domain/models/maintenance_schedule.dart';
import '../../../domain/models/counter_reading.dart';
import '../../../domain/models/sync_action.dart';
import '../../../domain/models/defect_alert.dart';
import '../../../domain/ports/maintenance_repository_port.dart';
import '../remote/maintenance_api_client.dart';
import '../persistence/maintenance_local_db.dart';

class MaintenanceRepositoryImpl implements MaintenanceRepositoryPort {
  final MaintenanceApiClient _apiClient;
  final MaintenanceLocalDb _localDb;

  MaintenanceRepositoryImpl(this._apiClient, this._localDb) {
    _listenToConnectivity();
  }

  void _listenToConnectivity() {
    Connectivity().onConnectivityChanged.listen((List<ConnectivityResult> results) {
      if (results.isNotEmpty && results.first != ConnectivityResult.none) {
        if (!kIsWeb) syncOfflineActions();
      }
    });
  }

  @override
  Future<List<WorkOrder>> getWorkOrders() async {
    try {
      final workOrders = await _apiClient.getWorkOrders();
      if (!kIsWeb) {
        await _localDb.cacheWorkOrders(workOrders);
      }
      return workOrders;
    } catch (e, st) {
      print('FAILED TO FETCH WORK ORDERS: $e\n$st');
      if (!kIsWeb) {
        return await _localDb.getCachedWorkOrders();
      }
      return []; // Return empty list instead of rethrowing to prevent UI crashes if offline on web
    }
  }

  @override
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
    if (kIsWeb) {
      await _apiClient.createWorkOrder(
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
      return;
    }

    final action = SyncAction(
      workOrderId: 'temp-${DateTime.now().millisecondsSinceEpoch}',
      actionType: 'CREATE_WORK_ORDER',
      payloadJson: jsonEncode({
        'title': title,
        'description': description,
        'assetId': assetId,
        'priority': priority,
        'assignedTo': assignedTo,
        'type': type,
        'maintenanceCategory': maintenanceCategory,
        'maintenanceType': maintenanceType,
        'scheduledAt': scheduledAt?.toIso8601String(),
        'isMetricMeasurement': isMetricMeasurement,
      }),
      createdAt: DateTime.now(),
    );
    await _localDb.addSyncAction(action);
    syncOfflineActions();
  }

  @override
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
    if (kIsWeb) {
      await _apiClient.updateWorkOrder(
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
      return;
    }

    final action = SyncAction(
      workOrderId: workOrderId,
      actionType: 'UPDATE_WORK_ORDER',
      payloadJson: jsonEncode({
        'title': title,
        'description': description,
        'assetId': assetId,
        'priority': priority,
        'assignedTo': assignedTo,
        'type': type,
        'maintenanceCategory': maintenanceCategory,
        'maintenanceType': maintenanceType,
        'scheduledAt': scheduledAt?.toIso8601String(),
        'isMetricMeasurement': isMetricMeasurement,
        'status': status,
      }),
      createdAt: DateTime.now(),
    );
    await _localDb.addSyncAction(action);
    syncOfflineActions();
  }

  @override
  Future<void> syncOfflineActions() async {
    if (kIsWeb) return;
    final actions = await _localDb.getPendingSyncActions();
    for (var action in actions) {
      try {
        if (action.actionType == 'START_INTERVENTION') {
          final payload = jsonDecode(action.payloadJson);
          await _apiClient.startIntervention(action.workOrderId, payload['interventionId']);
        } else if (action.actionType == 'CREATE_WORK_ORDER') {
          final payload = jsonDecode(action.payloadJson);
          await _apiClient.createWorkOrder(
            title: payload['title'],
            description: payload['description'],
            assetId: payload['assetId'],
            priority: payload['priority'],
            assignedTo: payload['assignedTo'],
            type: payload['type'],
            maintenanceCategory: payload['maintenanceCategory'],
            maintenanceType: payload['maintenanceType'],
            scheduledAt: payload['scheduledAt'] != null ? DateTime.parse(payload['scheduledAt']) : null,
            isMetricMeasurement: payload['isMetricMeasurement'],
          );
        } else if (action.actionType == 'UPDATE_WORK_ORDER') {
          final payload = jsonDecode(action.payloadJson);
          await _apiClient.updateWorkOrder(
            action.workOrderId,
            title: payload['title'],
            description: payload['description'],
            assetId: payload['assetId'],
            priority: payload['priority'],
            assignedTo: payload['assignedTo'],
            type: payload['type'],
            maintenanceCategory: payload['maintenanceCategory'],
            maintenanceType: payload['maintenanceType'],
            scheduledAt: payload['scheduledAt'] != null ? DateTime.parse(payload['scheduledAt']) : null,
            isMetricMeasurement: payload['isMetricMeasurement'],
            status: payload['status'],
          );
        } else if (action.actionType == 'CREATE_INSPECTION') {
          final payload = jsonDecode(action.payloadJson);
          await _apiClient.createInspection(action.workOrderId, payload['data']);
        } else if (action.actionType == 'UPDATE_INTERVENTION') {
          final payload = jsonDecode(action.payloadJson);
          await _apiClient.updateIntervention(action.workOrderId, payload['interventionId'], payload['data']);
        } else if (action.actionType == 'END_INTERVENTION') {
          final payload = jsonDecode(action.payloadJson);
          await _apiClient.endIntervention(action.workOrderId, payload['interventionId']);
        } else if (action.actionType == 'START_INSPECTION') {
          final payload = jsonDecode(action.payloadJson);
          await _apiClient.startInspection(action.workOrderId, payload['inspectionId']);
        } else if (action.actionType == 'UPDATE_INSPECTION') {
          final payload = jsonDecode(action.payloadJson);
          await _apiClient.updateInspection(action.workOrderId, payload['inspectionId'], payload['data']);
        } else if (action.actionType == 'END_INSPECTION') {
          final payload = jsonDecode(action.payloadJson);
          await _apiClient.endInspection(action.workOrderId, payload['inspectionId']);
        } else if (action.actionType == 'UPDATE_STATUS') {
          final payload = jsonDecode(action.payloadJson);
          await _apiClient.updateWorkOrderStatus(action.workOrderId, payload['status']);
        }
        
        // Remove from queue upon success
        if (action.id != null) {
          await _localDb.removeSyncAction(action.id!);
        }
      } catch (e) {
        print('Failed to sync action ${action.id}: $e');
        // We leave it in the DB to retry later, unless it's a 4xx error.
      }
    }
  }

  @override
  Future<void> startWorkOrder(String workOrderId) async {
    await _apiClient.startWorkOrder(workOrderId);
  }

  @override
  Future<String> createIntervention(String workOrderId, Map<String, dynamic> data) async {
    return await _apiClient.createIntervention(workOrderId, data);
  }

  @override
  Future<void> startIntervention(String workOrderId, String interventionId) async {
    if (kIsWeb) {
      await _apiClient.startIntervention(workOrderId, interventionId);
      return;
    }
    final action = SyncAction(
      workOrderId: workOrderId,
      actionType: 'START_INTERVENTION',
      payloadJson: jsonEncode({'interventionId': interventionId}),
      createdAt: DateTime.now(),
    );
    await _localDb.addSyncAction(action);
    syncOfflineActions();
  }

  @override
  Future<void> updateIntervention(String workOrderId, String interventionId, Map<String, dynamic> data) async {
    if (kIsWeb) {
      await _apiClient.updateIntervention(workOrderId, interventionId, data);
      return;
    }
    final action = SyncAction(
      workOrderId: workOrderId,
      actionType: 'UPDATE_INTERVENTION',
      payloadJson: jsonEncode({'interventionId': interventionId, 'data': data}),
      createdAt: DateTime.now(),
    );
    await _localDb.addSyncAction(action);
    syncOfflineActions();
  }

  @override
  Future<void> endIntervention(String workOrderId, String interventionId) async {
    if (kIsWeb) {
      await _apiClient.endIntervention(workOrderId, interventionId);
      return;
    }
    final action = SyncAction(
      workOrderId: workOrderId,
      actionType: 'END_INTERVENTION',
      payloadJson: jsonEncode({'interventionId': interventionId}),
      createdAt: DateTime.now(),
    );
    await _localDb.addSyncAction(action);
    syncOfflineActions();
  }

  @override
  Future<String> createInspection(String workOrderId, Map<String, dynamic> data) async {
    return await _apiClient.createInspection(workOrderId, data);
  }

  @override
  Future<void> startInspection(String workOrderId, String inspectionId) async {
    if (kIsWeb) {
      await _apiClient.startInspection(workOrderId, inspectionId);
      return;
    }
    final action = SyncAction(
      workOrderId: workOrderId,
      actionType: 'START_INSPECTION',
      payloadJson: jsonEncode({'inspectionId': inspectionId}),
      createdAt: DateTime.now(),
    );
    await _localDb.addSyncAction(action);
    syncOfflineActions();
  }

  @override
  Future<void> updateInspection(String workOrderId, String inspectionId, Map<String, dynamic> data) async {
    if (kIsWeb) {
      await _apiClient.updateInspection(workOrderId, inspectionId, data);
      return;
    }
    final action = SyncAction(
      workOrderId: workOrderId,
      actionType: 'UPDATE_INSPECTION',
      payloadJson: jsonEncode({'inspectionId': inspectionId, 'data': data}),
      createdAt: DateTime.now(),
    );
    await _localDb.addSyncAction(action);
    syncOfflineActions();
  }

  @override
  Future<void> endInspection(String workOrderId, String inspectionId) async {
    if (kIsWeb) {
      await _apiClient.endInspection(workOrderId, inspectionId);
      return;
    }
    final action = SyncAction(
      workOrderId: workOrderId,
      actionType: 'END_INSPECTION',
      payloadJson: jsonEncode({'inspectionId': inspectionId}),
      createdAt: DateTime.now(),
    );
    await _localDb.addSyncAction(action);
    syncOfflineActions();
  }

  @override
  Future<void> updateWorkOrderStatus(String workOrderId, String status) async {
    if (kIsWeb) {
      await _apiClient.updateWorkOrderStatus(workOrderId, status);
      return;
    }
    final action = SyncAction(
      workOrderId: workOrderId,
      actionType: 'UPDATE_STATUS',
      payloadJson: jsonEncode({'status': status}),
      createdAt: DateTime.now(),
    );
    await _localDb.addSyncAction(action);
    syncOfflineActions();
  }

  @override
  Future<List<MaintenanceSchedule>> getAssetSchedules(String assetId) async {
    return await _apiClient.getAssetSchedules(assetId);
  }

  @override
  Future<List<MaintenanceSchedule>> getAllSchedules() async {
    final list = await _apiClient.getAllSchedules();
    return list.map((json) => MaintenanceSchedule.fromJson(json)).toList();
  }

  @override
  Future<void> createSchedule(Map<String, dynamic> data) async {
    if (kIsWeb) {
      await _apiClient.createSchedule(data);
      return;
    }
    // For now, offline sync is skipped for schedules. Just call directly.
    await _apiClient.createSchedule(data);
  }

  @override
  Future<List<CounterReading>> getAssetReadings(String assetId) async {
    return await _apiClient.getAssetReadings(assetId);
  }

  @override
  Future<void> createReading(Map<String, dynamic> data) async {
    if (kIsWeb) {
      await _apiClient.createReading(data);
      return;
    }
    await _apiClient.createReading(data);
  }

  @override
  Future<void> createDefectAlert(String assetId, String title, String description, List<int> imageBytes, String filename) async {
    await _apiClient.createDefectAlert(assetId, title, description, imageBytes, filename);
  }

  @override
  Future<List<DefectAlert>> getAllDefectAlerts() async {
    return await _apiClient.getAllDefectAlerts();
  }

  @override
  Future<void> reviewDefectAlert(String id, String status, {String? reviewNotes}) async {
    await _apiClient.reviewDefectAlert(id, status, reviewNotes: reviewNotes);
  }
}
