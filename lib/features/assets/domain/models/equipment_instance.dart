import 'equipment_model.dart';
import 'part_instance.dart';

class EquipmentInstance {
  final String id;
  final String code;
  final String equipmentModelId;
  final EquipmentModel? equipmentModel;
  final String status;
  final String location;
  final double purchaseValue;
  final DateTime purchaseDate;
  final List<PartInstance> parts;

  EquipmentInstance({
    required this.id,
    required this.code,
    required this.equipmentModelId,
    this.equipmentModel,
    required this.status,
    required this.location,
    required this.purchaseValue,
    required this.purchaseDate,
    this.parts = const [],
  });

  factory EquipmentInstance.fromJson(Map<String, dynamic> json) {
    return EquipmentInstance(
      id: json['id'] as String,
      code: json['code'] as String,
      equipmentModelId: json['equipment_model_id'] as String,
      equipmentModel: json['equipment_model'] != null 
          ? EquipmentModel.fromJson(json['equipment_model'] as Map<String, dynamic>) 
          : null,
      status: json['status'] as String? ?? 'OPERATIONAL',
      location: json['location'] as String? ?? 'UNKNOWN',
      purchaseValue: (json['purchase_value'] as num?)?.toDouble() ?? 0.0,
      purchaseDate: json['purchase_date'] != null 
          ? DateTime.parse(json['purchase_date'] as String) 
          : DateTime.now(),
      parts: (json['parts'] as List<dynamic>?)
              ?.map((p) => PartInstance.fromJson(p as Map<String, dynamic>))
              .toList() ??
          [],
    );
  }
}
