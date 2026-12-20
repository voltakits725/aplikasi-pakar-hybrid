import 'package:flutter/material.dart';

class AppColors {
  static const Color primary = Color(0xFF1A58B7);
  static const Color primaryContainer = Color(0xFF3D72D2);
  static const Color primarySoft = Color(0xFFD8E2FF);
  static const Color primaryFixedDim = Color(0xFFAEC6FF);
  static const Color onPrimaryFixed = Color(0xFF001A43);
  static const Color onPrimaryFixedVariant = Color(0xFF004397);

  static const Color secondary = Color(0xFF315F9D);
  static const Color secondaryFixed = Color(0xFFD5E3FF);
  static const Color secondaryContainer = Color(0xFF90BAFE);
  static const Color onSecondaryContainer = Color(0xFF154986);

  static const Color tertiary = Color(0xFF006860);
  static const Color tertiaryContainer = Color(0xFF00837A);
  static const Color tertiaryFixed = Color(0xFF8EF4E9);
  static const Color onTertiaryFixedVariant = Color(0xFF00504A);

  static const Color error = Color(0xFFBA1A1A);
  static const Color errorContainer = Color(0xFFFFDAD6);
  static const Color onErrorContainer = Color(0xFF93000A);

  static const Color background = Color(0xFFF7F9FC);
  static const Color surface = Color(0xFFFFFFFF);
  static const Color surfaceLow = Color(0xFFF2F4F7);
  static const Color surfaceContainer = Color(0xFFECEEF1);

  static const Color textPrimary = Color(0xFF191C1E);
  static const Color textSecondary = Color(0xFF424752);
  static const Color outline = Color(0xFF737784);
  static const Color border = Color(0xFFC3C6D4);

  static const Color splashTop = Color(0xFF6B99F5);
  static const Color splashMid = Color(0xFF5B8DEF);
  static const Color splashBottom = Color(0xFF4C80EC);

  static Color kategoriColor(String kategori) {
    switch (kategori) {
      case 'Normal':
        return tertiary;
      case 'Ringan':
        return primaryContainer;
      case 'Sedang':
        return secondary;
      default:
        return error;
    }
  }

  static Color kategoriBg(String kategori) {
    switch (kategori) {
      case 'Normal':
        return const Color(0xFFDDF7F3);
      case 'Ringan':
        return primarySoft;
      case 'Sedang':
        return secondaryFixed;
      default:
        return const Color(0xFFFFE5E3);
    }
  }

  static Color statusColor(String status) {
    switch (status) {
      case 'Selesai':
        return tertiary;
      case 'Pendampingan':
        return primary;
      default:
        return error;
    }
  }

  static Color statusBg(String status) {
    switch (status) {
      case 'Selesai':
        return const Color(0xFFDDF7F3);
      case 'Pendampingan':
        return primarySoft;
      default:
        return const Color(0xFFFFE5E3);
    }
  }
}

class AppShadows {
  static List<BoxShadow> get card => [
        BoxShadow(
          color: AppColors.primary.withValues(alpha: 0.06),
          blurRadius: 24,
          offset: const Offset(0, 8),
        ),
      ];

  static List<BoxShadow> get primaryButton => [
        BoxShadow(
          color: AppColors.primary.withValues(alpha: 0.28),
          blurRadius: 18,
          offset: const Offset(0, 6),
        ),
      ];
}

class AppTheme {
  static ThemeData get lightTheme {
    return ThemeData(
      useMaterial3: true,
      colorScheme: ColorScheme.fromSeed(
        seedColor: AppColors.primary,
        primary: AppColors.primary,
        secondary: AppColors.secondary,
        tertiary: AppColors.tertiary,
        error: AppColors.error,
        surface: AppColors.surface,
        brightness: Brightness.light,
      ),
      scaffoldBackgroundColor: AppColors.background,
      appBarTheme: const AppBarTheme(
        backgroundColor: AppColors.background,
        foregroundColor: AppColors.textPrimary,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: true,
        titleTextStyle: TextStyle(
          color: AppColors.textPrimary,
          fontSize: 18,
          fontWeight: FontWeight.w700,
          letterSpacing: -0.2,
        ),
      ),
      cardTheme: CardThemeData(
        color: AppColors.surface,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18),
          side: BorderSide(color: AppColors.border.withValues(alpha: 0.5)),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: AppColors.surface,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 14,
        ),
        hintStyle: const TextStyle(
          color: AppColors.outline,
          fontSize: 14,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: AppColors.border.withValues(alpha: 0.7)),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: AppColors.border.withValues(alpha: 0.7)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: AppColors.primary, width: 1.5),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: AppColors.primary,
          foregroundColor: Colors.white,
          elevation: 0,
          padding: const EdgeInsets.symmetric(vertical: 15, horizontal: 22),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(999),
          ),
          textStyle: const TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: AppColors.primary,
          backgroundColor: AppColors.surface,
          side: BorderSide(color: AppColors.border.withValues(alpha: 0.8)),
          padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 22),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(999),
          ),
          textStyle: const TextStyle(
            fontSize: 14.5,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }
}
