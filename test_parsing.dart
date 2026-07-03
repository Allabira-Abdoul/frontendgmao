import 'dart:convert';
import 'dart:io';
import 'lib/features/maintenance/domain/models/work_order.dart';

void main() {
  final file = File('workorders_response_utf8.json');
  final jsonStr = file.readAsStringSync();
  final List<dynamic> data = jsonDecode(jsonStr);
  
  try {
    for (var i = 0; i < data.length; i++) {
      try {
        final wo = WorkOrder.fromMap(data[i]);
        print('Parsed ${wo.id} successfully');
      } catch (e, st) {
        print('Failed at index $i: $e\n$st');
      }
    }
  } catch (e, st) {
    print('Failed to parse: $e\n$st');
  }
}
