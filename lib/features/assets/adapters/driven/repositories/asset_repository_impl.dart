import '../../../domain/models/equipment_model.dart';
import '../../../domain/models/part_model.dart';
import '../../../domain/models/equipment_instance.dart';
import '../../../domain/models/part_instance.dart';
import '../../../domain/models/supplier.dart';
import '../../../domain/models/consumable.dart';

import '../../../domain/ports/asset_repository_port.dart';
import '../remote/asset_api_client.dart';

class AssetRepositoryImpl implements AssetRepositoryPort {
  final AssetApiClient apiClient;

  AssetRepositoryImpl({required this.apiClient});

  @override
  Future<List<EquipmentModel>> getEquipmentModels() => apiClient.getEquipmentModels();

  @override
  Future<List<PartModel>> getPartModels() => apiClient.getPartModels();

  @override
  Future<EquipmentModel> createEquipmentModel({
    required String name,
    required String category,
    required String description,
    List<Map<String, dynamic>> partRequirements = const [],
  }) {
    return apiClient.createEquipmentModel(
      name: name,
      category: category,
      description: description,
      partRequirements: partRequirements,
    );
  }

  @override
  Future<EquipmentModel> updateEquipmentModel(
    String id, {
    String? name,
    String? category,
    String? description,
    List<Map<String, dynamic>>? partRequirements,
  }) {
    return apiClient.updateEquipmentModel(
      id,
      name: name,
      category: category,
      description: description,
      partRequirements: partRequirements,
    );
  }

  @override
  Future<PartModel> createPartModel({
    required String name,
    required String category,
    int spareQuantity = 0,
  }) {
    return apiClient.createPartModel(
      name: name,
      category: category,
      spareQuantity: spareQuantity,
    );
  }

  @override
  Future<PartModel> updatePartModel(
    String id, {
    String? name,
    String? category,
    int? spareQuantity,
    bool? isSerialized,
  }) {
    return apiClient.updatePartModel(
      id,
      name: name,
      category: category,
      spareQuantity: spareQuantity,
      isSerialized: isSerialized,
    );
  }

  @override
  Future<List<EquipmentInstance>> getEquipmentInstances() => apiClient.getEquipmentInstances();

  @override
  Future<EquipmentInstance> createEquipmentInstance({
    required String code,
    required String equipmentModelId,
    required String location,
    String? supplierId,
  }) {
    return apiClient.createEquipmentInstance(
      code: code,
      equipmentModelId: equipmentModelId,
      location: location,
      supplierId: supplierId,
    );
  }

  @override
  Future<PartInstance> createPartInstance({
    String? equipmentInstanceId,
    required String partModelId,
    required String serialNumber,
    required String currentLocation,
    String? supplierId,
  }) {
    return apiClient.createPartInstance(
      equipmentInstanceId: equipmentInstanceId,
      partModelId: partModelId,
      serialNumber: serialNumber,
      currentLocation: currentLocation,
      supplierId: supplierId,
    );
  }

  // --- Suppliers ---

  @override
  Future<List<Supplier>> getSuppliers() => apiClient.getSuppliers();

  @override
  Future<Supplier> createSupplier({
    required String name,
    String contactInfo = '',
  }) {
    return apiClient.createSupplier(name: name, contactInfo: contactInfo);
  }

  @override
  Future<Supplier> updateSupplier(
    String id, {
    String? name,
    String? contactInfo,
  }) {
    return apiClient.updateSupplier(id, name: name, contactInfo: contactInfo);
  }

  @override
  Future<void> deleteSupplier(String id) {
    return apiClient.deleteSupplier(id);
  }

  @override
  Future<void> linkSupplierToEquipmentModel({
    required String modelId,
    required String supplierId,
    required String supplierReferenceCode,
    String? technicalDocReference,
  }) {
    return apiClient.linkSupplierToEquipmentModel(
      modelId: modelId,
      supplierId: supplierId,
      supplierReferenceCode: supplierReferenceCode,
      technicalDocReference: technicalDocReference,
    );
  }

  @override
  Future<void> linkSupplierToPartModel({
    required String modelId,
    required String supplierId,
    required String supplierReferenceCode,
    String? technicalDocReference,
  }) {
    return apiClient.linkSupplierToPartModel(
      modelId: modelId,
      supplierId: supplierId,
      supplierReferenceCode: supplierReferenceCode,
      technicalDocReference: technicalDocReference,
    );
  }

  // --- Instances Additions ---

  @override
  Future<EquipmentInstance> getEquipmentInstanceById(String id) {
    return apiClient.getEquipmentInstanceById(id);
  }

  @override
  Future<void> updateEquipmentLocation(String id, String newLocation) {
    return apiClient.updateEquipmentLocation(id, newLocation);
  }

  @override
  Future<EquipmentInstance> getEquipmentInstanceByCode(String code) {
    return apiClient.getEquipmentInstanceByCode(code);
  }

  @override
  Future<void> movePartInstance({
    required String partInstanceId,
    String? equipmentInstanceId,
    required String currentLocation,
  }) {
    return apiClient.movePartInstance(
      partInstanceId: partInstanceId,
      equipmentInstanceId: equipmentInstanceId,
      currentLocation: currentLocation,
    );
  }

  @override
  Future<void> consumePart({
    required String partModelId,
    required int quantity,
    String? workOrderId,
    String? notes,
  }) {
    return apiClient.consumePart(
      partModelId: partModelId,
      quantity: quantity,
      workOrderId: workOrderId,
      notes: notes,
    );
  }

  // --- Measurements ---

  @override

  @override

  // --- Thresholds ---
  @override

  @override

  @override

  @override
  Future<PartInstance> getPartInstanceById(String id) {
    return apiClient.getPartInstanceById(id);
  }

  // --- Consumables ---

  @override
  Future<List<Consumable>> getConsumables() => apiClient.getConsumables();

  @override
  Future<Consumable> getConsumableById(String id) => apiClient.getConsumableById(id);

  @override
  Future<Consumable> createConsumable({
    required String name,
    required String category,
    required String unitOfMeasure,
  }) {
    return apiClient.createConsumable(
      name: name,
      category: category,
      unitOfMeasure: unitOfMeasure,
    );
  }

  @override
  Future<Consumable> addConsumableStock(String id, String location, int quantity) {
    return apiClient.addConsumableStock(id, location, quantity);
  }

  @override
  Future<void> consumeConsumable({
    required String consumableId,
    required String location,
    required int quantity,
    String? workOrderId,
    String? notes,
  }) {
    return apiClient.consumeConsumable(
      consumableId: consumableId,
      location: location,
      quantity: quantity,
      workOrderId: workOrderId,
      notes: notes,
    );
  }
}
