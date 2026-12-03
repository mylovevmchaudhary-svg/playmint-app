import 'package:flutter/material.dart';

/// Design tokens for PlayMint's Emerald Fintech + Neon Arcade aesthetic.
class AppColors {
  const AppColors._();

  // Brand accents
  static const Color mintPrimary = Color(0xFF00E5A3);
  static const Color mintDark = Color(0xFF047857);
  static const Color coinGold = Color(0xFFFFC83D);
  static const Color coinAmber = Color(0xFF92400E);
  static const Color electricViolet = Color(0xFF7C5CFF);
  static const Color coralDanger = Color(0xFFFF5C7C);
  static const Color dangerDark = Color(0xFFBE123C);
  static const Color skyAccent = Color(0xFF38BDF8);
  static const Color skyDark = Color(0xFF0369A1);

  // Dark surfaces
  static const Color darkBg = Color(0xFF090D18);
  static const Color darkSurface = Color(0xFF12192B);
  static const Color darkElevated = Color(0xFF1A233B);
  static const Color darkStroke = Color(0xFF283454);
  static const Color darkTextPrimary = Color(0xFFF8FAFC);
  static const Color darkTextSecondary = Color(0xFFB4C1DB);
  static const Color darkTextMuted = Color(0xFF8C99B8);

  // Light surfaces
  static const Color lightBg = Color(0xFFF3F6FC);
  static const Color lightSurface = Color(0xFFFFFFFF);
  static const Color lightElevated = Color(0xFFEAF0FA);
  static const Color lightStroke = Color(0xFFD5DFEF);
  static const Color lightTextPrimary = Color(0xFF0F172A);
  static const Color lightTextSecondary = Color(0xFF334155);
  static const Color lightTextMuted = Color(0xFF475569);

