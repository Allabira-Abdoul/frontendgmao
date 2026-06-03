class Measurement {
  final String id;
  final String? equipmentInstanceId;
  final String? partInstanceId;
  final String metricName;
  final double value;
  final String unit;
  final DateTime recordedAt;

  const Measurement({
    required this.id,
    this.equipmentInstanceId,
    this.partInstanceId,
    required this.metricName,
    required this.value,
    required this.unit,
    required this.recordedAt,
  });

  factory Measurement.fromJson(Map<String, dynamic> json) {
    return Measurement(
      id: json['id'] as String? ?? '',
      equipmentInstanceId: json['equipment_instance_id'] as String?,
      partInstanceId: json['part_instance_id'] as String?,
      metricName: json['metric_name'] as String? ?? '',
      value: (json['value'] as num?)?.toDouble() ?? 0.0,
      unit: json['unit'] as String? ?? '',
      recordedAt: DateTime.tryParse(json['recorded_at'] as String? ?? '') ?? DateTime.now(),
    );
  }
}
