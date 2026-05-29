import 'package:flutter/material.dart';
import '../../../domain/models/equipment_model.dart';
import '../../../domain/models/part_model.dart';
import '../../../domain/models/equipment_instance.dart';
import '../../../domain/ports/asset_repository_port.dart';

enum AssetState { initial, loading, loaded, error }

class AssetNotifier extends ChangeNotifier {
  final AssetRepositoryPort _repository;

  AssetNotifier({required AssetRepositoryPort repository}) : _repository = repository;

  AssetState _state = AssetState.initial;
  AssetState get state => _state;

  List<EquipmentModel> _equipmentModels = [];
  List<EquipmentModel> get equipmentModels => _equipmentModels;

  List<PartModel> _partModels = [];
  List<PartModel> get partModels => _partModels;

  List<EquipmentInstance> _equipmentInstances = [];
  List<EquipmentInstance> get equipmentInstances => _equipmentInstances;

  String? _errorMessage;
  String? get errorMessage => _errorMessage;

  Future<void> fetchAll() async {
    _state = AssetState.loading;
    notifyListeners();

    try {
      final resEqModels = await _repository.getEquipmentModels();
      final resPtModels = await _repository.getPartModels();
      final resEqInst = await _repository.getEquipmentInstances();
      
      _equipmentModels = resEqModels;
      _partModels = resPtModels;
      _equipmentInstances = resEqInst;
      
      _state = AssetState.loaded;
    } catch (e) {
      _errorMessage = e.toString();
      _state = AssetState.error;
    } finally {
      notifyListeners();
    }
  }

  Future<void> createEquipmentModel({
    required String name,
    required String category,
    required String description,
  }) async {
    final newModel = await _repository.createEquipmentModel(
      name: name,
      category: category,
      description: description,
    );
    _equipmentModels = [newModel, ..._equipmentModels];
    notifyListeners();
  }

  Future<void> createPartModel({
    required String name,
    required String category,
    int spareQuantity = 0,
  }) async {
    final newModel = await _repository.createPartModel(
      name: name,
      category: category,
      spareQuantity: spareQuantity,
    );
    _partModels = [newModel, ..._partModels];
    notifyListeners();
  }

  Future<void> createEquipmentInstance({
    required String code,
    required String equipmentModelId,
    required String location,
    double purchaseValue = 0.0,
    required String purchaseDate,
  }) async {
    final newInstance = await _repository.createEquipmentInstance(
      code: code,
      equipmentModelId: equipmentModelId,
      location: location,
      purchaseValue: purchaseValue,
      purchaseDate: purchaseDate,
    );
    _equipmentInstances = [newInstance, ..._equipmentInstances];
    notifyListeners();
  }
}
