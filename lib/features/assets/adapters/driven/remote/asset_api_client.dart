import 'dart:convert';
import '../../../../../core/network_client.dart';
import '../../../domain/models/equipment_model.dart';
import '../../../domain/models/part_model.dart';
import '../../../domain/models/equipment_instance.dart';
import '../../../domain/models/part_instance.dart';
import '../../../domain/models/supplier.dart';
import '../../../domain/models/measurement.dart';

class AssetApiClient {
  final NetworkClient networkClient;

  AssetApiClient({required this.networkClient});

  // --- Suppliers ---

  Future<List<Supplier>> getSuppliers() async {
    final response = await networkClient.get('/asset/suppliers');
    if (response.statusCode == 200) {
      final List<dynamic> data = _extractList(json.decode(response.body));
      return data.map((item) => Supplier.fromJson(item as Map<String, dynamic>)).toList();
    }
    throw Exception('Failed to load suppliers');
  }

  Future<Supplier> createSupplier({
    required String name,
    String contactInfo = '',
  }) async {
    final response = await networkClient.post(
      '/asset/suppliers',
      data: {'name': name, 'contact_info': contactInfo},
    );
    if (response.statusCode == 201) {
      return Supplier.fromJson(json.decode(response.body) as Map<String, dynamic>);
    }
    throw Exception('Failed to create supplier');
  }

  Future<void> linkSupplierToEquipmentModel({
    required String modelId,
    required String supplierId,
    required String supplierReferenceCode,
    String? technicalDocReference,
  }) async {
    final response = await networkClient.post(
      '/asset/models/equipment/$modelId/suppliers',
      data: {
        'supplier_id': supplierId,
        'supplier_reference_code': supplierReferenceCode,
        'technical_doc_reference': technicalDocReference,
      },
    );
    if (response.statusCode != 201) {
      throw Exception('Failed to link supplier to equipment model');
    }
  }

  Future<void> linkSupplierToPartModel({
    required String modelId,
    required String supplierId,
    required String supplierReferenceCode,
    String? technicalDocReference,
  }) async {
    final response = await networkClient.post(
      '/asset/models/parts/$modelId/suppliers',
      data: {
        'supplier_id': supplierId,
        'supplier_reference_code': supplierReferenceCode,
        'technical_doc_reference': technicalDocReference,
      },
    );
    if (response.statusCode != 201) {
      throw Exception('Failed to link supplier to part model');
    }
  }

  // --- Models ---

  Future<List<EquipmentModel>> getEquipmentModels() async {
    final response = await networkClient.get('/asset/models/equipment');
    if (response.statusCode == 200) {
      final List<dynamic> data = _extractList(json.decode(response.body));
      return data.map((item) => EquipmentModel.fromJson(item as Map<String, dynamic>)).toList();
    }
    throw Exception('Failed to load equipment models');
  }

  Future<List<PartModel>> getPartModels() async {
    final response = await networkClient.get('/asset/models/parts');
    if (response.statusCode == 200) {
      final List<dynamic> data = _extractList(json.decode(response.body));
      return data.map((item) => PartModel.fromJson(item as Map<String, dynamic>)).toList();
    }
    throw Exception('Failed to load part models');
  }

  Future<EquipmentModel> createEquipmentModel({
    required String name,
    required String category,
    required String description,
    List<Map<String, dynamic>> partRequirements = const [],
  }) async {
    final response = await networkClient.post(
      '/asset/models/equipment',
      data: {
        'name': name,
        'category': category,
        'description': description,
        'part_requirements': partRequirements,
      },
    );
    if (response.statusCode == 201) {
      return EquipmentModel.fromJson(json.decode(response.body) as Map<String, dynamic>);
    }
    throw Exception('Failed to create equipment model');
  }

  Future<PartModel> createPartModel({
    required String name,
    required String category,
    int spareQuantity = 0,
  }) async {
    final response = await networkClient.post(
      '/asset/models/parts',
      data: {'name': name, 'category': category, 'spare_quantity': spareQuantity},
    );
    if (response.statusCode == 201) {
      return PartModel.fromJson(json.decode(response.body) as Map<String, dynamic>);
    }
    throw Exception('Failed to create part model');
  }

  // --- Instances ---

