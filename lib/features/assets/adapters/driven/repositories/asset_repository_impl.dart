import '../../../domain/models/equipment_model.dart';
import '../../../domain/models/part_model.dart';
import '../../../domain/models/equipment_instance.dart';
import '../../../domain/models/part_instance.dart';
import '../../../domain/models/supplier.dart';
import '../../../domain/models/measurement.dart';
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
  }) {
    return apiClient.createEquipmentModel(
      name: name,
      category: category,
      description: description,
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
  Future<List<EquipmentInstance>> getEquipmentInstances() => apiClient.getEquipmentInstances();

  @override
  Future<EquipmentInstance> createEquipmentInstance({
    required String code,
    required String equipmentModelId,
    required String location,
    double purchaseValue = 0.0,
    required String purchaseDate,
  }) {
    return apiClient.createEquipmentInstance(
      code: code,
      equipmentModelId: equipmentModelId,
      location: location,
      purchaseValue: purchaseValue,
      purchaseDate: purchaseDate,
    );
  }

  @override
  Future<PartInstance> createPartInstance({
    required String equipmentInstanceId,
    required String partModelId,
  }) {
    return apiClient.createPartInstance(
      equipmentInstanceId: equipmentInstanceId,
      partModelId: partModelId,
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
  Future<void> ingestMeasurement({
    String? equipmentInstanceId,
    String? partInstanceId,
    required String metricName,
    required double value,
    required String unit,
  }) {
    return apiClient.ingestMeasurement(
      equipmentInstanceId: equipmentInstanceId,
      partInstanceId: partInstanceId,
      metricName: metricName,
      value: value,
      unit: unit,
    );
  }

  @override
  Future<List<Measurement>> getMeasurements({
    required String targetType,
    required String targetId,
  }) {
    return apiClient.getMeasurements(targetType: targetType, targetId: targetId);
  }
}
