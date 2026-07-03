class MaintenanceSchedule {
  final String id;
  final String assetId;
  final String title;
  final String description;
  final String frequency;
  final int? intervalMonths;
  final double? intervalHours;
  final DateTime? startDate;
  final DateTime? endDate;
  final DateTime? nextScheduledDate;
  final double? nextScheduledUsage;
  final String maintenanceCategory;
  final String maintenanceType;
  final bool isActive;
  final bool requireCounterReading;
  final DateTime createdAt;
  final DateTime updatedAt;

  MaintenanceSchedule({
    required this.id,
    required this.assetId,
    required this.title,
    required this.description,
    required this.frequency,
    this.intervalMonths,
    this.intervalHours,
    this.startDate,
    this.endDate,
    this.nextScheduledDate,
    this.nextScheduledUsage,
    required this.maintenanceCategory,
    required this.maintenanceType,
    required this.isActive,
    required this.requireCounterReading,
    required this.createdAt,
    required this.updatedAt,
  });

  factory MaintenanceSchedule.fromJson(Map<String, dynamic> json) {
    return MaintenanceSchedule(
      id: json['id'] as String,
      assetId: json['asset_id'] as String,
      title: json['title'] as String,
      description: json['description'] as String? ?? '',
      frequency: json['frequency'] as String,
      intervalMonths: json['interval_months'] as int?,
      intervalHours: (json['interval_hours'] as num?)?.toDouble(),
      startDate: json['start_date'] != null
          ? DateTime.parse(json['start_date'] as String).toLocal()
          : null,
      endDate: json['end_date'] != null
          ? DateTime.parse(json['end_date'] as String).toLocal()
          : null,
      nextScheduledDate: json['next_scheduled_date'] != null
          ? DateTime.parse(json['next_scheduled_date'] as String).toLocal()
          : null,
      nextScheduledUsage: (json['next_scheduled_usage'] as num?)?.toDouble(),
      maintenanceCategory: json['maintenance_category'] as String,
      maintenanceType: json['maintenance_type'] as String,
      isActive: json['is_active'] as bool? ?? true,
      requireCounterReading: json['require_counter_reading'] as bool? ?? false,
      createdAt: DateTime.parse(json['created_at'] as String).toLocal(),
      updatedAt: DateTime.parse(json['updated_at'] as String).toLocal(),
    );
  }
}
