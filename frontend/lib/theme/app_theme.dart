import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AppColors {
  // Light
  static const Color surface = Color(0xFFEEEEEE);
  static const Color surfaceContainer = Color(0xFFF7F9F9);
  static const Color surfaceContainerHigh = Color(0xFFE6EBEB);
  static const Color botBubble = Color(0xFFDCECEF);
  static const Color outlineVariant = Color(0xFFDCE5E7);
  static const Color onSurfaceVariant = Color(0xFF234D50);

  // Dark
  static const Color darkSurface = Color(0xFF071B2B);
  static const Color darkSurfaceContainer = Color(0xFF0D263B);
  static const Color darkBotBubble = Color(0xFF10314A);
  static const Color darkOutline = Color(0xFF1A425E);

  // Shared
  static const Color primary = Color(0xFF167D8D);
  static const Color secondary = Color(0xFF0E5F6D);
  static const Color iceCyan = Color(0xFFB9E4E8);
  static const Color midnightNavy = Color(0xFF071B2B);
  static const Color error = Color(0xFFBA1A1A);
}

class AppTheme {
  static bool isDark(BuildContext context) =>
      Theme.of(context).brightness == Brightness.dark;

  static Color surface(BuildContext context) =>
      isDark(context) ? AppColors.darkSurface : AppColors.surface;

  static Color card(BuildContext context) => isDark(context)
      ? AppColors.darkSurfaceContainer
      : AppColors.surfaceContainer;

  static Color botBubble(BuildContext context) =>
      isDark(context) ? AppColors.darkBotBubble : AppColors.botBubble;

  static Color divider(BuildContext context) =>
      isDark(context) ? AppColors.darkOutline : AppColors.outlineVariant;

  static Color textPrimary(BuildContext context) =>
      isDark(context) ? AppColors.surface : AppColors.midnightNavy;

  static Color textSecondary(BuildContext context) =>
      isDark(context) ? AppColors.iceCyan : AppColors.onSurfaceVariant;

  static ThemeData get lightTheme {
    final base = ThemeData.light(useMaterial3: true);
    return base.copyWith(
      scaffoldBackgroundColor: AppColors.surface,
      colorScheme: const ColorScheme.light(
        surface: AppColors.surface,
        primary: AppColors.primary,
        secondary: AppColors.secondary,
        onSurface: AppColors.midnightNavy,
        onPrimary: Colors.white,
        error: AppColors.error,
      ),
      textTheme: base.textTheme.apply(
        fontFamily: GoogleFonts.instrumentSans().fontFamily,
        bodyColor: AppColors.midnightNavy,
        displayColor: AppColors.midnightNavy,
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: AppColors.surface,
        foregroundColor: AppColors.midnightNavy,
        elevation: 0,
        scrolledUnderElevation: 0,
      ),
    );
  }

  static ThemeData get darkTheme {
    final base = ThemeData.dark(useMaterial3: true);
    return base.copyWith(
      scaffoldBackgroundColor: AppColors.darkSurface,
      colorScheme: const ColorScheme.dark(
        surface: AppColors.darkSurface,
        primary: AppColors.primary,
        secondary: AppColors.iceCyan,
        onSurface: AppColors.surface,
        onPrimary: Colors.white,
        error: AppColors.error,
      ),
      textTheme: base.textTheme.apply(
        fontFamily: GoogleFonts.instrumentSans().fontFamily,
        bodyColor: AppColors.surface,
        displayColor: AppColors.surface,
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: AppColors.darkSurface,
        foregroundColor: AppColors.surface,
        elevation: 0,
        scrolledUnderElevation: 0,
      ),
    );
  }

  static TextStyle headlineLg({Color? color}) =>
      GoogleFonts.alatsi(fontSize: 24, height: 1.25, color: color);

  static TextStyle titleMd({Color? color}) => GoogleFonts.instrumentSans(
        fontSize: 16,
        fontWeight: FontWeight.w600,
        color: color,
      );

  static TextStyle titleSm({Color? color}) => GoogleFonts.instrumentSans(
        fontSize: 14,
        fontWeight: FontWeight.w600,
        color: color,
      );

  static TextStyle bodyMd({Color? color}) =>
      GoogleFonts.instrumentSans(fontSize: 14, height: 1.5, color: color);

  static TextStyle bodySm({Color? color}) =>
      GoogleFonts.instrumentSans(fontSize: 12, height: 1.4, color: color);

  static TextStyle labelSm({Color? color}) => GoogleFonts.instrumentSans(
        fontSize: 11,
        fontWeight: FontWeight.w600,
        color: color,
      );

  static TextStyle monoSm({Color color = AppColors.iceCyan}) =>
      GoogleFonts.sourceCodePro(fontSize: 12, height: 1.45, color: color);
}