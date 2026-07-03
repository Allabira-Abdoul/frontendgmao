import 'dart:io';
import 'package:path_provider/path_provider.dart';

Future<void> exportCsv(String filename, String csvContent) async {
  Directory? directory;
  if (Platform.isAndroid || Platform.isIOS) {
    directory = await getApplicationDocumentsDirectory();
  } else {
    directory = await getDownloadsDirectory();
  }
  
  if (directory == null) {
    throw Exception('Could not find directory to save CSV file.');
  }

  final file = File('${directory.path}/$filename');
  await file.writeAsString(csvContent);
}
