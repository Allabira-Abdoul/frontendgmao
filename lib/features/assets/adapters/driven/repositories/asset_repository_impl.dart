import '../../../domain/models/equipment_model.dart';
import '../../../domain/models/part_model.dart';
import '../../../domain/models/equipment_instance.dart';
import '../../../domain/models/part_instance.dart';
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
}
