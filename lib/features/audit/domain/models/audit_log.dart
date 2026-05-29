class AuditLog {
  final String id;
  final String serviceName;
  final String action;
  final String details;
  final String? userName;
  final DateTime performedAt;

  const AuditLog({
    required this.id,
    required this.serviceName,
    required this.action,
    required this.details,
    this.userName,
    required this.performedAt,
  });

  factory AuditLog.fromJson(Map<String, dynamic> json) {
    return AuditLog(
      id: json['id'] as String? ?? '',
      serviceName: json['service_name'] as String? ?? '',
      action: json['action'] as String? ?? '',
      details: json['details'] as String? ?? '',
      userName: json['user_name'] as String?,
      performedAt:
          DateTime.tryParse(json['performed_at'] as String? ?? '') ??
          DateTime.now(),
    );
  }
}
