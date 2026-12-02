import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// Specification for an app theme definition backed by Material 3 ColorScheme tokens.
class ThemeDefinition {
  final String name;
  final Color background;
  final Color surface;
  final Color accent;
  final Color textPrimary;
  final Color textSecondary;
  final Brightness brightness;
  final ColorScheme colorScheme;

  const ThemeDefinition({
    required this.name,
    required this.background,
    required this.surface,
    required this.accent,
    required this.textPrimary,
    required this.textSecondary,
    required this.brightness,
    required this.colorScheme,
  });
}

/// 5 Material 3 token themes inspired by Interceptor-app, with Light & Dark pairs.
class AppThemes {
  AppThemes._();

  // 1. Default (Canonical M3 Baseline)
  static const defaultDark = ThemeDefinition(
    name: 'Default',
    background: Color(0xFF141218),
    surface: Color(0xFF211F26),
    accent: Color(0xFFD0BCFF),
    textPrimary: Color(0xFFE6E1E5),
    textSecondary: Color(0xFFCAC4D0),
    brightness: Brightness.dark,
    colorScheme: ColorScheme(
      brightness: Brightness.dark,
      primary: Color(0xFFD0BCFF),
      onPrimary: Color(0xFF381E72),
      primaryContainer: Color(0xFF4F378B),
      onPrimaryContainer: Color(0xFFEADDFF),
      secondary: Color(0xFFCCC2DC),
      onSecondary: Color(0xFF332D41),
      secondaryContainer: Color(0xFF4A4458),
      onSecondaryContainer: Color(0xFFE8DEF8),
      tertiary: Color(0xFFEFB8C8),
      onTertiary: Color(0xFF492532),
      tertiaryContainer: Color(0xFF633B48),
      onTertiaryContainer: Color(0xFFFFD8E4),
      error: Color(0xFFF2B8B5),
      onError: Color(0xFF601410),
      errorContainer: Color(0xFF8C1D18),
      onErrorContainer: Color(0xFFF9DEDC),
      surface: Color(0xFF141218),
      onSurface: Color(0xFFE6E1E5),
      onSurfaceVariant: Color(0xFFCAC4D0),
      surfaceDim: Color(0xFF141218),
      surfaceBright: Color(0xFF3B383E),
      surfaceContainerLowest: Color(0xFF0F0D13),
      surfaceContainerLow: Color(0xFF1D1B20),
      surfaceContainer: Color(0xFF211F26),
      surfaceContainerHigh: Color(0xFF2B2930),
      surfaceContainerHighest: Color(0xFF36343B),
      outline: Color(0xFF938F99),
      outlineVariant: Color(0xFF49454F),
      shadow: Colors.black,
      scrim: Colors.black,
      inverseSurface: Color(0xFFE6E1E5),
      onInverseSurface: Color(0xFF313033),
      inversePrimary: Color(0xFF6750A4),
    ),
  );

  static const defaultLight = ThemeDefinition(
    name: 'Default',
    background: Color(0xFFFEF7FF),
    surface: Color(0xFFF3EDF7),
    accent: Color(0xFF6750A4),
    textPrimary: Color(0xFF1D1B20),
    textSecondary: Color(0xFF49454F),
    brightness: Brightness.light,
    colorScheme: ColorScheme(
      brightness: Brightness.light,
      primary: Color(0xFF6750A4),
      onPrimary: Color(0xFFFFFFFF),
      primaryContainer: Color(0xFFEADDFF),
      onPrimaryContainer: Color(0xFF21005D),
      secondary: Color(0xFF625B71),
      onSecondary: Color(0xFFFFFFFF),
      secondaryContainer: Color(0xFFE8DEF8),
      onSecondaryContainer: Color(0xFF1D192B),
      tertiary: Color(0xFF7D5260),
      onTertiary: Color(0xFFFFFFFF),
      tertiaryContainer: Color(0xFFFFD8E4),
      onTertiaryContainer: Color(0xFF31111D),
      error: Color(0xFFB3261E),
      onError: Color(0xFFFFFFFF),
      errorContainer: Color(0xFFF9DEDC),
      onErrorContainer: Color(0xFF410E0B),
      surface: Color(0xFFFEF7FF),
      onSurface: Color(0xFF1D1B20),
      onSurfaceVariant: Color(0xFF49454F),
      surfaceDim: Color(0xFFDED8E1),
      surfaceBright: Color(0xFFFEF7FF),
      surfaceContainerLowest: Color(0xFFFFFFFF),
      surfaceContainerLow: Color(0xFFF7F2FA),
      surfaceContainer: Color(0xFFF3EDF7),
      surfaceContainerHigh: Color(0xFFECE6F0),
      surfaceContainerHighest: Color(0xFFE6E0E9),
      outline: Color(0xFF79747E),
      outlineVariant: Color(0xFFCAC4D0),
      shadow: Colors.black,
      scrim: Colors.black,
      inverseSurface: Color(0xFF313033),
      onInverseSurface: Color(0xFFF4EFF4),
      inversePrimary: Color(0xFFD0BCFF),
    ),
  );

