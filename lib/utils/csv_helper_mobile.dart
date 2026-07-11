import 'dart:io';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

/// Mobile/Desktop implementation for exporting HTML reports and sharing.
Future<bool> exportReportPlatform(String htmlContent) async {
  try {
    final directory = await getTemporaryDirectory();
    final timestamp = DateTime.now().millisecondsSinceEpoch;
    final file = File('${directory.path}/migralia_reporte_$timestamp.html');
    await file.writeAsString(htmlContent);

    await Share.shareXFiles(
      [XFile(file.path, mimeType: 'text/html')],
      subject: 'Migralia — Reporte de migrañas',
      text: 'Mi historial de migrañas exportado desde Migralia',
    );
    return true;
  } catch (e) {
    return false;
  }
}
