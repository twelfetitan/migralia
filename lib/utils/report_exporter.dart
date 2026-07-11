import 'package:intl/intl.dart';
import '../models/migraine_entry.dart';
import 'csv_helper_stub.dart'
    if (dart.library.html) 'csv_helper_web.dart'
    if (dart.library.io) 'csv_helper_mobile.dart';

/// Generates and shares beautifully styled HTML reports from migraine entries.
class ReportExporter {
  ReportExporter._();

  /// Export entries to an HTML file and trigger the sharing/download mechanism.
  ///
  /// Returns `true` if the file was handled successfully.
  static Future<bool> exportAndShare(List<MigraineEntry> entries) async {
    try {
      final htmlString = _generateHTMLReport(entries);
      return await exportReportPlatform(htmlString);
    } catch (e) {
      return false;
    }
  }

  /// Generate visually professional HTML report string from entries.
  static String _generateHTMLReport(List<MigraineEntry> entries) {
    // Sort entries chronologically (newest first)
    final sortedEntries = List<MigraineEntry>.from(entries)
      ..sort((a, b) => b.date.compareTo(a.date));

    final dateFormat = DateFormat('EEEE, d \'de\' MMMM \'de\' yyyy', 'es');
    final formattedReportDate = dateFormat.format(DateTime.now());

    String dateRangeString = '—';
    if (sortedEntries.isNotEmpty) {
      final newest = sortedEntries.first.date;
      final oldest = sortedEntries.last.date;
      final shortFormat = DateFormat('d MMM yyyy', 'es');
      dateRangeString = '${shortFormat.format(oldest)} al ${shortFormat.format(newest)}';
    }

    final tableRows = sortedEntries.map((entry) {
      final dateStr = dateFormat.format(entry.date);
      // Capitalize first letter of weekday
      final capitalizedDateStr = dateStr.isNotEmpty 
          ? '${dateStr[0].toUpperCase()}${dateStr.substring(1)}'
          : dateStr;
      
      final intensityClass = entry.intensity.name; // 'low', 'medium', 'high'
      final intensityLabel = entry.intensity.label; // 'Suave', 'Media', 'Alta'

      return '''
        <tr>
          <td class="date-cell">$capitalizedDateStr</td>
          <td class="intensity-cell">
            <span class="intensity-badge $intensityClass">$intensityLabel</span>
          </td>
        </tr>
      ''';
    }).join('\n');

    return '''
<!DOCTYPE html>
<html lang="es">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Migralia — Reporte de Historial</title>
    <link href="https://fonts.googleapis.com/css2?family=Outfit:wght@300;400;500;600;700;800&display=swap" rel="stylesheet">
    <style>
        :root {
            --primary: #7E57C2;
            --primary-light: #B39DDB;
            --primary-dark: #512DA8;
            --bg: #F8F5FF;
            --surface: #FFFFFF;
            --text-main: #2D2040;
            --text-muted: #6B5E7B;
            --border: #E8E0F0;
            
            --low: #2E7D32;
            --medium: #EF6C00;
            --high: #C62828;
            
            --low-bg: #E8F5E9;
            --medium-bg: #FFF3E0;
            --high-bg: #FFEBEE;
        }

        * {
            box-sizing: border-box;
            margin: 0;
            padding: 0;
        }

        body {
            font-family: 'Outfit', sans-serif;
            background-color: var(--bg);
            color: var(--text-main);
            line-height: 1.5;
            padding: 40px 20px;
        }

        .container {
            max-width: 800px;
            margin: 0 auto;
            background: var(--surface);
            padding: 40px;
            border-radius: 24px;
            box-shadow: 0 10px 30px rgba(126, 87, 194, 0.06);
            border: 1px solid var(--border);
        }

        header {
            display: flex;
            justify-content: space-between;
            align-items: center;
            border-bottom: 2px solid var(--border);
            padding-bottom: 30px;
            margin-bottom: 30px;
        }

        .logo-area h1 {
            font-size: 28px;
            font-weight: 800;
            color: var(--primary);
            letter-spacing: -0.5px;
            display: flex;
            align-items: center;
            gap: 8px;
        }

        .logo-area p {
            font-size: 14px;
            color: var(--text-muted);
            margin-top: 4px;
        }

        .meta-area {
            text-align: right;
        }

        .meta-area .date {
            font-size: 14px;
            font-weight: 600;
            color: var(--text-main);
        }

        .meta-area .subtitle {
            font-size: 12px;
            color: var(--text-muted);
            margin-top: 2px;
        }

        .summary-cards {
            display: grid;
            grid-template-columns: repeat(2, 1fr);
            gap: 20px;
            margin-bottom: 40px;
        }

        .card {
            background: var(--bg);
            padding: 20px;
            border-radius: 16px;
            border: 1px solid var(--border);
        }

        .card .title {
            font-size: 12px;
            text-transform: uppercase;
            font-weight: 600;
            color: var(--text-muted);
            letter-spacing: 0.5px;
            margin-bottom: 6px;
        }

        .card .value {
            font-size: 24px;
            font-weight: 800;
            color: var(--primary-dark);
        }

        table {
            width: 100%;
            border-collapse: collapse;
            margin-top: 10px;
        }

        th {
            text-align: left;
            padding: 14px 20px;
            font-size: 13px;
            font-weight: 600;
            text-transform: uppercase;
            color: var(--text-muted);
            letter-spacing: 0.5px;
            border-bottom: 2px solid var(--border);
        }

        td {
            padding: 16px 20px;
            font-size: 15px;
            border-bottom: 1px solid var(--border);
            color: var(--text-main);
        }

        tr:last-child td {
            border-bottom: none;
        }

        .date-cell {
            font-weight: 500;
        }

        .intensity-badge {
            display: inline-flex;
            align-items: center;
            padding: 6px 14px;
            border-radius: 20px;
            font-size: 13px;
            font-weight: 600;
        }

        .intensity-badge.low {
            background-color: var(--low-bg);
            color: var(--low);
        }

        .intensity-badge.medium {
            background-color: var(--medium-bg);
            color: var(--medium);
        }

        .intensity-badge.high {
            background-color: var(--high-bg);
            color: var(--high);
        }

        .footer {
            margin-top: 50px;
            text-align: center;
            font-size: 12px;
            color: var(--text-muted);
            border-top: 1px solid var(--border);
            padding-top: 20px;
        }

        @media print {
            body {
                background: white;
                padding: 0;
            }
            .container {
                box-shadow: none;
                border: none;
                padding: 0;
            }
            .card {
                background: #fbfbfb;
            }
        }
    </style>
</head>
<body>
    <div class="container">
        <header>
            <div class="logo-area">
                <h1>Migralia 💜</h1>
                <p>Reporte Personal de Migrañas</p>
            </div>
            <div class="meta-area">
                <div class="date">$formattedReportDate</div>
                <div class="subtitle">Generado automáticamente</div>
            </div>
        </header>

        <div class="summary-cards">
            <div class="card">
                <div class="title">Total de Registros</div>
                <div class="value">${entries.length}</div>
            </div>
            <div class="card">
                <div class="title">Rango del Reporte</div>
                <div class="value">$dateRangeString</div>
            </div>
        </div>

        <table>
            <thead>
                <tr>
                    <th>Fecha</th>
                    <th>Intensidad</th>
                </tr>
            </thead>
            <tbody>
                $tableRows
            </tbody>
        </table>

        <div class="footer">
            <p>Generado por la aplicación Migralia — Tu compañero de registro de migrañas</p>
        </div>
    </div>
</body>
</html>
''';
  }
}
