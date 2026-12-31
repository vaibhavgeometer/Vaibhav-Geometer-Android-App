import 'package:material_ui/material_ui.dart';
import 'package:vaibhav_geometer_app/src/styles/app_colors.dart';

/// User-selectable background theme modes, inspired by lichess-org/mobile.
enum AppThemeMode {
  system('System', 'Match device setting'),
  dark('Dark', 'Deep slate night theme'),
  amoled('AMOLED Black', 'True black for OLED displays'),
  light('Light', 'Crisp daylight theme');

  const AppThemeMode(this.label, this.subtitle);
  final String label;
  final String subtitle;
}

/// Builds cohesive Material 3 themes inspired by lichess-org/mobile's clean surfaces.
ThemeData buildAppTheme({required Brightness brightness, required bool isAmoled}) {
  final isDark = brightness == Brightness.dark;
  final bg = isDark ? (isAmoled ? AppColors.amoledBg : AppColors.darkBg) : AppColors.lightBg;
  final surface = isDark
      ? (isAmoled ? AppColors.amoledSurface : AppColors.darkSurface)
      : AppColors.lightSurface;
  final surfaceElevated = isDark
      ? (isAmoled ? AppColors.amoledSurfaceElevated : AppColors.darkSurfaceElevated)
      : AppColors.lightSurfaceElevated;
  final border = isDark
      ? (isAmoled ? AppColors.amoledBorder : AppColors.darkBorder)
      : AppColors.lightBorder;
  final primary = isDark ? AppColors.cyan : AppColors.cyanLight;
  final secondary = isDark ? AppColors.indigo : AppColors.indigoLight;
  final onBg = isDark ? const Color(0xFFF1F5F9) : const Color(0xFF0F172A);
  final onMuted = isDark ? const Color(0xFF94A3B8) : const Color(0xFF475569);

  final colorScheme = ColorScheme(
    brightness: brightness,
    primary: primary,
    onPrimary: isDark ? const Color(0xFF06202F) : Colors.white,
    secondary: secondary,
    onSecondary: Colors.white,
    tertiary: AppColors.violet,
    onTertiary: Colors.white,
    error: AppColors.danger,
    onError: Colors.white,
    surface: surface,
    onSurface: onBg,
    surfaceContainerHighest: surfaceElevated,
    surfaceContainerHigh: surfaceElevated,
    surfaceContainer: surface,
    surfaceContainerLow: bg,
    surfaceContainerLowest: bg,
    onSurfaceVariant: onMuted,
    outline: border,
    outlineVariant: border.withValues(alpha: 0.6),
  );

  return ThemeData(
    useMaterial3: true,
    brightness: brightness,
    colorScheme: colorScheme,
    scaffoldBackgroundColor: bg,
    canvasColor: bg,
    cardColor: surface,
    dividerColor: border,
    appBarTheme: AppBarTheme(
      backgroundColor: bg,
      foregroundColor: onBg,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      scrolledUnderElevation: 0.5,
      centerTitle: false,
      titleTextStyle: TextStyle(
        color: onBg,
        fontSize: 19,
        fontWeight: FontWeight.w700,
        letterSpacing: -0.3,
      ),
    ),
    cardTheme: CardThemeData(
      color: surface,
      elevation: 0,
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: BorderSide(color: border, width: 1),
      ),
    ),
    navigationBarTheme: NavigationBarThemeData(
      backgroundColor: surface,
      surfaceTintColor: Colors.transparent,
      indicatorColor: primary.withValues(alpha: isDark ? 0.18 : 0.14),
      elevation: 0,
      height: 68,
      labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
      labelTextStyle: WidgetStateProperty.resolveWith((states) {
        final selected = states.contains(WidgetState.selected);
        return TextStyle(
          fontSize: 11.5,
          fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
          color: selected ? primary : onMuted,
        );
      }),
      iconTheme: WidgetStateProperty.resolveWith((states) {
        final selected = states.contains(WidgetState.selected);
        return IconThemeData(size: 23, color: selected ? primary : onMuted);
      }),
    ),
    chipTheme: ChipThemeData(
      backgroundColor: surfaceElevated,
      selectedColor: primary.withValues(alpha: isDark ? 0.22 : 0.16),
      side: BorderSide(color: border),
      labelStyle: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600, color: onBg),
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: surfaceElevated,
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: border),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: border),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: primary, width: 1.5),
      ),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(11)),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        textStyle: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(11)),
        side: BorderSide(color: border),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
        textStyle: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13.5),
      ),
    ),
    snackBarTheme: SnackBarThemeData(
      behavior: SnackBarBehavior.floating,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
    ),
    bottomSheetTheme: BottomSheetThemeData(
      backgroundColor: surface,
      surfaceTintColor: Colors.transparent,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
    ),
    dialogTheme: DialogThemeData(
      backgroundColor: surface,
      surfaceTintColor: Colors.transparent,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
    ),
    listTileTheme: const ListTileThemeData(
      contentPadding: EdgeInsets.symmetric(horizontal: 14, vertical: 2),
    ),
    tabBarTheme: TabBarThemeData(
      indicatorColor: primary,
      labelColor: primary,
      unselectedLabelColor: onMuted,
      dividerColor: border,
      labelStyle: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13.5),
      unselectedLabelStyle: const TextStyle(fontWeight: FontWeight.w500, fontSize: 13.5),
    ),
    progressIndicatorTheme: ProgressIndicatorThemeData(
      color: primary,
      linearTrackColor: surfaceElevated,
    ),
  );
}
