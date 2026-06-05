class MetricThreshold {
  final String id;
  final String? equipmentModelId;
  final String? partModelId;
  final String? equipmentInstanceId;
  final String? partInstanceId;
  final String metricName;
  final double? minValue;
  final double? maxValue;
  final String unit;

  MetricThreshold({
    required this.id,
    this.equipmentModelId,
    this.partModelId,
    this.equipmentInstanceId,
    this.partInstanceId,
    required this.metricName,
    this.minValue,
    this.maxValue,
    required this.unit,
  });

  factory MetricThreshold.fromJson(Map<String, dynamic> json) {
    return MetricThreshold(
      id: json['id'] as String,
      equipmentModelId: json['equipment_model_id'] as String?,
      partModelId: json['part_model_id'] as String?,
      equipmentInstanceId: json['equipment_instance_id'] as String?,
      partInstanceId: json['part_instance_id'] as String?,
      metricName: json['metric_name'] as String,
      minValue: (json['min_value'] as num?)?.toDouble(),
      maxValue: (json['max_value'] as num?)?.toDouble(),
      unit: json['unit'] as String,
    );
  }
}
