import 'supplier.dart';

class ConsumableLocationStock {
  final String id;
  final String consumableId;
  final String location;
  final int quantity;

  ConsumableLocationStock({
    required this.id,
    required this.consumableId,
    required this.location,
    required this.quantity,
  });

  factory ConsumableLocationStock.fromJson(Map<String, dynamic> json) {
    return ConsumableLocationStock(
      id: json['id'] as String,
      consumableId: json['consumable_id'] as String,
      location: json['location'] as String,
      quantity: json['quantity'] as int,
    );
  }
}

class Consumable {
  final String id;
  final String name;
  final String category;
  final String unitOfMeasure;
  final int totalStock;
  final List<Supplier> suppliers;
  final List<ConsumableLocationStock> locationStock;
  final DateTime createdAt;
  final DateTime updatedAt;

  Consumable({
    required this.id,
    required this.name,
    required this.category,
    required this.unitOfMeasure,
    required this.totalStock,
    this.suppliers = const [],
    this.locationStock = const [],
    required this.createdAt,
    required this.updatedAt,
  });

  factory Consumable.fromJson(Map<String, dynamic> json) {
    return Consumable(
      id: json['id'] as String,
      name: json['name'] as String,
      category: json['category'] as String,
      unitOfMeasure: json['unit_of_measure'] as String,
      totalStock: json['total_stock'] as int,
      suppliers: (json['suppliers'] as List<dynamic>?)
              ?.map((e) {
                if (e is Map<String, dynamic>) {
                  if (e.containsKey('supplier') && e['supplier'] != null) {
                    final supplierJson = e['supplier'] as Map<String, dynamic>;
                    if (e.containsKey('supplier_reference_code')) {
                      supplierJson['referenceCode'] = e['supplier_reference_code'];
                    }
                    return Supplier.fromJson(supplierJson);
                  }
                  return Supplier.fromJson(e);
                }
                throw Exception("Invalid supplier data");
              })
              .toList() ??
          [],
      locationStock: (json['location_stock'] as List<dynamic>?)
              ?.map((e) => ConsumableLocationStock.fromJson(e as Map<String, dynamic>))
              .toList() ??
          [],
      createdAt: DateTime.parse(json['created_at'] as String),
      updatedAt: DateTime.parse(json['updated_at'] as String),
    );
  }
}
