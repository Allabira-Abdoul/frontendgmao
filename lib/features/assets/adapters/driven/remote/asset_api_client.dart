import 'dart:convert';
import '../../../../../core/network_client.dart';
import '../../../domain/models/equipment_model.dart';
import '../../../domain/models/part_model.dart';
import '../../../domain/models/equipment_instance.dart';
import '../../../domain/models/part_instance.dart';

class AssetApiClient {
  final NetworkClient networkClient;

  AssetApiClient({required this.networkClient});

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

  List<dynamic> _extractList(dynamic decoded) {
    if (decoded is List) return decoded;
    if (decoded is Map && decoded.containsKey('data')) return decoded['data'] as List<dynamic>;
    return [];
  }
}
