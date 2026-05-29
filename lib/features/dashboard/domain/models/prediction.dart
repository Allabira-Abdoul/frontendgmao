import '../../../../core/models/resource_ref.dart';

class Prediction {
  final String id;
  final ResourceRef asset;
  final double failureProbability;
  final DateTime? predictedFailureDate;
  final DateTime? createdAt;

  const Prediction({
    required this.id,
    required this.asset,
    required this.failureProbability,
    this.predictedFailureDate,
    this.createdAt,
  });

  factory Prediction.fromJson(Map<String, dynamic> json) {
    return Prediction(
      id: json['id'] as String? ?? '',
      asset: ResourceRef.fromJson(json['asset'] as Map<String, dynamic>? ?? {}),
      failureProbability: (json['failure_probability'] as num?)?.toDouble() ?? 0.0,
      predictedFailureDate: json['predicted_failure_date'] != null ? DateTime.parse(json['predicted_failure_date'] as String) : null,
      createdAt: json['created_at'] != null ? DateTime.parse(json['created_at'] as String) : null,
    );
  }
}
