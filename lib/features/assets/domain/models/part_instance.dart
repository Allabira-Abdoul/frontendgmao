import 'part_model.dart';

class PartInstance {
  final String id;
  final String equipmentInstanceId;
  final String partModelId;
  final PartModel? partModel;
  final String status;

  PartInstance({
    required this.id,
    required this.equipmentInstanceId,
    required this.partModelId,
    this.partModel,
    required this.status,
  });

  factory PartInstance.fromJson(Map<String, dynamic> json) {
    return PartInstance(
      id: json['id'] as String,
      equipmentInstanceId: json['equipment_instance_id'] as String,
      partModelId: json['part_model_id'] as String,
      partModel: json['part_model'] != null 
          ? PartModel.fromJson(json['part_model'] as Map<String, dynamic>) 
          : null,
      status: json['status'] as String? ?? 'OPERATIONAL',
    );
  }
}
