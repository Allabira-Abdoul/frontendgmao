class SyncAction {
  final int? id;
  final String workOrderId;
  final String actionType;
  final String payloadJson;
  final DateTime createdAt;

  SyncAction({
    this.id,
    required this.workOrderId,
    required this.actionType,
    required this.payloadJson,
    required this.createdAt,
  });

  Map<String, dynamic> toMap() {
    return {
      if (id != null) 'id': id,
      'workOrderId': workOrderId,
      'actionType': actionType,
      'payloadJson': payloadJson,
      'createdAt': createdAt.toIso8601String(),
    };
  }

  factory SyncAction.fromMap(Map<String, dynamic> map) {
    return SyncAction(
      id: map['id'],
      workOrderId: map['workOrderId'],
      actionType: map['actionType'],
      payloadJson: map['payloadJson'],
      createdAt: DateTime.parse(map['createdAt']),
    );
  }
}