  Future<List<EquipmentInstance>> getEquipmentInstances() async {
    final response = await networkClient.get('/asset/instances/equipment');
    if (response.statusCode == 200) {
      final List<dynamic> data = _extractList(json.decode(response.body));
      return data.map((item) => EquipmentInstance.fromJson(item as Map<String, dynamic>)).toList();
    }
    throw Exception('Failed to load equipment instances');
  }

  Future<EquipmentInstance> getEquipmentInstanceById(String id) async {
    final response = await networkClient.get('/asset/instances/equipment/$id');
    if (response.statusCode == 200) {
      return EquipmentInstance.fromJson(json.decode(response.body) as Map<String, dynamic>);
    }
    throw Exception('Failed to load equipment instance');
  }

  Future<EquipmentInstance> getEquipmentInstanceByCode(String code) async {
    final response = await networkClient.get('/asset/instances/equipment/code/$code');
    if (response.statusCode == 200) {
      return EquipmentInstance.fromJson(json.decode(response.body) as Map<String, dynamic>);
    }
    throw Exception('Failed to load equipment instance by code');
  }

  Future<PartInstance> getPartInstanceById(String id) async {
    final response = await networkClient.get('/asset/instances/parts/$id');
    if (response.statusCode == 200) {
      return PartInstance.fromJson(json.decode(response.body) as Map<String, dynamic>);
    }
    throw Exception('Failed to load part instance');
  }

  Future<EquipmentInstance> createEquipmentInstance({
    required String code,
    required String equipmentModelId,
    required String location,
    String? supplierId,
  }) async {
    final response = await networkClient.post(
      '/asset/instances/equipment',
      data: {
        'code': code,
        'equipment_model_id': equipmentModelId,
        'location': location,
        if (supplierId != null) 'supplier_id': supplierId,
      },
    );
    if (response.statusCode == 201) {
      return EquipmentInstance.fromJson(json.decode(response.body) as Map<String, dynamic>);
    }
    throw Exception('Failed to create equipment instance');
  }

  Future<PartInstance> createPartInstance({
    String? equipmentInstanceId,
    required String partModelId,
    required String serialNumber,
    required String currentLocation,
    String? supplierId,
  }) async {
    final response = await networkClient.post(
      '/asset/instances/parts',
      data: {
        if (equipmentInstanceId != null) 'equipment_instance_id': equipmentInstanceId,
        'part_model_id': partModelId,
        'serial_number': serialNumber,
        'current_location': currentLocation,
        if (supplierId != null) 'supplier_id': supplierId,
      },
    );
    if (response.statusCode == 201) {
      return PartInstance.fromJson(json.decode(response.body) as Map<String, dynamic>);
    }
    throw Exception('Failed to create part instance');
  }

  Future<void> movePartInstance({
    required String partInstanceId,
    String? equipmentInstanceId,
    required String currentLocation,
  }) async {
    final response = await networkClient.post(
      '/asset/instances/parts/$partInstanceId/move',
      data: {
        'equipment_instance_id': equipmentInstanceId,
        'current_location': currentLocation,
      },
    );
    if (response.statusCode != 200) {
      throw Exception('Failed to move part instance');
    }
  }

  Future<void> consumePart({
    required String partModelId,
    required int quantity,
    String? workOrderId,
    String? notes,
  }) async {
    final response = await networkClient.post(
      '/asset/actions/consume-part',
      data: {
        'part_model_id': partModelId,
        'quantity': quantity,
        'work_order_id': workOrderId,
        'notes': notes,
      },
    );
    if (response.statusCode != 200) {
      throw Exception('Failed to consume part');
    }
  }

  // --- Measurements ---

  Future<void> ingestMeasurement({
    String? equipmentInstanceId,
    String? partInstanceId,
    required String metricName,
    required double value,
    required String unit,
  }) async {
    final response = await networkClient.post(
      '/asset/measurements',
      data: {
        if (equipmentInstanceId != null) 'equipment_instance_id': equipmentInstanceId,
        if (partInstanceId != null) 'part_instance_id': partInstanceId,
        'metric_name': metricName,
        'value': value,
        'unit': unit,
      },
    );
    if (response.statusCode != 201) {
      throw Exception('Failed to ingest measurement');
    }
  }

  Future<List<Measurement>> getMeasurements({
    required String targetType,
    required String targetId,
  }) async {
    final response = await networkClient.get('/asset/measurements/$targetType/$targetId');
    if (response.statusCode == 200) {
      final List<dynamic> data = _extractList(json.decode(response.body));
      return data.map((item) => Measurement.fromJson(item as Map<String, dynamic>)).toList();
    }
    throw Exception('Failed to load measurements');
  }

