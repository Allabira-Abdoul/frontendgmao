import 'supplier.dart';
import 'threshold.dart';

class PartModel {
  final String id;
  final String name;
  final String category;
  final int spareQuantity;
  final bool isSerialized;
  final List<Supplier> suppliers;
  final List<MetricThreshold> thresholds;

  PartModel({
    required this.id,
    required this.name,
    required this.category,
    this.spareQuantity = 0,
    this.isSerialized = false,
    this.suppliers = const [],
    this.thresholds = const [],
  });

  factory PartModel.fromJson(Map<String, dynamic> json) {
    return PartModel(
      id: json['id'] as String,
      name: json['name'] as String,
      category: json['category'] as String,
      spareQuantity: (json['spare_quantity'] as num?)?.toInt() ?? 0,
      isSerialized: json['is_serialized'] as bool? ?? false,
      suppliers: (json['suppliers'] as List?)
              ?.map((e) {
                if (e.containsKey('supplier') && e['supplier'] != null) {
                  final supplierJson = e['supplier'] as Map<String, dynamic>;
                  if (e.containsKey('supplier_reference_code')) {
                    supplierJson['referenceCode'] = e['supplier_reference_code'];
                  }
                  return Supplier.fromJson(supplierJson);
                }
                return Supplier.fromJson(e as Map<String, dynamic>);
              })
              .toList() ??
          [],
      thresholds: (json['thresholds'] as List?)
              ?.map((e) => MetricThreshold.fromJson(e as Map<String, dynamic>))
              .toList() ??
          [],
    );
  }
}
