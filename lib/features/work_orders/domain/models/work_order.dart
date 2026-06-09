import '../../../../core/models/resource_ref.dart';

class Intervention {
  final String id;
  final ResourceRef? workOrder;
  final String description;
  final ResourceRef performedBy;
  final DateTime? startedAt;
  final DateTime? endedAt;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  Intervention({
    required this.id,
    this.workOrder,
    this.description = '',
    required this.performedBy,
    this.startedAt,
    this.endedAt,
    this.createdAt,
    this.updatedAt,
  });

  factory Intervention.fromJson(Map<String, dynamic> json) {
    return Intervention(
      id: json['id'] as String,
      workOrder: json['work_order'] != null ? ResourceRef.fromJson(json['work_order'] as Map<String, dynamic>) : null,
      description: json['description'] as String? ?? '',
      performedBy: ResourceRef.fromJson(json['performed_by'] as Map<String, dynamic>? ?? {}),
      startedAt: json['started_at'] != null ? DateTime.parse(json['started_at'] as String) : null,
      endedAt: json['ended_at'] != null ? DateTime.parse(json['ended_at'] as String) : null,
      createdAt: json['created_at'] != null ? DateTime.parse(json['created_at'] as String) : null,
      updatedAt: json['updated_at'] != null ? DateTime.parse(json['updated_at'] as String) : null,
    );
  }
}

class WorkOrder {
  final String id;
  final String title;
  final String description;
  final ResourceRef asset;
  final String priority;
  final String status;
  final ResourceRef? assignedTo;
  final List<Intervention> interventions;
  final String? maintenanceCategory;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  WorkOrder({
    required this.id,
    required this.title,
    required this.description,
    required this.asset,
    required this.priority,
    required this.status,
    this.assignedTo,
    required this.interventions,
    this.maintenanceCategory,
    this.createdAt,
    this.updatedAt,
  });

  factory WorkOrder.fromJson(Map<String, dynamic> json) {
    var interventionsList = json['interventions'] as List? ?? [];
    List<Intervention> parsedInterventions = 
        interventionsList.map((i) => Intervention.fromJson(i as Map<String, dynamic>)).toList();

    return WorkOrder(
      id: json['id'] as String,
      title: json['title'] as String,
      description: json['description'] as String? ?? '',
      asset: ResourceRef.fromJson(json['asset'] as Map<String, dynamic>? ?? {}),
      priority: json['priority'] as String,
      status: json['status'] as String,
      assignedTo: json['assigned_to'] != null ? ResourceRef.fromJson(json['assigned_to'] as Map<String, dynamic>) : null,
      interventions: parsedInterventions,
      maintenanceCategory: json['maintenance_category'] as String?,
      createdAt: json['created_at'] != null ? DateTime.parse(json['created_at'] as String) : null,
      updatedAt: json['updated_at'] != null ? DateTime.parse(json['updated_at'] as String) : null,
    );
  }
}
