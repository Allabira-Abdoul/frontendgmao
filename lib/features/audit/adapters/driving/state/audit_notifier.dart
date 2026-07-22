import '../../../../../core/state/view_state.dart';
import 'package:flutter/foundation.dart';
import '../../../domain/models/audit_log.dart';
import '../../../domain/ports/audit_repository_port.dart';

class AuditNotifier extends ChangeNotifier {
  final AuditRepositoryPort repository;

  AuditNotifier({required this.repository});

  ViewState _status = ViewState.initial;
  List<AuditLog> _logs = [];
  String _error = '';

  ViewState get status => _status;
  List<AuditLog> get logs => _logs;
  String get error => _error;

  Future<void> loadLogs() async {
    _status = ViewState.loading;
    notifyListeners();
    try {
      _logs = await repository.getAuditLogs();
      _status = ViewState.loaded;
    } catch (e) {
      _error = e.toString();
      _status = ViewState.error;
    }
    notifyListeners();
  }
}
