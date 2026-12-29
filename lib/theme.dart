import 'package:flutter/material.dart';

class LXColors {
  static const obsidian = Color(0xFF0D0A12);
  static const obsidian2 = Color(0xFF1A1825);
  static const electricBlue = Color(0xFF3B82F6);
  static const electricIndigo = Color(0x8B5CF6);
  static const sunrisePink = Color(0xFFEC4899);
  static const sunriseOrange = Color(0xFFF97316);
  static const surface = Color(0xFF141318);
  static const surface2 = Color(0xFF1E1C26);
  static const surface3 = Color(0xFF2A2735);
  static const muted = Color(0xFFA3A6B8);
  static const text = Color(0xF8FAFF);
  static const textMuted = Color(0xFF6B7280);
  static const border = Color(0xFF3F3F4F);
  static const gradientStart = Color(0xFF6366F1);
  static const gradientEnd = Color(0x8B5CF6);
  static const success = Color(0xFF35D07F);
  static const danger = Color(0xFFFF4D6D);
  static const accentGold = Color(0xFBBF24);
  static const accentTeal = Color(0xFF14B8A6);
  static const cardGradientStart = Color(0xFF1E293B);
  static const cardGradientEnd = Color(0xFF0F0E17);
}

ThemeData lxTheme() {
  final base = ThemeData.dark(useMaterial3: true).copyWith(
    scaffoldBackgroundColor: LXColors.obsidian,
    colorScheme: ColorScheme.dark(
      primary: LXColors.electricBlue,
      secondary: LXColors.electricIndigo,
      surface: LXColors.surface,
      error: LXColors.danger,
      onPrimary: Colors.white,
      onSurface: LXColors.text,
      secondaryContainer: LXColors.surface3,
    ),
    appBarTheme: AppBarTheme(
      backgroundColor: LXColors.obsidian,
      foregroundColor: LXColors.text,
      elevation: 0,
      centerTitle: false,
      titleTextStyle: const TextStyle(fontSize: 20, fontWeight: FontWeight.w800, color: LXColors.text),
    ),
    cardTheme: CardThemeData(
      color: LXColors.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: BorderSide(color: LXColors.border, width: 1),
      ),
      clipBehavior: Clip.antiAlias,
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: LXColors.surface2,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: BorderSide(color: LXColors.border, width: 1),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: BorderSide(color: LXColors.electricBlue, width: 1.2),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: BorderSide(color: LXColors.gradientStart, width: 1.5),
      ),
      labelStyle: const TextStyle(color: LXColors.muted),
      hintStyle: const TextStyle(color: LXColors.textMuted),
    ),
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: LXColors.electricBlue,
        foregroundColor: Colors.white,
        minimumSize: const Size.fromHeight(56),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        textStyle: const TextStyle(fontWeight: FontWeight.w700, fontSize: 16),
      ),
    ),
    bottomNavigationBarTheme: BottomNavigationBarThemeData(
      backgroundColor: LXColors.obsidian,
      selectedItemColor: LXColors.electricBlue,
      unselectedItemColor: LXColors.muted,
      type: BottomNavigationBarType.fixed,
      showUnselectedLabels: true,
    ),
    dividerColor: LXColors.border,
    iconTheme: const IconThemeData(color: LXColors.muted),
    textTheme: const TextTheme(
      displaySmall: TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: LXColors.text),
      bodyMedium: TextStyle(fontSize: 14, color: LXColors.textMuted),
      labelLarge: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: LXColors.text),
    ),
  );
  return base;
}