  // 2. Emerald Forest
  static const emeraldForestDark = ThemeDefinition(
    name: 'Emerald Forest',
    background: Color(0xFF09160F),
    surface: Color(0xFF162A1F),
    accent: Color(0xFF66DBA4),
    textPrimary: Color(0xFFE0EBE3),
    textSecondary: Color(0xFFBFC9C1),
    brightness: Brightness.dark,
    colorScheme: ColorScheme(
      brightness: Brightness.dark,
      primary: Color(0xFF66DBA4),
      onPrimary: Color(0xFF003822),
      primaryContainer: Color(0xFF005234),
      onPrimaryContainer: Color(0xFF84F8BF),
      secondary: Color(0xFFB3CCBB),
      onSecondary: Color(0xFF1F3529),
      secondaryContainer: Color(0xFF354C3E),
      onSecondaryContainer: Color(0xFFCFE8D7),
      tertiary: Color(0xFFA4CDDE),
      onTertiary: Color(0xFF063543),
      tertiaryContainer: Color(0xFF234C5A),
      onTertiaryContainer: Color(0xFFC0E9FA),
      error: Color(0xFFFFB4AB),
      onError: Color(0xFF690005),
      errorContainer: Color(0xFF93000A),
      onErrorContainer: Color(0xFFFFDAD6),
      surface: Color(0xFF09160F),
      onSurface: Color(0xFFE0EBE3),
      onSurfaceVariant: Color(0xFFBFC9C1),
      surfaceDim: Color(0xFF09160F),
      surfaceBright: Color(0xFF334338),
      surfaceContainerLowest: Color(0xFF050E09),
      surfaceContainerLow: Color(0xFF102017),
      surfaceContainer: Color(0xFF162A1F),
      surfaceContainerHigh: Color(0xFF1E3527),
      surfaceContainerHighest: Color(0xFF284132),
      outline: Color(0xFF8A938C),
      outlineVariant: Color(0xFF404943),
      shadow: Colors.black,
      scrim: Colors.black,
      inverseSurface: Color(0xFFE0EBE3),
      onInverseSurface: Color(0xFF2B332D),
      inversePrimary: Color(0xFF006C45),
    ),
  );

