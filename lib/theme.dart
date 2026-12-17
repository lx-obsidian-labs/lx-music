import 'package:flutter/material_ui.dart';

class LXColors {
  static const obsidian = Color(0xFF0B0B0F);
  static const electricBlue = Color(0xFF2E6BFF);
  static const surface = Color(0xFF15151C);
  static const surface2 = Color(0xFF1D1D27);
  static const muted = Color(0xFF8A8A96);
  static const text = Color(0xFFF5F5F7);
  static const danger = Color(0xFFFF4D6D);
  static const success = Color(0xFF35D07F);
  static const border = Color(0xFF2A2A36);
}

ThemeData lxTheme() {
  final base = ThemeData.dark(useMaterial3: true);
  return base.copyWith(
    scaffoldBackgroundColor: LXColors.obsidian,
    colorScheme: const ColorScheme.dark(
      primary: LXColors.electricBlue,
      secondary: LXColors.electricBlue,
      surface: LXColors.surface,
      error: LXColors.danger,
      onPrimary: Colors.white,
      onSurface: LXColors.text,
    ),
    appBarTheme: const AppBarTheme(
      backgroundColor: LXColors.obsidian,
      foregroundColor: LXColors.text,
      elevation: 0,
      centerTitle: false,
    ),
    cardTheme: CardThemeData(
      color: LXColors.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: const BorderSide(color: LXColors.border),
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: LXColors.surface2,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: LXColors.border),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: LXColors.border),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: LXColors.electricBlue, width: 1.4),
      ),
      labelStyle: const TextStyle(color: LXColors.muted),
      hintStyle: const TextStyle(color: LXColors.muted),
    ),
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: LXColors.electricBlue,
        foregroundColor: Colors.white,
        minimumSize: const Size.fromHeight(52),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        textStyle: const TextStyle(fontWeight: FontWeight.w700, fontSize: 16),
      ),
    ),
    bottomNavigationBarTheme: const BottomNavigationBarThemeData(
      backgroundColor: Color(0xFF101016),
      selectedItemColor: LXColors.electricBlue,
      unselectedItemColor: LXColors.muted,
      type: BottomNavigationBarType.fixed,
      showUnselectedLabels: true,
    ),
    dividerColor: LXColors.border,
  );
}
