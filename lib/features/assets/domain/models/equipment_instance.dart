import 'equipment_model.dart';
import 'part_instance.dart';
import 'supplier.dart';

class EquipmentInstanceMaintenanceState {
  final String id;
  final String maintenanceRuleId;
  final EquipmentModelMaintenanceRule? rule;
  final DateTime? lastMaintenanceAt;
  final double? lastMaintenanceUsageHours;

  EquipmentInstanceMaintenanceState({
    required this.id,
    required this.maintenanceRuleId,
    this.rule,
    this.lastMaintenanceAt,
    this.lastMaintenanceUsageHours,
  });

  factory EquipmentInstanceMaintenanceState.fromJson(Map<String, dynamic> json) {
    return EquipmentInstanceMaintenanceState(
      id: json['id'] as String,
      maintenanceRuleId: json['maintenance_rule_id'] as String,
      rule: json['rule'] != null ? EquipmentModelMaintenanceRule.fromJson(json['rule'] as Map<String, dynamic>) : null,
      lastMaintenanceAt: json['last_maintenance_at'] != null ? DateTime.parse(json['last_maintenance_at'] as String) : null,
      lastMaintenanceUsageHours: (json['last_maintenance_usage_hours'] as num?)?.toDouble(),
    );
  }
}

class EquipmentInstance {
  final String id;
  final String code;
  final String equipmentModelId;
  final EquipmentModel? equipmentModel;
  final String? supplierId;
  final Supplier? supplier;
  final String status;
  final String location;
  final List<PartInstance> parts;
  final double usageHours;
  final List<EquipmentInstanceMaintenanceState> maintenanceStates;

  EquipmentInstance({
    required this.id,
    required this.code,
    required this.equipmentModelId,
    this.equipmentModel,
    this.supplierId,
    this.supplier,
    required this.status,
    required this.location,
    this.parts = const [],
    this.usageHours = 0.0,
    this.maintenanceStates = const [],
  });

  factory EquipmentInstance.fromJson(Map<String, dynamic> json) {
    return EquipmentInstance(
      id: json['id'] as String,
      code: json['code'] as String,
      equipmentModelId: json['equipment_model_id'] as String,
      equipmentModel: json['equipment_model'] != null 
          ? EquipmentModel.fromJson(json['equipment_model'] as Map<String, dynamic>) 
          : null,
      supplierId: json['supplier_id'] as String?,
      supplier: json['supplier'] != null 
          ? Supplier.fromJson(json['supplier'] as Map<String, dynamic>) 
          : null,
      status: json['status'] as String? ?? 'OPERATIONAL',
      location: json['location'] as String? ?? 'UNKNOWN',
      parts: (json['parts'] as List<dynamic>?)
              ?.map((p) => PartInstance.fromJson(p as Map<String, dynamic>))
              .toList() ??
          [],
      usageHours: (json['usage_hours'] as num?)?.toDouble() ?? 0.0,
      maintenanceStates: (json['maintenance_states'] as List<dynamic>?)
              ?.map((s) => EquipmentInstanceMaintenanceState.fromJson(s as Map<String, dynamic>))
              .toList() ??
          [],
    );
  }
}