  static const emeraldForestLight = ThemeDefinition(
    name: 'Emerald Forest',
    background: Color(0xFFF4FAF5),
    surface: Color(0xFFE4EFE7),
    accent: Color(0xFF006C45),
    textPrimary: Color(0xFF161D18),
    textSecondary: Color(0xFF404943),
    brightness: Brightness.light,
    colorScheme: ColorScheme(
      brightness: Brightness.light,
      primary: Color(0xFF006C45),
      onPrimary: Color(0xFFFFFFFF),
      primaryContainer: Color(0xFF84F8BF),
      onPrimaryContainer: Color(0xFF002113),
      secondary: Color(0xFF4C6354),
      onSecondary: Color(0xFFFFFFFF),
      secondaryContainer: Color(0xFFCFE8D7),
      onSecondaryContainer: Color(0xFF092014),
      tertiary: Color(0xFF3C6473),
      onTertiary: Color(0xFFFFFFFF),
      tertiaryContainer: Color(0xFFC0E9FA),
      onTertiaryContainer: Color(0xFF001F29),
      error: Color(0xFFBA1A1A),
      onError: Color(0xFFFFFFFF),
      errorContainer: Color(0xFFFFDAD6),
      onErrorContainer: Color(0xFF410002),
      surface: Color(0xFFF4FAF5),
      onSurface: Color(0xFF161D18),
      onSurfaceVariant: Color(0xFF404943),
      surfaceDim: Color(0xFFD5E1D9),
      surfaceBright: Color(0xFFF4FAF5),
      surfaceContainerLowest: Color(0xFFFFFFFF),
      surfaceContainerLow: Color(0xFFECF5EE),
      surfaceContainer: Color(0xFFE4EFE7),
      surfaceContainerHigh: Color(0xFFDDE8E0),
      surfaceContainerHighest: Color(0xFFD5E1D9),
      outline: Color(0xFF707972),
      outlineVariant: Color(0xFFBFC9C1),
      shadow: Colors.black,
      scrim: Colors.black,
      inverseSurface: Color(0xFF2B332D),
      onInverseSurface: Color(0xFFECF3EC),
      inversePrimary: Color(0xFF66DBA4),
    ),
  );

  // 3. Crimson Bloom
  static const crimsonBloomDark = ThemeDefinition(
    name: 'Crimson Bloom',
    background: Color(0xFF1A0812),
    surface: Color(0xFF2D1220),
    accent: Color(0xFFFFB1C8),
    textPrimary: Color(0xFFFCE9EE),
    textSecondary: Color(0xFFD5C1C6),
    brightness: Brightness.dark,
    colorScheme: ColorScheme(
      brightness: Brightness.dark,
      primary: Color(0xFFFFB1C8),
      onPrimary: Color(0xFF5E1133),
      primaryContainer: Color(0xFF7B2949),
      onPrimaryContainer: Color(0xFFFFD9E2),
      secondary: Color(0xFFE5BDC6),
      onSecondary: Color(0xFF432931),
      secondaryContainer: Color(0xFF5C3F47),
      onSecondaryContainer: Color(0xFFFFD9E2),
      tertiary: Color(0xFFF4B79E),
      onTertiary: Color(0xFF4B2717),
      tertiaryContainer: Color(0xFF653D2B),
      onTertiaryContainer: Color(0xFFFFDBCE),
      error: Color(0xFFFFB4AB),
      onError: Color(0xFF690005),
      errorContainer: Color(0xFF93000A),
      onErrorContainer: Color(0xFFFFDAD6),
      surface: Color(0xFF1A0812),
      onSurface: Color(0xFFFCE9EE),
      onSurfaceVariant: Color(0xFFD5C1C6),
      surfaceDim: Color(0xFF1A0812),
      surfaceBright: Color(0xFF431D2E),
      surfaceContainerLowest: Color(0xFF12030B),
      surfaceContainerLow: Color(0xFF230D19),
      surfaceContainer: Color(0xFF2D1220),
      surfaceContainerHigh: Color(0xFF381829),
      surfaceContainerHighest: Color(0xFF451F33),
      outline: Color(0xFF9E8C91),
      outlineVariant: Color(0xFF524347),
      shadow: Colors.black,
      scrim: Colors.black,
      inverseSurface: Color(0xFFFCE9EE),
      onInverseSurface: Color(0xFF38292D),
      inversePrimary: Color(0xFF984061),
    ),
  );

