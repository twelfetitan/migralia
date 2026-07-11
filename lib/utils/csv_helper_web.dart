import 'dart:convert';
import 'dart:html' as html;

/// Web implementation for downloading an HTML report file.
Future<bool> exportReportPlatform(String htmlContent) async {
  try {
    final bytes = utf8.encode(htmlContent);
    final blob = html.Blob([bytes], 'text/html');
    final url = html.Url.createObjectUrlFromBlob(blob);
    final anchor = html.document.createElement('a') as html.AnchorElement
      ..href = url
      ..style.display = 'none'
      ..download = 'migralia_reporte_${DateTime.now().millisecondsSinceEpoch}.html';
    html.document.body?.children.add(anchor);
    anchor.click();
    html.document.body?.children.remove(anchor);
    html.Url.revokeObjectUrl(url);
    return true;
  } catch (e) {
    return false;
  }
}
