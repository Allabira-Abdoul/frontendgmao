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
  }) async {
    final response = await networkClient.post(
      '/asset/models/equipment',
      data: {'name': name, 'category': category, 'description': description},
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

  Future<EquipmentInstance> createEquipmentInstance({
    required String code,
    required String equipmentModelId,
    required String location,
    double purchaseValue = 0.0,
    required String purchaseDate,
  }) async {
    final response = await networkClient.post(
      '/asset/instances/equipment',
      data: {
        'code': code,
        'equipment_model_id': equipmentModelId,
        'location': location,
        'purchase_value': purchaseValue,
        'purchase_date': purchaseDate,
      },
    );
    if (response.statusCode == 201) {
      return EquipmentInstance.fromJson(json.decode(response.body) as Map<String, dynamic>);
    }
    throw Exception('Failed to create equipment instance');
  }

  Future<PartInstance> createPartInstance({
    required String equipmentInstanceId,
    required String partModelId,
  }) async {
    final response = await networkClient.post(
      '/asset/instances/parts',
      data: {
        'equipment_instance_id': equipmentInstanceId,
        'part_model_id': partModelId,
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
        'equipment_instance_id': equipmentInstanceId,
        'part_instance_id': partInstanceId,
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
}
