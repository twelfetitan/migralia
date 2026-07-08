import 'package:flutter/material.dart';

/// Migralia color palette — lavender/violet tones for migraine awareness.
class AppColors {
  AppColors._();

  // Primary palette
  static const Color primaryLight = Color(0xFFB39DDB);  // Light lavender
  static const Color primary = Color(0xFF7E57C2);        // Deep violet
  static const Color primaryDark = Color(0xFF512DA8);     // Dark purple

  // Surface colors (light theme)
  static const Color backgroundLight = Color(0xFFF8F5FF);
  static const Color surfaceLight = Color(0xFFFFFFFF);
  static const Color cardLight = Color(0xFFFFFFFF);

  // Surface colors (dark theme)
  static const Color backgroundDark = Color(0xFF1A1126);
  static const Color surfaceDark = Color(0xFF261B36);
  static const Color cardDark = Color(0xFF2E2142);

  // Intensity colors
  static const Color intensityLow = Color(0xFF66BB6A);    // Soft green
  static const Color intensityMedium = Color(0xFFFFA726);  // Warm amber
  static const Color intensityHigh = Color(0xFFEF5350);    // Vivid red

  // Accent & neutral
  static const Color accent = Color(0xFF80CBC4);           // Teal accent
  static const Color textPrimary = Color(0xFF2D2040);
  static const Color textSecondary = Color(0xFF6B5E7B);
  static const Color textOnPrimary = Color(0xFFFFFFFF);
  static const Color divider = Color(0xFFE8E0F0);

  // Chart colors
  static const List<Color> chartPalette = [
    Color(0xFF7E57C2),
    Color(0xFFEF5350),
    Color(0xFFFFA726),
    Color(0xFF66BB6A),
    Color(0xFF42A5F5),
    Color(0xFFAB47BC),
  ];
}

/// Intensity levels for migraine entries.
enum MigraineIntensity {
  low,
  medium,
  high;

  /// User-facing label in Spanish.
  String get label {
    switch (this) {
      case MigraineIntensity.low:
        return 'Suave';
      case MigraineIntensity.medium:
        return 'Media';
      case MigraineIntensity.high:
        return 'Alta';
    }
  }

  /// Associated color for the intensity.
  Color get color {
    switch (this) {
      case MigraineIntensity.low:
        return AppColors.intensityLow;
      case MigraineIntensity.medium:
        return AppColors.intensityMedium;
      case MigraineIntensity.high:
        return AppColors.intensityHigh;
    }
  }

  /// Icon for the intensity.
  IconData get icon {
    switch (this) {
      case MigraineIntensity.low:
        return Icons.sentiment_satisfied_alt;
      case MigraineIntensity.medium:
        return Icons.sentiment_neutral;
      case MigraineIntensity.high:
        return Icons.sentiment_very_dissatisfied;
    }
  }

  /// Numeric value for calculations.
  int get numericValue {
    switch (this) {
      case MigraineIntensity.low:
        return 1;
      case MigraineIntensity.medium:
        return 2;
      case MigraineIntensity.high:
        return 3;
    }
  }

  /// Create from stored string.
  static MigraineIntensity fromString(String value) {
    return MigraineIntensity.values.firstWhere(
      (e) => e.name == value,
      orElse: () => MigraineIntensity.medium,
    );
  }
}

/// Predefined migraine triggers.
class Triggers {
  Triggers._();

  static const List<String> all = [
    'Estrés',
    'Falta de sueño',
    'Alimentación',
    'Luz intensa',
    'Ruido',
    'Clima',
    'Pantallas',
    'Alcohol',
    'Cafeína',
    'Deshidratación',
    'Ejercicio',
    'Menstruación',
    'Otro',
  ];

  /// Icon for each trigger.
  static IconData iconFor(String trigger) {
    switch (trigger) {
      case 'Estrés':
        return Icons.psychology;
      case 'Falta de sueño':
        return Icons.bedtime;
      case 'Alimentación':
        return Icons.restaurant;
      case 'Luz intensa':
        return Icons.light_mode;
      case 'Ruido':
        return Icons.volume_up;
      case 'Clima':
        return Icons.cloud;
      case 'Pantallas':
        return Icons.phone_android;
      case 'Alcohol':
        return Icons.local_bar;
      case 'Cafeína':
        return Icons.coffee;
      case 'Deshidratación':
        return Icons.water_drop;
      case 'Ejercicio':
        return Icons.fitness_center;
      case 'Menstruación':
        return Icons.favorite;
      default:
        return Icons.more_horiz;
    }
  }
}

/// Shared border radius values.
class AppRadius {
  AppRadius._();

  static const double small = 8.0;
  static const double medium = 12.0;
  static const double large = 16.0;
  static const double extraLarge = 24.0;
  static const double card = 20.0;
}

/// Shared spacing values.
class AppSpacing {
  AppSpacing._();

  static const double xs = 4.0;
  static const double sm = 8.0;
  static const double md = 16.0;
  static const double lg = 24.0;
  static const double xl = 32.0;
  static const double xxl = 48.0;
}
