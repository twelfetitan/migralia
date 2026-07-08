import '../utils/constants.dart';

/// Represents a single migraine log entry.
class MigraineEntry {
  final int? id;
  final DateTime date;
  final MigraineIntensity intensity;
  final double? durationHours;
  final List<String> triggers;
  final String? notes;

  const MigraineEntry({
    this.id,
    required this.date,
    required this.intensity,
    this.durationHours,
    this.triggers = const [],
    this.notes,
  });

  /// Create a copy with optional overrides.
  MigraineEntry copyWith({
    int? id,
    DateTime? date,
    MigraineIntensity? intensity,
    double? durationHours,
    List<String>? triggers,
    String? notes,
  }) {
    return MigraineEntry(
      id: id ?? this.id,
      date: date ?? this.date,
      intensity: intensity ?? this.intensity,
      durationHours: durationHours ?? this.durationHours,
      triggers: triggers ?? this.triggers,
      notes: notes ?? this.notes,
    );
  }

  /// Serialize to a map for SQLite storage.
  Map<String, dynamic> toMap() {
    return {
      if (id != null) 'id': id,
      'date': date.toIso8601String(),
      'intensity': intensity.name,
      'duration_hours': durationHours,
      'triggers': triggers.join('|'),
      'notes': notes ?? '',
    };
  }

  /// Deserialize from a SQLite map.
  factory MigraineEntry.fromMap(Map<String, dynamic> map) {
    return MigraineEntry(
      id: map['id'] as int?,
      date: DateTime.parse(map['date'] as String),
      intensity: MigraineIntensity.fromString(map['intensity'] as String),
      durationHours: map['duration_hours'] as double?,
      triggers: (map['triggers'] as String?)?.isNotEmpty == true
          ? (map['triggers'] as String).split('|')
          : [],
      notes: (map['notes'] as String?)?.isNotEmpty == true
          ? map['notes'] as String
          : null,
    );
  }

  /// Convert to a list of strings for CSV export.
  List<String> toCSVRow() {
    return [
      date.toIso8601String().split('T').first,
      intensity.label,
      durationHours?.toString() ?? '',
      triggers.join(', '),
      notes ?? '',
    ];
  }

  /// CSV header row.
  static List<String> csvHeaders() {
    return ['Fecha', 'Intensidad', 'Duración (horas)', 'Triggers', 'Notas'];
  }

  @override
  String toString() {
    return 'MigraineEntry(id: $id, date: $date, intensity: ${intensity.label})';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is MigraineEntry && other.id == id;
  }

  @override
  int get hashCode => id.hashCode;
}
