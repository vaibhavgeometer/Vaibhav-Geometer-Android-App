import 'package:material_ui/material_ui.dart';

/// Signature palette uniting vaibhavgeometer.github.io accents with lichess-org/mobile's
/// crisp, high-contrast dark-first surfaces.
class AppColors {
  AppColors._();

  // Brand accents
  static const Color cyan = Color(0xFF38BDF8);
  static const Color cyanLight = Color(0xFF0284C7);
  static const Color indigo = Color(0xFF6366F1);
  static const Color indigoLight = Color(0xFF4F46E5);
  static const Color violet = Color(0xFF818CF8);

  // Dark surfaces (matches website #0a0e17)
  static const Color darkBg = Color(0xFF0A0E17);
  static const Color darkSurface = Color(0xFF111827);
  static const Color darkSurfaceElevated = Color(0xFF1A2234);
  static const Color darkBorder = Color(0xFF243044);

  // AMOLED surfaces (inspired by lichess-org/mobile AMOLED mode)
  static const Color amoledBg = Color(0xFF000000);
  static const Color amoledSurface = Color(0xFF0E1117);
  static const Color amoledSurfaceElevated = Color(0xFF161B26);
  static const Color amoledBorder = Color(0xFF222938);

  // Light surfaces
  static const Color lightBg = Color(0xFFF8FAFC);
  static const Color lightSurface = Color(0xFFFFFFFF);
  static const Color lightSurfaceElevated = Color(0xFFF1F5F9);
  static const Color lightBorder = Color(0xFFE2E8F0);

  // Semantic colors
  static const Color success = Color(0xFF10B981);
  static const Color info = Color(0xFF06B6D4);
  static const Color warning = Color(0xFFF59E0B);
  static const Color danger = Color(0xFFEF4444);
  static const Color purple = Color(0xFFA855F7);
  static const Color muted = Color(0xFF94A3B8);

  // CBT palette colors (official NTA/GATE/JAM style)
  static const Color cbtAnswered = Color(0xFF10B981);
  static const Color cbtNotAnswered = Color(0xFFEF4444);
  static const Color cbtMarked = Color(0xFF8B5CF6);
  static const Color cbtAnsweredMarked = Color(0xFF6366F1);
  static const Color cbtNotVisited = Color(0xFF475569);

  // 5-tier canonical difficulty colors
  static Color difficultyColor(String? id) {
    switch (id) {
      case 'very_easy':
        return success;
      case 'easy':
        return info;
      case 'medium':
        return warning;
      case 'hard':
        return danger;
      case 'hardest':
        return purple;
      default:
        return muted;
    }
  }

  static String difficultyLabel(String? id) {
    switch (id) {
      case 'very_easy':
        return 'Very Easy';
      case 'easy':
        return 'Easy';
      case 'medium':
        return 'Medium';
      case 'hard':
        return 'Hard';
      case 'hardest':
        return 'Hardest';
      default:
        return 'Unrated';
    }
  }

  static String difficultyShortLabel(String? id) {
    switch (id) {
      case 'very_easy':
        return 'V. Easy';
      case 'easy':
        return 'Easy';
      case 'medium':
        return 'Med';
      case 'hard':
        return 'Hard';
      case 'hardest':
        return 'Hardest';
      default:
        return 'Unrated';
    }
  }
}
