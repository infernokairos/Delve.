import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// Typography presets for word slips and meanings, tuned for crisp legibility on Web & Mobile.
class FontPreset {
  final String id;
  final String name;
  final String subtitle;

  const FontPreset({
    required this.id,
    required this.name,
    required this.subtitle,
  });

  TextStyle displayWordStyle({
    double fontSize = 48,
    Color? color,
    FontWeight fontWeight = FontWeight.w600,
    FontStyle fontStyle = FontStyle.normal,
  }) {
    // Only apply slight negative tracking at very large hero sizes; keep smaller sizes open & legible.
    final tracking = fontSize >= 36 ? -0.6 : -0.2;

    switch (id) {
      case 'editorial_serif':
        return GoogleFonts.newsreader(
          fontSize: fontSize,
          color: color,
          fontWeight: fontWeight,
          fontStyle: fontStyle,
          letterSpacing: fontSize >= 36 ? -0.3 : 0.0,
          height: 1.15,
        );
      case 'jakarta':
        return GoogleFonts.plusJakartaSans(
          fontSize: fontSize,
          color: color,
          fontWeight: fontWeight,
          fontStyle: fontStyle,
          letterSpacing: tracking,
          height: 1.15,
        );
      case 'mono_studio':
        return GoogleFonts.jetBrainsMono(
          fontSize: fontSize * 0.88,
          color: color,
          fontWeight: fontWeight,
          fontStyle: fontStyle,
          letterSpacing: -0.2,
          height: 1.18,
        );
      case 'inter':
      default:
        return GoogleFonts.inter(
          fontSize: fontSize,
          color: color,
          fontWeight: fontWeight,
          fontStyle: fontStyle,
          letterSpacing: tracking,
          height: 1.15,
        );
    }
  }

  TextStyle bodyStyle({
    double fontSize = 16,
    Color? color,
    FontWeight fontWeight = FontWeight.w400,
    FontStyle fontStyle = FontStyle.normal,
    double height = 1.55,
  }) {
    if (id == 'jakarta') {
      return GoogleFonts.plusJakartaSans(
        fontSize: fontSize,
        color: color,
        fontWeight: fontWeight,
        fontStyle: fontStyle,
        height: height,
      );
    }
    return GoogleFonts.inter(
      fontSize: fontSize,
      color: color,
      fontWeight: fontWeight,
      fontStyle: fontStyle,
      height: height,
    );
  }
}

class AppFonts {
  AppFonts._();

  static const List<FontPreset> presets = [
    FontPreset(
      id: 'inter',
      name: 'Inter',
      subtitle: 'Crisp, open modern sans — maximum legibility',
    ),
    FontPreset(
      id: 'jakarta',
      name: 'Plus Jakarta',
      subtitle: 'Warm geometric sans — smooth and clean',
    ),
    FontPreset(
      id: 'editorial_serif',
      name: 'Editorial Serif',
      subtitle: 'Newsreader & Inter — dictionary poster feel',
    ),
    FontPreset(
      id: 'mono_studio',
      name: 'Studio Mono',
      subtitle: 'JetBrains Mono & Inter — technical precision',
    ),
  ];

  static FontPreset getPreset(String id) {
    return presets.firstWhere(
      (p) => p.id == id,
      orElse: () => presets.first,
    );
  }
}
