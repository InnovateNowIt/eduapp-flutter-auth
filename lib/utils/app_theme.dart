// lib/utils/app_theme.dart
import 'package:flutter/material.dart';

class AppTheme {
  AppTheme._();
  static const Color primary       = Color(0xFF0D0D2B);
  static const Color secondary     = Color(0xFF1A1150);
  static const Color accent        = Color(0xFF6C47FF);
  static const Color accentLight   = Color(0xFF9B80FF);
  static const Color highlight     = Color(0xFFFF4785);
  static const Color highlightLight= Color(0xFFFF7BAA);
  static const Color background = Color(0xFFF8F7FF);
  static const Color teal          = Color(0xFF00D4AA);
  static const Color amber         = Color(0xFFFFB830);
  static const Color surface       = Color(0xFFF4F3FF);
  static const Color cardBg        = Color(0xFFFFFFFF);
  static const Color textPrimary   = Color(0xFF0D0D2B);
  static const Color textSecondary = Color(0xFF6B7280);
  static const Color textLight     = Color(0xFF9CA3AF);
  static const Color inputBorder   = Color(0xFFE5E7EB);
  static const Color inputFocus    = Color(0xFF6C47FF);
  static const Color successColor  = Color(0xFF00D4AA);
  static const Color errorColor    = Color(0xFFFF4757);
  static const Color warningColor  = Color(0xFFFFB830);

  static const LinearGradient primaryGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFF0D0D2B), Color(0xFF1A1150), Color(0xFF2D1B8E)],
  );
  static const LinearGradient accentGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFF6C47FF), Color(0xFF9B80FF)],
  );
  static const LinearGradient highlightGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFFFF4785), Color(0xFFFF7BAA)],
  );
  static const LinearGradient tealGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFF00D4AA), Color(0xFF00B4D8)],
  );

  static ThemeData get theme {
    return ThemeData(
      useMaterial3: true,
      fontFamily: 'Roboto',
      colorScheme: ColorScheme.fromSeed(seedColor: accent, brightness: Brightness.light),
      scaffoldBackgroundColor: surface,
      appBarTheme: const AppBarTheme(
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
        titleTextStyle: TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.w700, letterSpacing: 0.5),
        iconTheme: IconThemeData(color: Colors.white),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: accent,
          foregroundColor: Colors.white,
          minimumSize: const Size(double.infinity, 56),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700, letterSpacing: 0.5),
          elevation: 0,
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: Colors.white,
        contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: const BorderSide(color: inputBorder, width: 1.5)),
        enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: const BorderSide(color: inputBorder, width: 1.5)),
        focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: const BorderSide(color: inputFocus, width: 2)),
        errorBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: const BorderSide(color: errorColor, width: 1.5)),
        focusedErrorBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: const BorderSide(color: errorColor, width: 2)),
        labelStyle: const TextStyle(color: textSecondary, fontSize: 14),
        hintStyle: const TextStyle(color: textLight, fontSize: 14),
        errorStyle: const TextStyle(color: errorColor, fontSize: 12),
        prefixIconColor: accent,
        suffixIconColor: textSecondary,
      ),
    );
  }

  static const TextStyle headingLarge = TextStyle(fontSize: 30, fontWeight: FontWeight.w900, color: Colors.white, letterSpacing: -0.5, height: 1.2);
  static const TextStyle headingMedium = TextStyle(fontSize: 22, fontWeight: FontWeight.w700, color: textPrimary, letterSpacing: -0.3);
  static const TextStyle bodyText = TextStyle(fontSize: 14, color: textSecondary, height: 1.5);
}