  static const crimsonBloomLight = ThemeDefinition(
    name: 'Crimson Bloom',
    background: Color(0xFFFFF8F8),
    surface: Color(0xFFF9E8EC),
    accent: Color(0xFF984061),
    textPrimary: Color(0xFF22191C),
    textSecondary: Color(0xFF524347),
    brightness: Brightness.light,
    colorScheme: ColorScheme(
      brightness: Brightness.light,
      primary: Color(0xFF984061),
      onPrimary: Color(0xFFFFFFFF),
      primaryContainer: Color(0xFFFFD9E2),
      onPrimaryContainer: Color(0xFF3E001D),
      secondary: Color(0xFF74565F),
      onSecondary: Color(0xFFFFFFFF),
      secondaryContainer: Color(0xFFFFD9E2),
      onSecondaryContainer: Color(0xFF2B151C),
      tertiary: Color(0xFF805642),
      onTertiary: Color(0xFFFFFFFF),
      tertiaryContainer: Color(0xFFFFDBCE),
      onTertiaryContainer: Color(0xFF321406),
      error: Color(0xFFBA1A1A),
      onError: Color(0xFFFFFFFF),
      errorContainer: Color(0xFFFFDAD6),
      onErrorContainer: Color(0xFF410002),
      surface: Color(0xFFFFF8F8),
      onSurface: Color(0xFF22191C),
      onSurfaceVariant: Color(0xFF524347),
      surfaceDim: Color(0xFFEED9DF),
      surfaceBright: Color(0xFFFFF8F8),
      surfaceContainerLowest: Color(0xFFFFFFFF),
      surfaceContainerLow: Color(0xFFFDF0F2),
      surfaceContainer: Color(0xFFF9E8EC),
      surfaceContainerHigh: Color(0xFFF4E0E5),
      surfaceContainerHighest: Color(0xFFEED9DF),
      outline: Color(0xFF847377),
      outlineVariant: Color(0xFFD5C1C6),
      shadow: Colors.black,
      scrim: Colors.black,
      inverseSurface: Color(0xFF38292D),
      onInverseSurface: Color(0xFFFAEEF1),
      inversePrimary: Color(0xFFFFB1C8),
    ),
  );

  // 4. Solar Amber
  static const solarAmberDark = ThemeDefinition(
    name: 'Solar Amber',
    background: Color(0xFF161208),
    surface: Color(0xFF282213),
    accent: Color(0xFFE7C349),
    textPrimary: Color(0xFFEBE6D9),
    textSecondary: Color(0xFFCBC6B4),
    brightness: Brightness.dark,
    colorScheme: ColorScheme(
      brightness: Brightness.dark,
      primary: Color(0xFFE7C349),
      onPrimary: Color(0xFF3C2F00),
      primaryContainer: Color(0xFF574500),
      onPrimaryContainer: Color(0xFFFFE171),
      secondary: Color(0xFFD2C6A1),
      onSecondary: Color(0xFF373016),
      secondaryContainer: Color(0xFF4E462A),
      onSecondaryContainer: Color(0xFFEFE2BC),
      tertiary: Color(0xFFA9D0B4),
      onTertiary: Color(0xFF143724),
      tertiaryContainer: Color(0xFF2C4E39),
      onTertiaryContainer: Color(0xFFC5ECCF),
      error: Color(0xFFFFB4AB),
      onError: Color(0xFF690005),
      errorContainer: Color(0xFF93000A),
      onErrorContainer: Color(0xFFFFDAD6),
      surface: Color(0xFF161208),
      onSurface: Color(0xFFEBE6D9),
      onSurfaceVariant: Color(0xFFCBC6B4),
      surfaceDim: Color(0xFF161208),
      surfaceBright: Color(0xFF3F3725),
      surfaceContainerLowest: Color(0xFF0F0C04),
      surfaceContainerLow: Color(0xFF1F1A0D),
      surfaceContainer: Color(0xFF282213),
      surfaceContainerHigh: Color(0xFF332C1B),
      surfaceContainerHighest: Color(0xFF3F3725),
      outline: Color(0xFF959080),
      outlineVariant: Color(0xFF4A4639),
      shadow: Colors.black,
      scrim: Colors.black,
      inverseSurface: Color(0xFFEBE6D9),
      onInverseSurface: Color(0xFF333027),
      inversePrimary: Color(0xFF715C00),
    ),
  );

