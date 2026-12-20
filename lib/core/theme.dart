import 'package:flutter/material.dart';

/// Palet & tipografi TALES MANOR — Dark Gothic Story Library.
class ManorColors {
  static const Color ink = Color(0xFF0A0908); // hitam pekat
  static const Color charcoal = Color(0xFF151312); // charcoal
  static const Color charcoalLight = Color(0xFF1E1B19);
  static const Color burgundy = Color(0xFF4A1420); // secondary dark burgundy
  static const Color burgundyDeep = Color(0xFF2B0C13);
  static const Color gold = Color(0xFFC9A45C); // accent antique gold
  static const Color goldSoft = Color(0xFFE0C48A);
  static const Color ivory = Color(0xFFF1E9D8); // text ivory
  static const Color softWhite = Color(0xFFD8D2C6);
  static const Color muted = Color(0xFF8E877C);
  static const Color line = Color(0xFF2A2522);

  /// Aksen sampul per cerita (tetap dalam keluarga gothic).
  static const List<List<Color>> covers = [
    [Color(0xFF3A0F1A), Color(0xFF120A0C)],
    [Color(0xFF1B2A2A), Color(0xFF0B1111)],
    [Color(0xFF2A1F3A), Color(0xFF0E0B14)],
    [Color(0xFF3A2A12), Color(0xFF120E08)],
    [Color(0xFF1A2438), Color(0xFF0A0D14)],
    [Color(0xFF3A1A1A), Color(0xFF120909)],
  ];
}

class ManorTheme {
  static ThemeData dark() {
    const scheme = ColorScheme.dark(
      primary: ManorColors.gold,
      onPrimary: ManorColors.ink,
      secondary: ManorColors.burgundy,
      onSecondary: ManorColors.ivory,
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
          color: ManorColors.ivory,
        ),
      ),
      textTheme: base.textTheme.apply(
        bodyColor: ManorColors.softWhite,
        displayColor: ManorColors.ivory,
      ),
      dividerTheme: const DividerThemeData(color: ManorColors.line, thickness: 1),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: ManorColors.charcoal,
        hintStyle: const TextStyle(color: ManorColors.muted),
        prefixIconColor: ManorColors.muted,
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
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
          borderSide: const BorderSide(color: ManorColors.gold, width: 1.2),
        ),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: ManorColors.charcoal,
        indicatorColor: ManorColors.burgundy.withOpacity(0.55),
        height: 68,
        labelTextStyle: WidgetStateProperty.resolveWith((states) {
          final selected = states.contains(WidgetState.selected);
          return TextStyle(
            fontFamily: 'EBGaramond',
            fontSize: 12,
            letterSpacing: 0.4,
            color: selected ? ManorColors.goldSoft : ManorColors.muted,
          );
        }),
        iconTheme: WidgetStateProperty.resolveWith((states) {
          final selected = states.contains(WidgetState.selected);
          return IconThemeData(
            color: selected ? ManorColors.gold : ManorColors.muted,
            size: 24,
          );
        }),
      ),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: ManorColors.charcoalLight,
        contentTextStyle: const TextStyle(color: ManorColors.ivory, fontFamily: 'EBGaramond'),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    );
  }

  static TextStyle display({double size = 28, Color color = ManorColors.ivory, FontWeight weight = FontWeight.w600}) {
    return TextStyle(
      fontFamily: 'Cormorant',
      fontSize: size,
      fontWeight: weight,
      color: color,
      height: 1.15,
      letterSpacing: 0.4,
    );
  }

  static TextStyle body({double size = 16, Color color = ManorColors.softWhite, double height = 1.6}) {
    return TextStyle(
      fontFamily: 'EBGaramond',
      fontSize: size,
      color: color,
      height: height,
    );
  }
}
