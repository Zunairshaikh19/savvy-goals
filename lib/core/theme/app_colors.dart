import 'package:material_ui/material_ui.dart';

/// Brand palette for Savvy Goals.
abstract final class AppColors {
  static const background = Color(0xFF0E1116);
  static const surface = Color(0xFF171B22);
  static const surfaceHigh = Color(0xFF20262F);
  static const border = Color(0xFF2A313C);

  static const primary = Color(0xFF7CF29C); // mint
  static const secondary = Color(0xFF8B8CFF); // periwinkle
  static const accent = Color(0xFFFFC66D); // warm gold

  static const textPrimary = Color(0xFFF3F5F7);
  static const textSecondary = Color(0xFF9AA4B2);
  static const danger = Color(0xFFFF6B6B);

  /// Colours a user can pick for a goal.
  static const goalPalette = <Color>[
    Color(0xFF7CF29C),
    Color(0xFF8B8CFF),
    Color(0xFFFFC66D),
    Color(0xFFFF8FB1),
    Color(0xFF5FD4F4),
    Color(0xFFFF9F5A),
  ];

  static const heroGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFF1F6F4A), Color(0xFF2C2F7A)],
  );
}
