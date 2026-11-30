// ignore_for_file: deprecated_member_use, avoid_web_libraries_in_flutter
import 'dart:html' as html;

Future<String> saveLog(String data) async {
  final url = html.Url.createObjectUrlFromBlob(
    html.Blob([data], 'text/csv;charset=utf-8'),
  );
  (html.AnchorElement(href: url)..download = 'logics.csv').click();
  await Future<void>.delayed(const Duration(seconds: 1));
  html.Url.revokeObjectUrl(url);
  return 'logics.csv';
}
