class Metric {
  final String id;
  final String name;
  final double value;
  final String category;
  final DateTime? timestamp;

  Metric({
    required this.id,
    required this.name,
    required this.value,
    required this.category,
    this.timestamp,
  });

  factory Metric.fromJson(Map<String, dynamic> json) {
    return Metric(
      id: json['id'] as String,
      name: json['name'] as String,
      value: (json['value'] as num).toDouble(),
      category: json['category'] as String,
      timestamp: json['timestamp'] != null ? DateTime.parse(json['timestamp'] as String) : null,
    );
  }
}
