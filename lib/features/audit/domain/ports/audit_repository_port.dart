import '../models/audit_log.dart';

abstract class AuditRepositoryPort {
  Future<List<AuditLog>> getAuditLogs();
}
