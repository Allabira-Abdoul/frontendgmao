import 'supplier.dart';

class EquipmentModelMaintenanceRule {
  final String id;
  final String ruleName;
  final double? intervalHours;
  final int? intervalMonths;

  EquipmentModelMaintenanceRule({
    required this.id,
    required this.ruleName,
    this.intervalHours,
    this.intervalMonths,
  });

  factory EquipmentModelMaintenanceRule.fromJson(Map<String, dynamic> json) {
    return EquipmentModelMaintenanceRule(
      id: json['id'] as String,
      ruleName: json['rule_name'] as String,
      intervalHours: (json['interval_hours'] as num?)?.toDouble(),
      intervalMonths: json['interval_months'] as int?,
    );
  }
}

class PartRequirement {
  final String partModelId;
  final int quantity;

  PartRequirement({
    required this.partModelId,
    required this.quantity,
  });

  factory PartRequirement.fromJson(Map<String, dynamic> json) {
    return PartRequirement(
      partModelId: json['part_model_id'] as String,
      quantity: json['quantity'] as int,
    );
  }
}

class EquipmentModel {
  final String id;
  final String name;
  final String category;
  final String description;
  final List<Supplier> suppliers;
  final List<PartRequirement> partRequirements;
  final List<EquipmentModelMaintenanceRule> maintenanceRules;

  EquipmentModel({
    required this.id,
    required this.name,
    required this.category,
    this.description = '',
    this.suppliers = const [],
    this.partRequirements = const [],
    this.maintenanceRules = const [],
  });

  factory EquipmentModel.fromJson(Map<String, dynamic> json) {
    return EquipmentModel(
      id: json['id'] as String,
      name: json['name'] as String,
      category: json['category'] as String,
      description: json['description'] as String? ?? '',
      suppliers: (json['suppliers'] as List?)
              ?.map((e) {
                // If it's a ModelSupplier format, extract the nested supplier object
                if (e.containsKey('supplier') && e['supplier'] != null) {
                  final supplierJson = e['supplier'] as Map<String, dynamic>;
                  // Inject the reference code from the relationship into the supplier object
                  if (e.containsKey('supplier_reference_code')) {
                    supplierJson['referenceCode'] = e['supplier_reference_code'];
                  }
                  return Supplier.fromJson(supplierJson);
                }
                return Supplier.fromJson(e as Map<String, dynamic>);
              })
              .toList() ??
          [],
      partRequirements: (json['part_requirements'] as List?)
              ?.map((e) => PartRequirement.fromJson(e as Map<String, dynamic>))
              .toList() ??
          [],
      maintenanceRules: (json['maintenance_rules'] as List?)
              ?.map((e) => EquipmentModelMaintenanceRule.fromJson(e as Map<String, dynamic>))
              .toList() ??
          [],
    );
  }
}
