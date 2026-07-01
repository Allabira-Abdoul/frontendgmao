class DefectAlert {
  final String id;
  final String assetId;
  final String assetName;
  final String reportedById;
  final String reportedByName;
  final String title;
  final String description;
  final String imageUrl;
  final String status;
  final DateTime createdAt;
  final DateTime updatedAt;

  DefectAlert({
    required this.id,
    required this.assetId,
    required this.assetName,
    required this.reportedById,
    required this.reportedByName,
    required this.title,
    required this.description,
    required this.imageUrl,
    required this.status,
    required this.createdAt,
    required this.updatedAt,
  });

  factory DefectAlert.fromJson(Map<String, dynamic> json) {
    return DefectAlert(
      id: json['id'],
      assetId: json['asset']?['id'] ?? '',
      assetName: json['asset']?['name'] ?? 'Unknown Asset',
      reportedById: json['reported_by']?['id'] ?? '',
      reportedByName: json['reported_by']?['name'] ?? 'Unknown User',
      title: json['title'] ?? '',
      description: json['description'] ?? '',
      imageUrl: json['image_url'] ?? '',
      status: json['status'] ?? 'PENDING',
      createdAt: DateTime.parse(json['created_at']).toLocal(),
      updatedAt: DateTime.parse(json['updated_at']).toLocal(),
    );
  }
}