  static const solarAmberLight = ThemeDefinition(
    name: 'Solar Amber',
    background: Color(0xFFFFFDF6),
    surface: Color(0xFFF4F0E4),
    accent: Color(0xFF715C00),
    textPrimary: Color(0xFF1E1C15),
    textSecondary: Color(0xFF4A4639),
    brightness: Brightness.light,
    colorScheme: ColorScheme(
      brightness: Brightness.light,
      primary: Color(0xFF715C00),
      onPrimary: Color(0xFFFFFFFF),
      primaryContainer: Color(0xFFFFE171),
      onPrimaryContainer: Color(0xFF221B00),
      secondary: Color(0xFF665E40),
      onSecondary: Color(0xFFFFFFFF),
      secondaryContainer: Color(0xFFEFE2BC),
      onSecondaryContainer: Color(0xFF211B04),
      tertiary: Color(0xFF436650),
      onTertiary: Color(0xFFFFFFFF),
      tertiaryContainer: Color(0xFFC5ECCF),
      onTertiaryContainer: Color(0xFF002110),
      error: Color(0xFFBA1A1A),
      onError: Color(0xFFFFFFFF),
      errorContainer: Color(0xFFFFDAD6),
      onErrorContainer: Color(0xFF410002),
      surface: Color(0xFFFFFDF6),
      onSurface: Color(0xFF1E1C15),
      onSurfaceVariant: Color(0xFF4A4639),
      surfaceDim: Color(0xFFE9E4D9),
      surfaceBright: Color(0xFFFFFDF6),
      surfaceContainerLowest: Color(0xFFFFFFFF),
      surfaceContainerLow: Color(0xFFFAF6EB),
      surfaceContainer: Color(0xFFF4F0E4),
      surfaceContainerHigh: Color(0xFFEFEADF),
      surfaceContainerHighest: Color(0xFFE9E4D9),
      outline: Color(0xFF7B7768),
      outlineVariant: Color(0xFFCBC6B4),
      shadow: Colors.black,
      scrim: Colors.black,
      inverseSurface: Color(0xFF333027),
      onInverseSurface: Color(0xFFF7F2E6),
      inversePrimary: Color(0xFFE7C349),
    ),
  );

  // 5. Electric Cobalt
  static const electricCobaltDark = ThemeDefinition(
    name: 'Electric Cobalt',
    background: Color(0xFF070E18),
    surface: Color(0xFF122035),
    accent: Color(0xFF82CFFF),
    textPrimary: Color(0xFFDEE4EB),
    textSecondary: Color(0xFFC0C8CF),
    brightness: Brightness.dark,
    colorScheme: ColorScheme(
      brightness: Brightness.dark,
      primary: Color(0xFF82CFFF),
      onPrimary: Color(0xFF00344F),
      primaryContainer: Color(0xFF004C71),
      onPrimaryContainer: Color(0xFFC8E6FF),
      secondary: Color(0xFFB6C9D8),
      onSecondary: Color(0xFF20333E),
      secondaryContainer: Color(0xFF374955),
      onSecondaryContainer: Color(0xFFD1E5F4),
      tertiary: Color(0xFFCEBEE3),
      onTertiary: Color(0xFF352B46),
      tertiaryContainer: Color(0xFF4C415E),
      onTertiaryContainer: Color(0xFFEADDFE),
      error: Color(0xFFFFB4AB),
      onError: Color(0xFF690005),
      errorContainer: Color(0xFF93000A),
      onErrorContainer: Color(0xFFFFDAD6),
      surface: Color(0xFF070E18),
      onSurface: Color(0xFFDEE4EB),
      onSurfaceVariant: Color(0xFFC0C8CF),
      surfaceDim: Color(0xFF070E18),
      surfaceBright: Color(0xFF2B3A4F),
      surfaceContainerLowest: Color(0xFF03070E),
      surfaceContainerLow: Color(0xFF0C1625),
      surfaceContainer: Color(0xFF122035),
      surfaceContainerHigh: Color(0xFF192B44),
      surfaceContainerHighest: Color(0xFF223755),
      outline: Color(0xFF8A9299),
      outlineVariant: Color(0xFF40484F),
      shadow: Colors.black,
      scrim: Colors.black,
      inverseSurface: Color(0xFFDEE4EB),
      onInverseSurface: Color(0xFF28313A),
      inversePrimary: Color(0xFF006594),
    ),
  );

