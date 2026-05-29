import '../../../domain/models/audit_log.dart';
import '../../../domain/ports/audit_repository_port.dart';
import '../remote/audit_api_client.dart';

class AuditRepositoryImpl implements AuditRepositoryPort {
  final AuditApiClient remoteClient;

  AuditRepositoryImpl({required this.remoteClient});

  @override
  Future<List<AuditLog>> getAuditLogs() {
    return remoteClient.getAuditLogs();
  }
}
