import 'package:frontend/core/db/app_database.dart';

class AssetDtos {
  static Site parseSite(Map<String, dynamic> json) {
    return Site(
      id: json['id'] ?? '',
      name: json['name'] ?? '',
      location: json['location'],
      description: json['description'],
      createdAt: json['created_at'] != null ? DateTime.parse(json['created_at']) : null,
      updatedAt: json['updated_at'] != null ? DateTime.parse(json['updated_at']) : null,
    );
  }

  static System parseSystem(Map<String, dynamic> json) {
    return System(
      id: json['id'] ?? '',
      siteId: json['site_id'] ?? '',
      name: json['name'] ?? '',
      description: json['description'],
      status: json['status'] ?? 'OPERATIONAL',
      createdAt: json['created_at'] != null ? DateTime.parse(json['created_at']) : null,
      updatedAt: json['updated_at'] != null ? DateTime.parse(json['updated_at']) : null,
    );
  }

  static Asset parseAsset(Map<String, dynamic> json) {
    return Asset(
      id: json['id'] ?? '',
      systemId: json['system_id'] ?? '',
      name: json['name'] ?? '',
      code: json['code'],
      model: json['model'],
      manufacturer: json['manufacturer'],
      status: json['status'] ?? 'OPERATIONAL',
      rulPercentage: (json['rul_percentage'] as num?)?.toDouble() ?? 100.0,
      createdAt: json['created_at'] != null ? DateTime.parse(json['created_at']) : null,
      updatedAt: json['updated_at'] != null ? DateTime.parse(json['updated_at']) : null,
    );
  }

  static Subsystem parseSubsystem(Map<String, dynamic> json) {
    return Subsystem(
      id: json['id'] ?? '',
      assetId: json['asset_id'] ?? '',
      name: json['name'] ?? '',
      description: json['description'],
      criticality: json['criticality'] ?? 'MEDIUM',
      createdAt: json['created_at'] != null ? DateTime.parse(json['created_at']) : null,
      updatedAt: json['updated_at'] != null ? DateTime.parse(json['updated_at']) : null,
    );
  }

  static Component parseComponent(Map<String, dynamic> json) {
    return Component(
      id: json['id'] ?? '',
      subsystemId: json['subsystem_id'] ?? '',
      inventoryItemId: json['inventory_item_id'] ?? '',
      name: json['name'] ?? '',
      serialNumber: json['serial_number'] ?? '',
      status: json['status'] ?? 'OPERATIONAL',
      installedAt: json['installed_at'] != null ? DateTime.parse(json['installed_at']) : null,
      createdAt: json['created_at'] != null ? DateTime.parse(json['created_at']) : null,
      updatedAt: json['updated_at'] != null ? DateTime.parse(json['updated_at']) : null,
    );
  }

  static InventoryItem parseInventoryItem(Map<String, dynamic> json) {
    return InventoryItem(
      id: json['id'] ?? '',
      itemType: json['item_type'] ?? 'SPARE_PART',
      partNumber: json['part_number'] ?? '',
      name: json['name'] ?? '',
      category: json['category'],
      stockQuantity: json['stock_quantity'] ?? 0,
      reorderPoint: json['reorder_point'] ?? 0,
      supplierLeadTimeDays: json['supplier_lead_time_days'] ?? 0,
      unitOfMeasure: json['unit_of_measure'] ?? 'unit',
      createdAt: json['created_at'] != null ? DateTime.parse(json['created_at']) : null,
      updatedAt: json['updated_at'] != null ? DateTime.parse(json['updated_at']) : null,
    );
  }
}
