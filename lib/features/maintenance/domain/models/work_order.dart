import 'dart:convert';

class WorkOrder {
  final String id;
  final String title;
  final String description;
  final String assetId;
  final String assetName;
  final String type;
  final String priority;
  final String status;
  final String maintenanceCategory;
  final String maintenanceType;
  final DateTime? scheduledAt;
  final String? assignedToId;
  final DateTime createdAt;
  final DateTime updatedAt;
  final List<dynamic> interventions;
  final List<dynamic> inspections;

  WorkOrder({
    required this.id,
    required this.title,
    required this.description,
    required this.assetId,
    required this.assetName,
    required this.type,
    required this.priority,
    required this.status,
    required this.maintenanceCategory,
    required this.maintenanceType,
    this.scheduledAt,
    this.assignedToId,
    required this.createdAt,
    required this.updatedAt,
    this.interventions = const [],
    this.inspections = const [],
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'description': description,
      'assetId': assetId,
      'assetName': assetName,
      'type': type,
      'priority': priority,
      'status': status,
      'maintenanceCategory': maintenanceCategory,
      'maintenanceType': maintenanceType,
      'scheduledAt': scheduledAt?.toIso8601String(),
      'assignedToId': assignedToId,
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
      'interventionsJson': jsonEncode(interventions),
      'inspectionsJson': jsonEncode(inspections),
    };
  }

  factory WorkOrder.fromMap(Map<String, dynamic> map) {
    return WorkOrder(
      id: map['id'],
      title: map['title'],
      description: map['description'],
      assetId: map['assetId'] ?? map['asset_id'] ?? (map['asset'] is Map ? map['asset']['id'] : '') ?? '',
      assetName: map['assetName'] ?? map['asset_name'] ?? (map['asset'] is Map ? map['asset']['name'] : 'Unknown') ?? 'Unknown',
      type: map['type'] ?? '',
      priority: map['priority'] ?? '',
      status: map['status'] ?? '',
      maintenanceCategory: map['maintenanceCategory'] ?? map['maintenance_category'] ?? '',
      maintenanceType: map['maintenanceType'] ?? map['maintenance_type'] ?? '',
      scheduledAt: map['scheduledAt'] != null ? DateTime.parse(map['scheduledAt']) : (map['scheduled_at'] != null ? DateTime.parse(map['scheduled_at']) : null),
      assignedToId: map['assignedToId'] ?? (map['assigned_to'] is Map ? map['assigned_to']['id'] : map['assigned_to']),
      createdAt: map['createdAt'] != null ? DateTime.parse(map['createdAt']) : (map['created_at'] != null ? DateTime.parse(map['created_at']) : DateTime.now()),
      updatedAt: map['updatedAt'] != null ? DateTime.parse(map['updatedAt']) : (map['updated_at'] != null ? DateTime.parse(map['updated_at']) : DateTime.now()),
      interventions: map['interventionsJson'] != null ? jsonDecode(map['interventionsJson']) : (map['interventions'] ?? []),
      inspections: map['inspectionsJson'] != null ? jsonDecode(map['inspectionsJson']) : (map['inspections'] ?? []),
    );
  }

  WorkOrder copyWith({
    String? status,
    List<dynamic>? interventions,
  }) {
    return WorkOrder(
      id: id,
      title: title,
      description: description,
      assetId: assetId,
      assetName: assetName,
      type: type,
      priority: priority,
      status: status ?? this.status,
      maintenanceCategory: maintenanceCategory,
      maintenanceType: maintenanceType,
      scheduledAt: scheduledAt,
      assignedToId: assignedToId,
      createdAt: createdAt,
      updatedAt: updatedAt,
      interventions: interventions ?? this.interventions,
      inspections: inspections,
    );
  }
}
