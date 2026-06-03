import '../models/equipment_model.dart';
import '../models/part_model.dart';
import '../models/equipment_instance.dart';
import '../models/part_instance.dart';
import '../models/supplier.dart';
import '../models/measurement.dart';

abstract class AssetRepositoryPort {
  Future<List<EquipmentModel>> getEquipmentModels();
  Future<List<PartModel>> getPartModels();
  
  Future<EquipmentModel> createEquipmentModel({
    required String name,
    required String category,
    required String description,
  });

  Future<PartModel> createPartModel({
    required String name,
    required String category,
    int spareQuantity = 0,
  });

  Future<List<EquipmentInstance>> getEquipmentInstances();

  Future<EquipmentInstance> createEquipmentInstance({
    required String code,
    required String equipmentModelId,
    required String location,
    double purchaseValue = 0.0,
    required String purchaseDate,
  });

  Future<PartInstance> createPartInstance({
    required String equipmentInstanceId,
    required String partModelId,
  });

  // --- Suppliers ---
  Future<List<Supplier>> getSuppliers();
  
  Future<Supplier> createSupplier({
    required String name,
    String contactInfo = '',
  });

  Future<void> linkSupplierToEquipmentModel({
    required String modelId,
    required String supplierId,
    required String supplierReferenceCode,
    String? technicalDocReference,
  });

  Future<void> linkSupplierToPartModel({
    required String modelId,
    required String supplierId,
    required String supplierReferenceCode,
    String? technicalDocReference,
  });

  // --- Instances Additions ---
  Future<EquipmentInstance> getEquipmentInstanceById(String id);
  Future<EquipmentInstance> getEquipmentInstanceByCode(String code);

  Future<void> movePartInstance({
    required String partInstanceId,
    String? equipmentInstanceId,
    required String currentLocation,
  });

  Future<void> consumePart({
    required String partModelId,
    required int quantity,
    String? workOrderId,
    String? notes,
  });

  // --- Measurements ---
  Future<void> ingestMeasurement({
    String? equipmentInstanceId,
    String? partInstanceId,
    required String metricName,
    required double value,
    required String unit,
  });

  Future<List<Measurement>> getMeasurements({
    required String targetType,
    required String targetId,
  });
}
