import 'dart:io';

import 'package:csv/csv.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

import '../models/migraine_entry.dart';

/// Generates and shares CSV files from migraine entries.
class CSVExporter {
  CSVExporter._();

  /// Export entries to a CSV file and trigger the share dialog.
  ///
  /// Returns `true` if the file was shared successfully.
  static Future<bool> exportAndShare(List<MigraineEntry> entries) async {
    try {
      final csvString = _generateCSV(entries);
      final file = await _writeToFile(csvString);

      await Share.shareXFiles(
        [XFile(file.path)],
        subject: 'Migralia — Historial de migrañas',
        text: 'Mi historial de migrañas exportado desde Migralia',
      );

      return true;
    } catch (e) {
      return false;
    }
  }

  /// Generate CSV string from entries.
  static String _generateCSV(List<MigraineEntry> entries) {
    final rows = <List<String>>[
      MigraineEntry.csvHeaders(),
      ...entries.map((e) => e.toCSVRow()),
    ];

    return const ListToCsvConverter().convert(rows);
  }

  /// Write CSV string to a temporary file.
  static Future<File> _writeToFile(String csvContent) async {
    final directory = await getTemporaryDirectory();
    final timestamp = DateTime.now().millisecondsSinceEpoch;
    final file = File('${directory.path}/migralia_export_$timestamp.csv');
    return await file.writeAsString(csvContent);
  }
}
