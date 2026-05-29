class PartModel {
  final String id;
  final String name;
  final String category;
  final int spareQuantity;

  PartModel({
    required this.id,
    required this.name,
    required this.category,
    this.spareQuantity = 0,
  });

  factory PartModel.fromJson(Map<String, dynamic> json) {
    return PartModel(
      id: json['id'] as String,
      name: json['name'] as String,
      category: json['category'] as String,
      spareQuantity: (json['spare_quantity'] as num?)?.toInt() ?? 0,
    );
  }
}