  static const electricCobaltLight = ThemeDefinition(
    name: 'Electric Cobalt',
    background: Color(0xFFF6FAFE),
    surface: Color(0xFFE5EEF4),
    accent: Color(0xFF006594),
    textPrimary: Color(0xFF161D22),
    textSecondary: Color(0xFF40484F),
    brightness: Brightness.light,
    colorScheme: ColorScheme(
      brightness: Brightness.light,
      primary: Color(0xFF006594),
      onPrimary: Color(0xFFFFFFFF),
      primaryContainer: Color(0xFFC8E6FF),
      onPrimaryContainer: Color(0xFF001E30),
      secondary: Color(0xFF4F616D),
      onSecondary: Color(0xFFFFFFFF),
      secondaryContainer: Color(0xFFD1E5F4),
      onSecondaryContainer: Color(0xFF0A1D28),
      tertiary: Color(0xFF645877),
      onTertiary: Color(0xFFFFFFFF),
      tertiaryContainer: Color(0xFFEADDFE),
      onTertiaryContainer: Color(0xFF201631),
      error: Color(0xFFBA1A1A),
      onError: Color(0xFFFFFFFF),
      errorContainer: Color(0xFFFFDAD6),
      onErrorContainer: Color(0xFF410002),
      surface: Color(0xFFF6FAFE),
      onSurface: Color(0xFF161D22),
      onSurfaceVariant: Color(0xFF40484F),
      surfaceDim: Color(0xFFD7E3EA),
      surfaceBright: Color(0xFFF6FAFE),
      surfaceContainerLowest: Color(0xFFFFFFFF),
      surfaceContainerLow: Color(0xFFEEF4F9),
      surfaceContainer: Color(0xFFE5EEF4),
      surfaceContainerHigh: Color(0xFFDFE8EF),
      surfaceContainerHighest: Color(0xFFD7E3EA),
      outline: Color(0xFF707880),
      outlineVariant: Color(0xFFC0C8CF),
      shadow: Colors.black,
      scrim: Colors.black,
      inverseSurface: Color(0xFF28313A),
      onInverseSurface: Color(0xFFEDF2F8),
      inversePrimary: Color(0xFF82CFFF),
    ),
  );

  static const List<ThemeDefinition> darkThemeDefs = [
    defaultDark,
    emeraldForestDark,
    crimsonBloomDark,
    solarAmberDark,
    electricCobaltDark,
  ];

  static const List<ThemeDefinition> lightThemeDefs = [
    defaultLight,
    emeraldForestLight,
    crimsonBloomLight,
    solarAmberLight,
    electricCobaltLight,
  ];

  static List<String> getThemes(bool isDark) =>
      (isDark ? darkThemeDefs : lightThemeDefs).map((t) => t.name).toList();

  static ThemeDefinition findTheme(String name, bool isDark) {
    final list = isDark ? darkThemeDefs : lightThemeDefs;
    final normalized = name.trim().toLowerCase();
    for (final def in list) {
      if (def.name.toLowerCase() == normalized) return def;
    }
    return list.first;
  }

  static Color getAccentColor(String name, bool isDark) =>
      findTheme(name, isDark).accent;

