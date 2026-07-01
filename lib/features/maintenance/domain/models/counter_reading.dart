class CounterReading {
  final String id;
  final String assetId;
  final String? inspectionId;
  final double value;
  final String unit;
  final DateTime recordedAt;
  final String recordedBy;

  CounterReading({
    required this.id,
    required this.assetId,
    this.inspectionId,
    required this.value,
    required this.unit,
    required this.recordedAt,
    required this.recordedBy,
  });

  factory CounterReading.fromJson(Map<String, dynamic> json) {
    return CounterReading(
      id: json['id'] as String,
      assetId: json['asset_id'] as String,
      inspectionId: json['inspection_id'] as String?,
      value: (json['value'] as num).toDouble(),
      unit: json['unit'] as String,
      recordedAt: DateTime.parse(json['recorded_at'] as String),
      recordedBy: json['recorded_by'] as String,
    );
  }
}
