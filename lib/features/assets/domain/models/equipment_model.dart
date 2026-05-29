class EquipmentModel {
  final String id;
  final String name;
  final String category;
  final String description;

  EquipmentModel({
    required this.id,
    required this.name,
    required this.category,
    this.description = '',
  });

  factory EquipmentModel.fromJson(Map<String, dynamic> json) {
    return EquipmentModel(
      id: json['id'] as String,
      name: json['name'] as String,
      category: json['category'] as String,
      description: json['description'] as String? ?? '',
    );
  }
}
