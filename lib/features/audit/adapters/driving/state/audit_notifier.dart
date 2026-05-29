import 'package:flutter/foundation.dart';
import '../../../domain/models/audit_log.dart';
import '../../../domain/ports/audit_repository_port.dart';

enum AuditStatus { initial, loading, loaded, error }

class AuditNotifier extends ChangeNotifier {
  final AuditRepositoryPort repository;

  AuditNotifier({required this.repository});

  AuditStatus _status = AuditStatus.initial;
  List<AuditLog> _logs = [];
  String _error = '';

  AuditStatus get status => _status;
  List<AuditLog> get logs => _logs;
  String get error => _error;

  Future<void> loadLogs() async {
    _status = AuditStatus.loading;
    notifyListeners();
    try {
      _logs = await repository.getAuditLogs();
      _status = AuditStatus.loaded;
    } catch (e) {
      _error = e.toString();
      _status = AuditStatus.error;
    }
    notifyListeners();
  }
}
