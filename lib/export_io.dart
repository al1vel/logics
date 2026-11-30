import 'dart:io';

Future<String> saveLog(String data) async {
  final file = File('logics-${DateTime.now().microsecondsSinceEpoch}.csv');
  await file.writeAsString(data);
  return file.absolute.path;
}
