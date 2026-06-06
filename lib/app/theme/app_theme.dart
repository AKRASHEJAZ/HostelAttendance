import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AppTheme {
  const AppTheme._();

  static ThemeData light() {
    return _buildTheme(
      brightness: Brightness.light,
      background: const Color(0xFFE7E7E2),
      surface: const Color(0xFFF6F5F0),
      surfaceMuted: const Color(0xFFE0DED7),
      primary: const Color(0xFF141414),
      secondary: const Color(0xFF2A2A2A),
      accent: const Color(0xFFFFE100),
      accentAlt: const Color(0xFF69F7EE),
      border: const Color(0xFF101010),
      textPrimary: const Color(0xFF111111),
      textSecondary: const Color(0xFF3D3D3D),
      shadow: const Color(0xFF1B1B1B),
      onPrimary: Colors.white,
    );
  }

  static ThemeData dark() {
    return _buildTheme(
      brightness: Brightness.dark,
      background: const Color(0xFF0F1012),
      surface: const Color(0xFF181A1F),
      surfaceMuted: const Color(0xFF13151A),
      primary: const Color(0xFFFFE100),
      secondary: const Color(0xFF69F7EE),
      accent: const Color(0xFFFFE100),
      accentAlt: const Color(0xFF69F7EE),
      border: const Color(0xFFFFE100),
      textPrimary: const Color(0xFFF8F7F2),
      textSecondary: const Color(0xFFB3B7BE),
      shadow: const Color(0xFF050505),
      onPrimary: const Color(0xFF101010),
    );
  }

  static ThemeData _buildTheme({
    required Brightness brightness,
    required Color background,
    required Color surface,
    required Color surfaceMuted,
    required Color primary,
    required Color secondary,
    required Color accent,
    required Color accentAlt,
    required Color border,
    required Color textPrimary,
    required Color textSecondary,
    required Color shadow,
    required Color onPrimary,
  }) {
    final isDark = brightness == Brightness.dark;
    final effectiveBorder = isDark ? accent : border;

    final base = ThemeData(
      useMaterial3: true,
      brightness: brightness,
      colorScheme: ColorScheme(
        brightness: brightness,
        primary: primary,
        onPrimary: onPrimary,
        secondary: secondary,
        onSecondary: isDark ? Colors.black : Colors.white,
        error: const Color(0xFFE53935),
        onError: Colors.white,
        surface: surface,
        onSurface: textPrimary,
      ),
      scaffoldBackgroundColor: background,
      cardColor: surface,
      dividerColor: border,
    );

    final textTheme = GoogleFonts.rajdhaniTextTheme(base.textTheme).copyWith(
      displayLarge: GoogleFonts.orbitron(
        textStyle: base.textTheme.displayLarge,
        color: textPrimary,
        fontWeight: FontWeight.w700,
        letterSpacing: 1.4,
      ),
      displayMedium: GoogleFonts.orbitron(
        textStyle: base.textTheme.displayMedium,
        color: textPrimary,
        fontWeight: FontWeight.w700,
        letterSpacing: 1.2,
      ),
      displaySmall: GoogleFonts.orbitron(
        textStyle: base.textTheme.displaySmall,
        color: textPrimary,
        fontWeight: FontWeight.w700,
        letterSpacing: 1.1,
      ),
      headlineLarge: GoogleFonts.orbitron(
        textStyle: base.textTheme.headlineLarge,
        color: textPrimary,
        fontWeight: FontWeight.w700,
        letterSpacing: 1.0,
      ),
      headlineMedium: GoogleFonts.orbitron(
        textStyle: base.textTheme.headlineMedium,
        color: textPrimary,
        fontWeight: FontWeight.w700,
        letterSpacing: 0.9,
      ),
      headlineSmall: GoogleFonts.orbitron(
        textStyle: base.textTheme.headlineSmall,
        color: textPrimary,
        fontWeight: FontWeight.w700,
        letterSpacing: 0.8,
      ),
      titleLarge: GoogleFonts.orbitron(
        textStyle: base.textTheme.titleLarge,
        color: textPrimary,
        fontWeight: FontWeight.w700,
        letterSpacing: 0.8,
      ),
      titleMedium: GoogleFonts.orbitron(
        textStyle: base.textTheme.titleMedium,
        color: textPrimary,
        fontWeight: FontWeight.w700,
        letterSpacing: 0.7,
      ),
      titleSmall: GoogleFonts.orbitron(
        textStyle: base.textTheme.titleSmall,
        color: textPrimary,
        fontWeight: FontWeight.w600,
        letterSpacing: 0.6,
      ),
      bodyLarge: GoogleFonts.rajdhani(
        textStyle: base.textTheme.bodyLarge,
        color: textPrimary,
        fontWeight: FontWeight.w600,
        letterSpacing: 0.3,
      ),
      bodyMedium: GoogleFonts.rajdhani(
        textStyle: base.textTheme.bodyMedium,
        color: textPrimary,
        fontWeight: FontWeight.w600,
        letterSpacing: 0.25,
      ),
      bodySmall: GoogleFonts.rajdhani(
        textStyle: base.textTheme.bodySmall,
        color: textSecondary,
        fontWeight: FontWeight.w600,
        letterSpacing: 0.2,
      ),
      labelLarge: GoogleFonts.orbitron(
        textStyle: base.textTheme.labelLarge,
        color: textPrimary,
        fontWeight: FontWeight.w700,
        letterSpacing: 0.7,
      ),
      labelMedium: GoogleFonts.orbitron(
        textStyle: base.textTheme.labelMedium,
        color: textPrimary,
        fontWeight: FontWeight.w700,
        letterSpacing: 0.6,
      ),
      labelSmall: GoogleFonts.orbitron(
        textStyle: base.textTheme.labelSmall,
        color: textSecondary,
        fontWeight: FontWeight.w600,
        letterSpacing: 0.5,
      ),
    );

    final edgyShape = RoundedRectangleBorder(
      borderRadius: BorderRadius.zero,
      side: BorderSide(color: effectiveBorder, width: 2.2),
    );

    return base.copyWith(
      textTheme: textTheme,
      appBarTheme: AppBarTheme(
        backgroundColor: background,
        foregroundColor: textPrimary,
        elevation: 0,
        centerTitle: false,
        titleTextStyle: textTheme.titleLarge,
      ),
      cardTheme: CardThemeData(
        color: surface,
        elevation: isDark ? 18 : 8,
        margin: EdgeInsets.zero,
        shadowColor: isDark ? const Color(0xFF000000) : shadow,
        shape: edgyShape,
        surfaceTintColor: Colors.transparent,
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: surface,
        shape: edgyShape,
        shadowColor: isDark ? const Color(0xFF000000) : shadow,
        elevation: isDark ? 18 : 10,
      ),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: primary,
        contentTextStyle: textTheme.bodyMedium?.copyWith(color: onPrimary),
        shape: edgyShape,
        behavior: SnackBarBehavior.floating,
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: surface,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 14,
        ),
        labelStyle: textTheme.labelMedium?.copyWith(color: textSecondary),
        hintStyle: textTheme.bodyMedium?.copyWith(color: textSecondary),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.zero,
          borderSide: BorderSide(color: effectiveBorder, width: 2),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.zero,
          borderSide: BorderSide(color: effectiveBorder, width: 2),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.zero,
          borderSide: BorderSide(color: accent, width: 2.4),
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: primary,
          foregroundColor: onPrimary,
          elevation: 0,
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
          shape: edgyShape,
          textStyle: textTheme.labelLarge,
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: textPrimary,
          side: BorderSide(color: accent, width: isDark ? 2.2 : 2),
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
          shape: edgyShape,
          textStyle: textTheme.labelLarge,
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: accent,
          textStyle: textTheme.labelMedium,
          shape: const RoundedRectangleBorder(borderRadius: BorderRadius.zero),
        ),
      ),
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        backgroundColor: primary,
        foregroundColor: onPrimary,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.zero,
          side: BorderSide(color: effectiveBorder, width: 2.2),
        ),
      ),
      iconTheme: IconThemeData(color: textPrimary),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: surfaceMuted,
        height: 74,
        shadowColor: shadow,
        labelTextStyle: WidgetStatePropertyAll(
          textTheme.labelSmall?.copyWith(fontSize: 10),
        ),
        iconTheme: WidgetStateProperty.resolveWith(
          (states) => IconThemeData(
            color: states.contains(WidgetState.selected) ? accent : textSecondary,
          ),
        ),
        indicatorColor: isDark ? accent.withValues(alpha: 0.18) : primary,
      ),
      popupMenuTheme: PopupMenuThemeData(
        color: surface,
        shape: edgyShape,
        textStyle: textTheme.bodyMedium,
        shadowColor: isDark ? const Color(0xFF000000) : shadow,
      ),
      segmentedButtonTheme: SegmentedButtonThemeData(
        style: ButtonStyle(
          padding: const WidgetStatePropertyAll(
            EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          ),
          side: WidgetStatePropertyAll(
            BorderSide(color: effectiveBorder, width: 2),
          ),
          shape: const WidgetStatePropertyAll(
            RoundedRectangleBorder(borderRadius: BorderRadius.zero),
          ),
          foregroundColor: WidgetStateProperty.resolveWith(
            (states) =>
                states.contains(WidgetState.selected) ? onPrimary : textPrimary,
          ),
          backgroundColor: WidgetStateProperty.resolveWith(
            (states) => states.contains(WidgetState.selected)
                ? primary
                : surface,
          ),
          textStyle: WidgetStatePropertyAll(textTheme.labelMedium),
        ),
      ),
      switchTheme: SwitchThemeData(
        thumbColor: WidgetStateProperty.resolveWith(
          (states) => states.contains(WidgetState.selected) ? accentAlt : surface,
        ),
        trackColor: WidgetStateProperty.resolveWith(
          (states) => states.contains(WidgetState.selected) ? primary : surfaceMuted,
        ),
        trackOutlineColor: WidgetStatePropertyAll(effectiveBorder),
      ),
      progressIndicatorTheme: ProgressIndicatorThemeData(
        color: accent,
      ),
      listTileTheme: const ListTileThemeData(
        contentPadding: EdgeInsets.zero,
      ),
    );
  }
}
