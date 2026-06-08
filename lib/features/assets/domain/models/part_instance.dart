import 'part_model.dart';
import 'supplier.dart';

class PartInstance {
  final String id;
  final String? equipmentInstanceId;
  final String partModelId;
  final PartModel? partModel;
  final String? supplierId;
  final Supplier? supplier;
  final String status;
  final String serialNumber;
  final String currentLocation;

  PartInstance({
    required this.id,
    this.equipmentInstanceId,
    required this.partModelId,
    this.partModel,
    this.supplierId,
    this.supplier,
    required this.status,
    required this.serialNumber,
    required this.currentLocation,
  });

  factory PartInstance.fromJson(Map<String, dynamic> json) {
    return PartInstance(
      id: json['id'] as String,
      equipmentInstanceId: json['equipment_instance_id'] as String?,
      partModelId: json['part_model_id'] as String,
      partModel: json['part_model'] != null 
          ? PartModel.fromJson(json['part_model'] as Map<String, dynamic>) 
          : null,
      supplierId: json['supplier_id'] as String?,
      supplier: json['supplier'] != null 
          ? Supplier.fromJson(json['supplier'] as Map<String, dynamic>) 
          : null,
      status: json['status'] as String? ?? 'OPERATIONAL',
      serialNumber: json['serial_number'] as String? ?? '',
      currentLocation: json['current_location'] as String? ?? '',

    );
  }
}
