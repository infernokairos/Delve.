import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'app_fonts.dart';
import 'app_themes.dart';

class ThemeState {
  final String themeName;
  final bool isDark;
  final String fontId;

  const ThemeState({
    this.themeName = 'Default',
    this.isDark = true,
    this.fontId = 'inter',
  });

  ThemeData get themeData => AppThemes.getTheme(themeName, isDark);
  FontPreset get fontPreset => AppFonts.getPreset(fontId);

  ThemeState copyWith({
    String? themeName,
    bool? isDark,
    String? fontId,
  }) {
    return ThemeState(
      themeName: themeName ?? this.themeName,
      isDark: isDark ?? this.isDark,
      fontId: fontId ?? this.fontId,
    );
  }
}

class ThemeNotifier extends StateNotifier<ThemeState> {
  static const _keyTheme = 'delve_theme_name_v1';
  static const _keyDark = 'delve_is_dark_v1';
  static const _keyFont = 'delve_font_id_v2';

  ThemeNotifier() : super(const ThemeState()) {
    _load();
  }

  Future<void> _load() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      state = ThemeState(
        themeName: prefs.getString(_keyTheme) ?? 'Default',
        isDark: prefs.getBool(_keyDark) ?? true,
        fontId: prefs.getString(_keyFont) ?? 'inter',
      );
    } catch (_) {}
  }

  Future<void> setTheme(String name) async {
    state = state.copyWith(themeName: name);
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_keyTheme, name);
    } catch (_) {}
  }

  Future<void> setDarkMode(bool isDark) async {
    state = state.copyWith(isDark: isDark);
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool(_keyDark, isDark);
    } catch (_) {}
  }

  Future<void> toggleMode() => setDarkMode(!state.isDark);

  Future<void> setFont(String fontId) async {
    state = state.copyWith(fontId: fontId);
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_keyFont, fontId);
    } catch (_) {}
  }
}

final themeProvider = StateNotifierProvider<ThemeNotifier, ThemeState>(
  (ref) => ThemeNotifier(),
);
