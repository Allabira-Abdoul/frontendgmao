import 'supplier.dart';

class EquipmentModel {
  final String id;
  final String name;
  final String category;
  final String description;
  final List<Supplier> suppliers;

  EquipmentModel({
    required this.id,
    required this.name,
    required this.category,
    this.description = '',
    this.suppliers = const [],
  });

  factory EquipmentModel.fromJson(Map<String, dynamic> json) {
    return EquipmentModel(
      id: json['id'] as String,
      name: json['name'] as String,
      category: json['category'] as String,
      description: json['description'] as String? ?? '',
      suppliers: (json['suppliers'] as List?)
              ?.map((e) => Supplier.fromJson(e as Map<String, dynamic>))
              .toList() ??
          [],
    );
  }
}
