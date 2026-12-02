import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AppColors {
  static const Color surface = Color(0xFFEEEEEE);
  static const Color surfaceContainer = Color(0xFFF7F9F9);
  static const Color surfaceContainerHigh = Color(0xFFE6EBEB);
  static const Color botBubble = Color(0xFFDCECEF);
  static const Color primary = Color(0xFF167D8D);
  static const Color secondary = Color(0xFF0E5F6D);
  static const Color iceCyan = Color(0xFFB9E4E8);
  static const Color midnightNavy = Color(0xFF071B2B);
  static const Color onSurfaceVariant = Color(0xFF234D50);
  static const Color outlineVariant = Color(0xFFDCE5E7);
  static const Color error = Color(0xFFBA1A1A);
}

class AppTheme {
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

  static TextStyle headlineLg({Color color = AppColors.midnightNavy}) =>
      GoogleFonts.alatsi(fontSize: 24, height: 1.25, color: color);

  static TextStyle titleMd({Color color = AppColors.midnightNavy}) =>
      GoogleFonts.instrumentSans(
        fontSize: 16,
        fontWeight: FontWeight.w600,
        color: color,
      );

  static TextStyle titleSm({Color color = AppColors.midnightNavy}) =>
      GoogleFonts.instrumentSans(
        fontSize: 14,
        fontWeight: FontWeight.w600,
        color: color,
      );

  static TextStyle bodyMd({Color color = AppColors.midnightNavy}) =>
      GoogleFonts.instrumentSans(fontSize: 14, height: 1.5, color: color);

  static TextStyle bodySm({Color color = AppColors.onSurfaceVariant}) =>
      GoogleFonts.instrumentSans(fontSize: 12, height: 1.4, color: color);

  static TextStyle labelSm({Color color = AppColors.midnightNavy}) =>
      GoogleFonts.instrumentSans(
        fontSize: 11,
        fontWeight: FontWeight.w600,
        color: color,
      );

  static TextStyle monoSm({Color color = AppColors.iceCyan}) =>
      GoogleFonts.sourceCodePro(fontSize: 12, height: 1.45, color: color);
}