  static const LinearGradient heroGradient = LinearGradient(
    colors: <Color>[Color(0xFF065F46), Color(0xFF1E3A8A)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient goldGradient = LinearGradient(
    colors: <Color>[Color(0xFFFFC83D), Color(0xFFFF9F1C)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient violetGradient = LinearGradient(
    colors: <Color>[Color(0xFF5B21B6), Color(0xFF9D174D)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );
}

/// Adaptive color helpers resolved from the current theme brightness with WCAG contrast.
class PlayMintPalette {
  const PlayMintPalette({
    required this.isDark,
    required this.background,
    required this.surface,
    required this.elevated,
    required this.stroke,
    required this.textPrimary,
    required this.textSecondary,
    required this.textMuted,
    required this.mintText,
    required this.goldText,
    required this.dangerText,
    required this.skyText,
    required this.violetText,
  });

  final bool isDark;
  final Color background;
  final Color surface;
  final Color elevated;
  final Color stroke;
  final Color textPrimary;
  final Color textSecondary;
  final Color textMuted;
  final Color mintText;
  final Color goldText;
  final Color dangerText;
  final Color skyText;
  final Color violetText;

  static const PlayMintPalette dark = PlayMintPalette(
    isDark: true,
    background: AppColors.darkBg,
    surface: AppColors.darkSurface,
    elevated: AppColors.darkElevated,
    stroke: AppColors.darkStroke,
    textPrimary: AppColors.darkTextPrimary,
    textSecondary: AppColors.darkTextSecondary,
    textMuted: AppColors.darkTextMuted,
    mintText: AppColors.mintPrimary,
    goldText: AppColors.coinGold,
    dangerText: AppColors.coralDanger,
    skyText: AppColors.skyAccent,
    violetText: Color(0xFFA78BFA),
  );

  static const PlayMintPalette light = PlayMintPalette(
    isDark: false,
    background: AppColors.lightBg,
    surface: AppColors.lightSurface,
    elevated: AppColors.lightElevated,
    stroke: AppColors.lightStroke,
    textPrimary: AppColors.lightTextPrimary,
    textSecondary: AppColors.lightTextSecondary,
    textMuted: AppColors.lightTextMuted,
    mintText: AppColors.mintDark,
    goldText: AppColors.coinAmber,
    dangerText: AppColors.dangerDark,
    skyText: AppColors.skyDark,
    violetText: Color(0xFF5B21B6),
  );
}

extension PlayMintContextX on BuildContext {
  PlayMintPalette get pm => Theme.of(this).brightness == Brightness.dark
      ? PlayMintPalette.dark
      : PlayMintPalette.light;
}

/// Builds Material 3 Dark and Light themes for PlayMint.
class PlayMintTheme {
  const PlayMintTheme._();

  static ThemeData buildDarkTheme() {
    const colorScheme = ColorScheme.dark(
      primary: AppColors.mintPrimary,
      onPrimary: Color(0xFF042219),
      secondary: AppColors.coinGold,
      onSecondary: Color(0xFF281900),
      tertiary: AppColors.electricViolet,
      onTertiary: Colors.white,
      error: AppColors.coralDanger,
      onError: Color(0xFF2A030B),
      surface: AppColors.darkSurface,
      onSurface: AppColors.darkTextPrimary,
      surfaceContainerHighest: AppColors.darkElevated,
      outline: AppColors.darkStroke,
    );

    return _baseTheme(
      brightness: Brightness.dark,
      colorScheme: colorScheme,
      palette: PlayMintPalette.dark,
    );
  }

  static ThemeData buildLightTheme() {
    const colorScheme = ColorScheme.light(
      primary: AppColors.mintDark,
      onPrimary: Colors.white,
      secondary: AppColors.coinAmber,
      onSecondary: Colors.white,
      tertiary: Color(0xFF5B21B6),
      onTertiary: Colors.white,
      error: AppColors.dangerDark,
      onError: Colors.white,
      surface: AppColors.lightSurface,
      onSurface: AppColors.lightTextPrimary,
      surfaceContainerHighest: AppColors.lightElevated,
      outline: AppColors.lightStroke,
    );

    return _baseTheme(
      brightness: Brightness.light,
      colorScheme: colorScheme,
      palette: PlayMintPalette.light,
    );
  }

  static ThemeData _baseTheme({
    required Brightness brightness,
    required ColorScheme colorScheme,
    required PlayMintPalette palette,
  }) {
    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: palette.background,
      appBarTheme: AppBarTheme(
        backgroundColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        titleTextStyle: TextStyle(
          color: palette.textPrimary,
          fontSize: 21,
          fontWeight: FontWeight.w800,
          letterSpacing: -0.4,
        ),
        iconTheme: IconThemeData(color: palette.textPrimary),
      ),
      cardTheme: CardThemeData(
        color: palette.surface,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(22),
          side: BorderSide(color: palette.stroke, width: 1),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: palette.elevated,
        hintStyle: TextStyle(color: palette.textMuted),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 14,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(color: palette.stroke),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(color: palette.stroke),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(color: colorScheme.primary, width: 1.6),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          textStyle: const TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: palette.isDark
            ? AppColors.darkElevated
            : AppColors.lightTextPrimary,
        contentTextStyle: const TextStyle(
          color: Colors.white,
          fontWeight: FontWeight.w600,
        ),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
        ),
        behavior: SnackBarBehavior.floating,
      ),
      textTheme: TextTheme(
        headlineMedium: TextStyle(
          fontSize: 25,
          fontWeight: FontWeight.w800,
          color: palette.textPrimary,
          letterSpacing: -0.6,
        ),
        titleLarge: TextStyle(
          fontSize: 19,
          fontWeight: FontWeight.w700,
          color: palette.textPrimary,
          letterSpacing: -0.2,
        ),
        titleMedium: TextStyle(
          fontSize: 16,
          fontWeight: FontWeight.w700,
          color: palette.textPrimary,
        ),
        bodyMedium: TextStyle(
          fontSize: 14,
          color: palette.textSecondary,
          height: 1.4,
        ),
        labelMedium: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w600,
          color: palette.textSecondary,
        ),
      ),
    );
  }
}
