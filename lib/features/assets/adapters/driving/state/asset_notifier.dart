import 'package:flutter/material.dart';
import '../../../domain/models/equipment_model.dart';
import '../../../domain/models/part_model.dart';
import '../../../domain/models/equipment_instance.dart';
import '../../../domain/models/part_instance.dart';
import '../../../domain/models/supplier.dart';
import '../../../domain/models/measurement.dart';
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

  List<Supplier> _suppliers = [];
  List<Supplier> get suppliers => _suppliers;

  String? _errorMessage;
  String? get errorMessage => _errorMessage;

  Future<void> fetchAll() async {
    _state = AssetState.loading;
    notifyListeners();

    try {
      final resEqModels = await _repository.getEquipmentModels();
      final resPtModels = await _repository.getPartModels();
      final resEqInst = await _repository.getEquipmentInstances();
      final resSuppliers = await _repository.getSuppliers();
      
      _equipmentModels = resEqModels;
      _partModels = resPtModels;
      _equipmentInstances = resEqInst;
      _suppliers = resSuppliers;
      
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
    List<Map<String, dynamic>> partRequirements = const [],
  }) async {
    final newModel = await _repository.createEquipmentModel(
      name: name,
      category: category,
      description: description,
      partRequirements: partRequirements,
    );
    _equipmentModels = [newModel, ..._equipmentModels];
    notifyListeners();
  }

  Future<void> updateEquipmentModel(
    String id, {
    String? name,
    String? category,
    String? description,
    List<Map<String, dynamic>>? partRequirements,
  }) async {
    final updatedModel = await _repository.updateEquipmentModel(
      id,
      name: name,
      category: category,
      description: description,
      partRequirements: partRequirements,
    );
    final idx = _equipmentModels.indexWhere((m) => m.id == id);
    if (idx != -1) {
      _equipmentModels[idx] = updatedModel;
      notifyListeners();
    }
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

  Future<void> updatePartModel(
    String id, {
    String? name,
    String? category,
    int? spareQuantity,
    bool? isSerialized,
  }) async {
    final updatedModel = await _repository.updatePartModel(
      id,
      name: name,
      category: category,
      spareQuantity: spareQuantity,
      isSerialized: isSerialized,
    );
    final idx = _partModels.indexWhere((m) => m.id == id);
    if (idx != -1) {
      _partModels[idx] = updatedModel;
      notifyListeners();
    }
  }

  Future<void> createEquipmentInstance({
    required String code,
    required String equipmentModelId,
    required String location,
    String? supplierId,
  }) async {
    final newInstance = await _repository.createEquipmentInstance(
      code: code,
      equipmentModelId: equipmentModelId,
      location: location,
      supplierId: supplierId,
    );
    _equipmentInstances = [newInstance, ..._equipmentInstances];
    notifyListeners();
  }

  Future<void> createSupplier({required String name, String contactInfo = ''}) async {
    final newSupplier = await _repository.createSupplier(name: name, contactInfo: contactInfo);
    _suppliers = [newSupplier, ..._suppliers];
    notifyListeners();
  }

  Future<void> updateSupplier(String id, {String? name, String? contactInfo}) async {
    final updatedSupplier = await _repository.updateSupplier(id, name: name, contactInfo: contactInfo);
    final idx = _suppliers.indexWhere((s) => s.id == id);
    if (idx != -1) {
      _suppliers[idx] = updatedSupplier;
      notifyListeners();
    }
  }

  Future<void> deleteSupplier(String id) async {
    await _repository.deleteSupplier(id);
    _suppliers.removeWhere((s) => s.id == id);
    notifyListeners();
  }

  Future<EquipmentInstance> getEquipmentInstanceDetails(String id) async {
    return await _repository.getEquipmentInstanceById(id);
  }

  Future<EquipmentInstance> getEquipmentInstanceByCode(String code) async {
    return await _repository.getEquipmentInstanceByCode(code);
  }

  Future<PartInstance> getPartInstance(String id) async {
    return await _repository.getPartInstanceById(id);
  }

  Future<void> linkSupplierToEquipmentModel({
    required String modelId,
    required String supplierId,
    required String supplierReferenceCode,
    String? technicalDocReference,
  }) async {
    await _repository.linkSupplierToEquipmentModel(
      modelId: modelId,
      supplierId: supplierId,
      supplierReferenceCode: supplierReferenceCode,
      technicalDocReference: technicalDocReference,
    );
    // Refresh models to get the updated supplier links
    _equipmentModels = await _repository.getEquipmentModels();
    notifyListeners();
  }

  Future<void> linkSupplierToPartModel({
    required String modelId,
    required String supplierId,
    required String supplierReferenceCode,
    String? technicalDocReference,
  }) async {
    await _repository.linkSupplierToPartModel(
      modelId: modelId,
      supplierId: supplierId,
      supplierReferenceCode: supplierReferenceCode,
      technicalDocReference: technicalDocReference,
    );
    _partModels = await _repository.getPartModels();
    notifyListeners();
  }

  Future<void> createPartInstance({
    String? equipmentInstanceId,
    required String partModelId,
    required String serialNumber,
    required String currentLocation,
    String? supplierId,
  }) async {
    await _repository.createPartInstance(
      equipmentInstanceId: equipmentInstanceId,
      partModelId: partModelId,
      serialNumber: serialNumber,
      currentLocation: currentLocation,
      supplierId: supplierId,
    );
    // Might want to refresh equipment instances to show new part
    _equipmentInstances = await _repository.getEquipmentInstances();
    notifyListeners();
  }

  Future<void> movePartInstance({
    required String partInstanceId,
    String? equipmentInstanceId,
    required String currentLocation,
  }) async {
    await _repository.movePartInstance(
      partInstanceId: partInstanceId,
      equipmentInstanceId: equipmentInstanceId,
      currentLocation: currentLocation,
    );
    _equipmentInstances = await _repository.getEquipmentInstances();
    notifyListeners();
  }

  Future<List<Measurement>> getEquipmentMeasurements(String equipmentId) async {
    return await _repository.getMeasurements(targetType: 'equipment', targetId: equipmentId);
  }

  Future<List<Measurement>> getMeasurements(String partId) async {
    return await _repository.getMeasurements(targetType: 'part', targetId: partId);
  }

  Future<void> ingestMeasurement({
    String? equipmentInstanceId,
    String? partInstanceId,
    required String metricName,
    required double value,
    required String unit,
  }) async {
    await _repository.ingestMeasurement(
      equipmentInstanceId: equipmentInstanceId,
      partInstanceId: partInstanceId,
      metricName: metricName,
      value: value,
      unit: unit,
    );
  }

  Future<void> consumePart({
    required String partModelId,
    required int quantity,
    String? workOrderId,
    String? notes,
  }) async {
    await _repository.consumePart(
      partModelId: partModelId,
      quantity: quantity,
      workOrderId: workOrderId,
      notes: notes,
    );
    // Refresh part models to update spare quantity
    _partModels = await _repository.getPartModels();
    notifyListeners();
  }

  // --- Thresholds ---
  Future<void> createMetricThreshold({
    String? equipmentModelId,
    String? partModelId,
    String? equipmentInstanceId,
    String? partInstanceId,
    required String metricName,
    double? minValue,
    double? maxValue,
    required String unit,
  }) async {
    await _repository.createMetricThreshold(
      equipmentModelId: equipmentModelId,
      partModelId: partModelId,
      equipmentInstanceId: equipmentInstanceId,
      partInstanceId: partInstanceId,
      metricName: metricName,
      minValue: minValue,
      maxValue: maxValue,
      unit: unit,
    );
    // Ideally we would update the specific model/instance locally, or just fetch all
    await fetchAll(); 
  }

  Future<void> updateMetricThreshold(
    String id, {
    String? metricName,
    double? minValue,
    double? maxValue,
    String? unit,
  }) async {
    await _repository.updateMetricThreshold(
      id,
      metricName: metricName,
      minValue: minValue,
      maxValue: maxValue,
      unit: unit,
    );
    await fetchAll();
  }

  Future<void> deleteMetricThreshold(String id) async {
    await _repository.deleteMetricThreshold(id);
    await fetchAll();
  }
}
