import '../models/equipment_model.dart';
import '../models/part_model.dart';
import '../models/equipment_instance.dart';
import '../models/part_instance.dart';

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
}