  static ThemeData getTheme(String name, bool isDark) {
    final def = findTheme(name, isDark);
    final cs = def.colorScheme;

    final textTheme = GoogleFonts.interTextTheme(
      TextTheme(
        displayLarge: TextStyle(color: cs.onSurface, fontWeight: FontWeight.w700),
        displayMedium: TextStyle(color: cs.onSurface, fontWeight: FontWeight.w600),
        displaySmall: TextStyle(color: cs.onSurface, fontWeight: FontWeight.w600),
        headlineLarge: TextStyle(color: cs.onSurface, fontWeight: FontWeight.w600),
        headlineMedium: TextStyle(color: cs.onSurface, fontWeight: FontWeight.w500),
        headlineSmall: TextStyle(color: cs.onSurface, fontWeight: FontWeight.w500),
        titleLarge: TextStyle(color: cs.onSurface, fontWeight: FontWeight.w600),
        titleMedium: TextStyle(color: cs.onSurface, fontWeight: FontWeight.w500),
        titleSmall: TextStyle(color: cs.onSurfaceVariant, fontWeight: FontWeight.w500),
        bodyLarge: TextStyle(color: cs.onSurface, height: 1.6),
        bodyMedium: TextStyle(color: cs.onSurface, height: 1.5),
        bodySmall: TextStyle(color: cs.onSurfaceVariant, height: 1.4),
        labelLarge: TextStyle(color: cs.onSurface, fontWeight: FontWeight.w500),
        labelMedium: TextStyle(color: cs.onSurfaceVariant),
        labelSmall: TextStyle(color: cs.onSurfaceVariant),
      ),
    );

    return ThemeData(
      useMaterial3: true,
      brightness: cs.brightness,
      colorScheme: cs,
      scaffoldBackgroundColor: cs.surfaceContainerLowest,
      textTheme: textTheme,
      textSelectionTheme: TextSelectionThemeData(
        cursorColor: cs.primary,
        selectionColor: cs.primary.withValues(alpha: 0.28),
        selectionHandleColor: cs.primary,
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        titleTextStyle: GoogleFonts.inter(
          color: cs.onSurface,
          fontSize: 20,
          fontWeight: FontWeight.w600,
        ),
        iconTheme: IconThemeData(color: cs.onSurface),
      ),
      cardTheme: CardThemeData(
        color: cs.surfaceContainer,
        elevation: 0,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: cs.primary,
          foregroundColor: cs.onPrimary,
          elevation: 0,
          padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 16),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
          textStyle: GoogleFonts.inter(
            fontSize: 15,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: cs.primary,
          side: BorderSide(color: cs.outlineVariant),
          padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 16),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
          textStyle: GoogleFonts.inter(
            fontSize: 15,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: Color.lerp(cs.surfaceContainer, cs.primary, 0.06),
        hoverColor: Colors.transparent,
        focusColor: Colors.transparent,
        hintStyle: TextStyle(color: cs.onSurfaceVariant.withValues(alpha: 0.5)),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide.none,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide.none,
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(
            color: cs.primary.withValues(alpha: 0.55),
            width: 1.5,
          ),
        ),
        contentPadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
      ),
      dividerTheme: DividerThemeData(
        color: cs.outlineVariant.withValues(alpha: 0.4),
        thickness: 0.6,
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: Color.lerp(cs.surfaceContainerHigh, cs.primary, 0.16),
        contentTextStyle: GoogleFonts.inter(
          fontSize: 13.5,
          fontWeight: FontWeight.w500,
          color: cs.onSurface,
        ),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        elevation: 2,
      ),
      iconTheme: IconThemeData(color: cs.onSurfaceVariant),
    );
  }
}

/// Curated tints and tones derived from the active ColorScheme.
extension ThemeTones on ColorScheme {
  Color toneSurface([double primaryMix = 0.07]) =>
      Color.lerp(surfaceContainer, primary, primaryMix)!;

  Color toneContainer([double containerMix = 0.42]) =>
      Color.lerp(surfaceContainer, primaryContainer, containerMix)!;

  Color toneSecondary([double mix = 0.28]) =>
      Color.lerp(surfaceContainerLow, secondaryContainer, mix)!;

  Color toneTertiary([double mix = 0.26]) =>
      Color.lerp(surfaceContainer, tertiaryContainer, mix)!;
}

/// Shows a compact floating toast instead of a full-width banner.
void showDelveToast(
  BuildContext context,
  String message, {
  SnackBarAction? action,
  Duration duration = const Duration(seconds: 2),
}) {
  final messenger = ScaffoldMessenger.maybeOf(context);
  if (messenger == null) return;
  final screenWidth = MediaQuery.sizeOf(context).width;
  final compactWidth = screenWidth >= 460
      ? math.min(340.0, screenWidth - 48)
      : null;

  messenger
    ..clearSnackBars()
    ..showSnackBar(
      SnackBar(
        content: Text(
          message,
          textAlign: compactWidth != null && action == null
              ? TextAlign.center
              : TextAlign.start,
        ),
        behavior: SnackBarBehavior.floating,
        width: compactWidth,
        margin: compactWidth == null
            ? const EdgeInsets.symmetric(horizontal: 20, vertical: 16)
            : null,
        duration: duration,
        action: action,
      ),
    );
}
