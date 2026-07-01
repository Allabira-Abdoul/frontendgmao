import '../models/equipment_model.dart';
import '../models/part_model.dart';
import '../models/equipment_instance.dart';
import '../models/part_instance.dart';
import '../models/supplier.dart';


abstract class AssetRepositoryPort {
  Future<List<EquipmentModel>> getEquipmentModels();
  Future<List<PartModel>> getPartModels();
  
  Future<EquipmentModel> createEquipmentModel({
    required String name,
    required String category,
    required String description,
    List<Map<String, dynamic>> partRequirements = const [],
    List<Map<String, dynamic>> maintenanceRules = const [],
  });

  Future<EquipmentModel> updateEquipmentModel(
    String id, {
    String? name,
    String? category,
    String? description,
    List<Map<String, dynamic>>? partRequirements,
    List<Map<String, dynamic>>? maintenanceRules,
  });

  Future<PartModel> createPartModel({
    required String name,
    required String category,
    int spareQuantity = 0,
  });

  Future<PartModel> updatePartModel(
    String id, {
    String? name,
    String? category,
    int? spareQuantity,
    bool? isSerialized,
  });

  Future<List<EquipmentInstance>> getEquipmentInstances();

  Future<EquipmentInstance> createEquipmentInstance({
    required String code,
    required String equipmentModelId,
    required String location,
    String? supplierId,
  });

  Future<PartInstance> createPartInstance({
    String? equipmentInstanceId,
    required String partModelId,
    required String serialNumber,
    required String currentLocation,
    String? supplierId,
  });

  // --- Suppliers ---
  Future<List<Supplier>> getSuppliers();
  
  Future<Supplier> createSupplier({
    required String name,
    String contactInfo = '',
  });

  Future<Supplier> updateSupplier(
    String id, {
    String? name,
    String? contactInfo,
  });

  Future<void> deleteSupplier(String id);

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
  Future<void> updateEquipmentLocation(String id, String newLocation);
  Future<EquipmentInstance> getEquipmentInstanceByCode(String code);
  Future<PartInstance> getPartInstanceById(String id);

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


}