  List<dynamic> _extractList(dynamic decoded) {
    if (decoded is List) return decoded;
    if (decoded is Map && decoded.containsKey('data')) return decoded['data'] as List<dynamic>;
    return [];
  }

  // --- Updates & Deletes ---

  Future<EquipmentModel> updateEquipmentModel(
    String id, {
    String? name,
    String? category,
    String? description,
    List<Map<String, dynamic>>? partRequirements,
  }) async {
    final response = await networkClient.put(
      '/asset/models/equipment/$id',
      data: {
        if (name != null) 'name': name,
        if (category != null) 'category': category,
        if (description != null) 'description': description,
        if (partRequirements != null) 'part_requirements': partRequirements,
      },
    );
    if (response.statusCode == 200) {
      return EquipmentModel.fromJson(json.decode(response.body) as Map<String, dynamic>);
    }
    throw Exception('Failed to update equipment model');
  }

  Future<PartModel> updatePartModel(
    String id, {
    String? name,
    String? category,
    int? spareQuantity,
    bool? isSerialized,
  }) async {
    final response = await networkClient.put(
      '/asset/models/parts/$id',
      data: {
        if (name != null) 'name': name,
        if (category != null) 'category': category,
        if (spareQuantity != null) 'spare_quantity': spareQuantity,
        if (isSerialized != null) 'is_serialized': isSerialized,
      },
    );
    if (response.statusCode == 200) {
      return PartModel.fromJson(json.decode(response.body) as Map<String, dynamic>);
    }
    throw Exception('Failed to update part model');
  }

  Future<Supplier> updateSupplier(
    String id, {
    String? name,
    String? contactInfo,
  }) async {
    final response = await networkClient.put(
      '/asset/suppliers/$id',
      data: {
        if (name != null) 'name': name,
        if (contactInfo != null) 'contact_info': contactInfo,
      },
    );
    if (response.statusCode == 200) {
      return Supplier.fromJson(json.decode(response.body) as Map<String, dynamic>);
    }
    throw Exception('Failed to update supplier');
  }

  Future<void> deleteSupplier(String id) async {
    final response = await networkClient.delete('/asset/suppliers/$id');
    if (response.statusCode != 200) {
      throw Exception('Failed to delete supplier');
    }
  }

  // --- Thresholds ---

  Future<Map<String, dynamic>> createMetricThreshold({
    String? equipmentModelId,
    String? partModelId,
    String? equipmentInstanceId,
    String? partInstanceId,
    required String metricName,
    double? minValue,
    double? maxValue,
    required String unit,
  }) async {
    final response = await networkClient.post(
      '/asset/thresholds',
      data: {
        if (equipmentModelId != null) 'equipment_model_id': equipmentModelId,
        if (partModelId != null) 'part_model_id': partModelId,
        if (equipmentInstanceId != null) 'equipment_instance_id': equipmentInstanceId,
        if (partInstanceId != null) 'part_instance_id': partInstanceId,
        'metric_name': metricName,
        if (minValue != null) 'min_value': minValue,
        if (maxValue != null) 'max_value': maxValue,
        'unit': unit,
      },
    );
    if (response.statusCode == 201) {
      return json.decode(response.body) as Map<String, dynamic>;
    }
    throw Exception('Failed to create threshold');
  }

  Future<Map<String, dynamic>> updateMetricThreshold(
    String id, {
    String? metricName,
    double? minValue,
    double? maxValue,
    String? unit,
  }) async {
    final response = await networkClient.put(
      '/asset/thresholds/$id',
      data: {
        if (metricName != null) 'metric_name': metricName,
        if (minValue != null) 'min_value': minValue,
        if (maxValue != null) 'max_value': maxValue,
        if (unit != null) 'unit': unit,
      },
    );
    if (response.statusCode == 200) {
      return json.decode(response.body) as Map<String, dynamic>;
    }
    throw Exception('Failed to update threshold');
  }

  Future<void> deleteMetricThreshold(String id) async {
    final response = await networkClient.delete('/asset/thresholds/$id');
    if (response.statusCode != 200) {
      throw Exception('Failed to delete threshold');
    }
  }
}
