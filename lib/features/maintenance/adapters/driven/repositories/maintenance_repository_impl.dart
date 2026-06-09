import 'dart:convert';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:connectivity_plus/connectivity_plus.dart';

import '../../../domain/models/work_order.dart';
import '../../../domain/models/sync_action.dart';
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
          );
        } else if (action.actionType == 'SUBMIT_MEASUREMENT') {
          final payload = jsonDecode(action.payloadJson);
          await _apiClient.submitMeasurement(action.workOrderId, payload['interventionId'], payload['data']);
        } else if (action.actionType == 'CREATE_INSPECTION') {
          final payload = jsonDecode(action.payloadJson);
          await _apiClient.createInspection(action.workOrderId, payload['data']);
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
    syncOfflineActions(); // Try syncing immediately
  }

  Future<void> submitMeasurement(String workOrderId, String interventionId, Map<String, dynamic> payload) async {
    if (kIsWeb) {
      await _apiClient.submitMeasurement(workOrderId, interventionId, payload);
      return;
    }
    final action = SyncAction(
      workOrderId: workOrderId,
      actionType: 'SUBMIT_MEASUREMENT',
      payloadJson: jsonEncode({'interventionId': interventionId, 'data': payload}),
      createdAt: DateTime.now(),
    );
    await _localDb.addSyncAction(action);
    syncOfflineActions(); // Try syncing immediately
  }

  @override
  Future<void> createInspection(String workOrderId, Map<String, dynamic> payload) async {
    if (kIsWeb) {
      await _apiClient.createInspection(workOrderId, payload);
      return;
    }
    final action = SyncAction(
      workOrderId: workOrderId,
      actionType: 'CREATE_INSPECTION',
      payloadJson: jsonEncode({'data': payload}),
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
}
