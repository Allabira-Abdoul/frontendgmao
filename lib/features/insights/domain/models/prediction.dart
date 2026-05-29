import '../../../../core/models/resource_ref.dart';

class Prediction {
  final String id;
  final ResourceRef asset;
  final double failureProbability;
  final DateTime predictedFailureDate;
  final DateTime createdAt;

  const Prediction({
    required this.id,
    required this.asset,
    required this.failureProbability,
    required this.predictedFailureDate,
    required this.createdAt,
  });

  factory Prediction.fromJson(Map<String, dynamic> json) {
    return Prediction(
      id: json['id'] as String? ?? '',
      asset: ResourceRef.fromJson(json['asset'] as Map<String, dynamic>? ?? {}),
      failureProbability: (json['failure_probability'] as num?)?.toDouble() ?? 0.0,
      predictedFailureDate: DateTime.tryParse(
            json['predicted_failure_date'] as String? ?? '',
          ) ??
          DateTime.now(),
      createdAt:
          DateTime.tryParse(json['created_at'] as String? ?? '') ??
          DateTime.now(),
    );
  }
}
