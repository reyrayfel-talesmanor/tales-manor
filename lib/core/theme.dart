import 'package:flutter/material.dart';

/// ROYAL GOTHIC NEON — TALES MANOR

class ManorColors {
  // Background
  static const Color ink = Color(0xFF0A0710);
  static const Color charcoal = Color(0xFF15101D);
  static const Color charcoalLight = Color(0xFF21172B);
  static const Color burgundy = Color(0xFF4A142F);
  static const Color burgundyDeep = Color(0xFF2B0C20);

  // Neon royal palette
  static const Color gold = Color(0xFFFFD700);
  static const Color goldSoft = Color(0xFFFFE89A);
  static const Color purple = Color(0xFFA855F7);
  static const Color purpleDeep = Color(0xFF542080);
  static const Color pink = Color(0xFFFF4FA3);
  static const Color pinkDeep = Color(0xFF9D285F);

  // Glow accents
  static const Color goldGlow = Color(0x66FFD700);
  static const Color purpleGlow = Color(0x66A855F7);
  static const Color pinkGlow = Color(0x66FF4FA3);

  // Text
  static const Color ivory = Color(0xFFFFF5E8);
  static const Color softWhite = Color(0xFFE4D9EA);
  static const Color muted = Color(0xFFA99AAF);
  static const Color line = Color(0xFF382541);

  /// Cover colors
  static const List<List<Color>> covers = [
    [Color(0xFF3A0F2A), Color(0xFF120A16)],
    [Color(0xFF25183D), Color(0xFF0B1111)],
    [Color(0xFF542080), Color(0xFF0E0B14)],
    [Color(0xFF665015), Color(0xFF120E08)],
    [Color(0xFF302044), Color(0xFF0A0D14)],
    [Color(0xFF651A45), Color(0xFF120909)],
  ];
}

class ManorTheme {
  static ThemeData dark() {
    const scheme = ColorScheme.dark(
      primary: ManorColors.gold,
      onPrimary: ManorColors.ink,
      secondary: ManorColors.purple,
      onSecondary: ManorColors.ivory,
      tertiary: ManorColors.pink,
      surface: ManorColors.charcoal,
      onSurface: ManorColors.ivory,
      error: Color(0xFFCF6679),
    );

    final base = ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      colorScheme: scheme,
      scaffoldBackgroundColor: ManorColors.ink,
      fontFamily: 'EBGaramond',
      splashFactory: InkSparkle.splashFactory,
    );

    return base.copyWith(
      appBarTheme: const AppBarTheme(
        backgroundColor: ManorColors.ink,
        foregroundColor: ManorColors.ivory,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        titleTextStyle: TextStyle(
          fontFamily: 'Cormorant',
          fontSize: 24,
          fontWeight: FontWeight.w600,
          letterSpacing: 1.2,
          color: ManorColors.goldSoft,
        ),
      ),
      textTheme: base.textTheme.apply(
        bodyColor: ManorColors.softWhite,
        displayColor: ManorColors.ivory,
      ),
      dividerTheme: const DividerThemeData(
        color: ManorColors.line,
        thickness: 1,
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: ManorColors.charcoal,
        hintStyle: const TextStyle(color: ManorColors.muted),
        prefixIconColor: ManorColors.purple,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 14,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: ManorColors.line),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: ManorColors.line),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(
            color: ManorColors.pink,
            width: 1.5,
          ),
        ),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: ManorColors.charcoal,
        indicatorColor: ManorColors.purple.withOpacity(0.28),
        height: 68,
        labelTextStyle: WidgetStateProperty.resolveWith((states) {
          final selected = states.contains(WidgetState.selected);
          return TextStyle(
            fontFamily: 'EBGaramond',
            fontSize: 12,
            letterSpacing: 0.4,
            color: selected
                ? ManorColors.goldSoft
                : ManorColors.muted,
          );
        }),
        iconTheme: WidgetStateProperty.resolveWith((states) {
          final selected = states.contains(WidgetState.selected);
          return IconThemeData(
            color: selected
                ? ManorColors.gold
                : ManorColors.muted,
            size: 24,
          );
        }),
      ),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: ManorColors.charcoalLight,
        contentTextStyle: const TextStyle(
          color: ManorColors.ivory,
          fontFamily: 'EBGaramond',
        ),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: const BorderSide(color: ManorColors.purpleDeep),
        ),
      ),
    );
  }

  static TextStyle display({
    double size = 28,
    Color color = ManorColors.ivory,
    FontWeight weight = FontWeight.w600,
  }) {
    return TextStyle(
      fontFamily: 'Cormorant',
      fontSize: size,
      fontWeight: weight,
      color: color,
      height: 1.15,
      letterSpacing: 0.4,
    );
  }

  static TextStyle body({
    double size = 16,
    Color color = ManorColors.softWhite,
    double height = 1.6,
  }) {
    return TextStyle(
      fontFamily: 'EBGaramond',
      fontSize: size,
      color: color,
      height: height,
    );
  }
}
