import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AppColors {
  static const bg = Color(0xFF0B0B0B);
  static const surface = Color(0xFF161616);
  static const surface2 = Color(0xFF1F1F1F);
  static const border = Color(0xFF2A2A2A);
  static const red = Color(0xFFFF3B30);
  static const muted = Color(0xFF9E9E9E);
  static const accent = red;
  static const success = Color(0xFF34C759);
  static const surfaceVariant = surface2;
  static const textPrimary = Colors.white;
  static const textSecondary = muted;
}

/// Shared spacing/alignment tokens so every screen lines up on the
/// same grid: 20 page padding, 16 card padding, 12 card gap,
/// 24 section gap, 52 primary buttons, 48 minimum touch targets.
class AppSpacing {
  static const page = 20.0;
  static const cardPadding = 16.0;
  static const cardGap = 12.0;
  static const sectionGap = 24.0;
  static const buttonHeight = 52.0;
  static const touchTarget = 48.0;
}

ThemeData buildTheme() {
  final base = ThemeData.dark(useMaterial3: true);
  final radius14 = RoundedRectangleBorder(
    borderRadius: BorderRadius.circular(14),
  );
  return base.copyWith(
    scaffoldBackgroundColor: AppColors.bg,
    colorScheme: base.colorScheme.copyWith(
      primary: AppColors.red,
      surface: AppColors.surface,
      onSurface: Colors.white,
    ),
    textTheme: GoogleFonts.cairoTextTheme(base.textTheme),
    appBarTheme: const AppBarTheme(
      backgroundColor: AppColors.bg,
      elevation: 0,
      centerTitle: false,
      // Align the title with the 20px page padding used by every screen.
      titleSpacing: AppSpacing.page,
    ),
    cardTheme: CardThemeData(
      color: AppColors.surface,
      elevation: 0,
      // No default 4px card margin: gaps come only from AppSpacing,
      // so stacked cards are evenly spaced on every screen.
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: const BorderSide(color: AppColors.border),
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: AppColors.surface2,
      contentPadding:
          const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: AppColors.border),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: AppColors.border),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: AppColors.red),
      ),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        backgroundColor: AppColors.red,
        foregroundColor: Colors.white,
        minimumSize: const Size(0, AppSpacing.buttonHeight),
        padding: const EdgeInsets.symmetric(horizontal: 20),
        shape: radius14,
        textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        foregroundColor: Colors.white,
        side: const BorderSide(color: AppColors.border),
        minimumSize: const Size(0, AppSpacing.buttonHeight),
        padding: const EdgeInsets.symmetric(horizontal: 20),
        shape: radius14,
        textStyle: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        foregroundColor: AppColors.textPrimary,
        minimumSize: const Size(0, AppSpacing.touchTarget),
        padding: const EdgeInsets.symmetric(horizontal: 12),
        shape: radius14,
      ),
    ),
    iconButtonTheme: IconButtonThemeData(
      style: IconButton.styleFrom(
        minimumSize: const Size.square(AppSpacing.touchTarget),
        tapTargetSize: MaterialTapTargetSize.padded,
      ),
    ),
    chipTheme: base.chipTheme.copyWith(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      labelPadding: EdgeInsets.zero,
      side: const BorderSide(color: AppColors.border),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(99)),
    ),
    segmentedButtonTheme: SegmentedButtonThemeData(
      style: SegmentedButton.styleFrom(
        minimumSize: const Size(0, AppSpacing.touchTarget),
        shape: radius14,
      ),
    ),
    listTileTheme: const ListTileThemeData(
      contentPadding: EdgeInsets.zero,
      minTileHeight: 56,
      horizontalTitleGap: 12,
      iconColor: AppColors.textSecondary,
    ),
    dividerTheme: const DividerThemeData(
      color: AppColors.border,
      thickness: 1,
      space: 1,
    ),
    dialogTheme: DialogThemeData(
      backgroundColor: AppColors.surface,
      insetPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      actionsPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
    ),
    snackBarTheme: SnackBarThemeData(
      behavior: SnackBarBehavior.floating,
      backgroundColor: AppColors.surface2,
      contentTextStyle: const TextStyle(color: Colors.white),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      insetPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
    ),
    navigationBarTheme: NavigationBarThemeData(
      backgroundColor: AppColors.surface,
      height: 72,
      indicatorColor: AppColors.red.withValues(alpha: 0.18),
      // Slightly smaller labels so long Arabic labels
      // fit their equal-width destinations without clipping.
      labelTextStyle: WidgetStateProperty.all(
        const TextStyle(fontSize: 11.5, fontWeight: FontWeight.w600),
      ),
    ),
  );
}

ThemeData buildAppTheme() => buildTheme();
