import 'package:flutter/material.dart';

class LXColors {
  // Light theme colors
  static const obsidianLight = Color(0xFFF8FAFF);
  static const obsidianLight2 = Color(0xFFE2E8F0);
  static const electricBlueLight = Color(0xFF3B82F6);
  static const electricIndigoLight = Color(0xFF8B5CF6);
  static const surfaceLight = Color(0xFFFFFFFF);
  static const surfaceLight2 = Color(0xFFF1F5F9);
  static const surfaceLight3 = Color(0xFFF3F4F6);
  static const mutedLight = Color(0xFF6B7280);
  static const textLight = Color(0x18181B);
  static const textMutedLight = Color(0x9CA3AF);
  static const borderLight = Color(0xFF6B7280);
  static const gradientStartLight = Color(0xFF6366F1);
  static const gradientEndLight = Color(0xFF8B5CF6);
  static const successLight = Color(0xFF10B981);
  static const dangerLight = Color(0xEF4444);
  static const cardGradientLightStart = Color(0xFFFFFFFF);
  static const cardGradientLightEnd = Color(0xFFF9FAFB);

  // Dark theme colors (existing)
  static const obsidian = Color(0xFF0D0A12);
  static const obsidian2 = Color(0xFF1A1825);
  static const electricBlue = Color(0xFF3B82F6);
  static const electricIndigo = Color(0xFF8B5CF6);
  static const sunrisePink = Color(0xFFEC4899);
  static const sunriseOrange = Color(0xFFF97316);
  static const surface = Color(0xFF141318);
  static const surface2 = Color(0xFF1E1C26);
  static const surface3 = Color(0xFF2A2735);
  static const muted = Color(0xFFB8BCCB);
  static const text = Color(0xFFF8FAFF);
  static const textMuted = Color(0xA1A7B8);
  static const border = Color(0xFF3A3A4A);
  static const gradientStart = Color(0xFF6366F1);
  static const gradientEnd = Color(0xFF8B5CF6);
  static const success = Color(0xFF35D07F);
  static const danger = Color(0xFFFF5D73);
  static const accentGold = Color(0xFFFBBF24);
  static const accentTeal = Color(0xFF14B8A6);
  static const cardGradientStart = Color(0xFF1E293B);
  static const cardGradientEnd = Color(0xFF0F0E17);
}

ThemeData lightTheme() {
  final base = ThemeData.light(useMaterial3: true);
  final textTheme = base.textTheme.copyWith(
    displaySmall: const TextStyle(fontSize: 34, fontWeight: FontWeight.w800, color: LXColors.textLight, height: 1.1),
    headlineSmall: const TextStyle(fontSize: 24, fontWeight: FontWeight.w800, color: LXColors.textLight),
    titleLarge: const TextStyle(fontSize: 20, fontWeight: FontWeight.w800, color: LXColors.textLight),
    titleMedium: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: LXColors.textLight),
    bodyLarge: const TextStyle(fontSize: 16, color: LXColors.textLight, height: 1.4),
    bodyMedium: const TextStyle(fontSize: 14, color: LXColors.mutedLight, height: 1.4),
    bodySmall: const TextStyle(fontSize: 12, color: LXColors.textMutedLight, height: 1.35),
    labelLarge: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: LXColors.obsidianLight),
    labelMedium: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: LXColors.mutedLight),
  );

  return base.copyWith(
    scaffoldBackgroundColor: LXColors.obsidianLight,
    colorScheme: ColorScheme.light(
      primary: LXColors.electricBlueLight,
      secondary: LXColors.electricIndigoLight,
      surface: LXColors.surfaceLight,
      surfaceVariant: LXColors.surfaceLight2,
      onSurface: LXColors.textLight,
      onPrimary: LXColors.obsidianLight,
      onSecondary: LXColors.obsidianLight,
      error: LXColors.dangerLight,
      onError: Colors.white,
      brightness: Brightness.light,
    ),
    appBarTheme: AppBarTheme(
      backgroundColor: Colors.transparent,
      foregroundColor: LXColors.textLight,
      elevation: 0,
      centerTitle: false,
      titleTextStyle: TextStyle(fontSize: 22, fontWeight: FontWeight.w800, color: LXColors.textLight),
    ),
    cardTheme: CardThemeData(
      color: LXColors.surfaceLight,
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: const BorderSide(color: LXColors.borderLight, width: 1),
      ),
      clipBehavior: Clip.antiAlias,
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: LXColors.surfaceLight2,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: const BorderSide(color: LXColors.borderLight, width: 1),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: const BorderSide(color: LXColors.borderLight, width: 1),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: BorderSide(color: LXColors.electricBlueLight, width: 1.6),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: const BorderSide(color: LXColors.dangerLight, width: 1),
      ),
      labelStyle: TextStyle(color: LXColors.mutedLight),
      hintStyle: TextStyle(color: LXColors.textMutedLight),
      prefixIconColor: LXColors.mutedLight,
      suffixIconColor: LXColors.mutedLight,
    ),
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: LXColors.electricBlueLight,
        foregroundColor: LXColors.obsidianLight,
        minimumSize: const Size.fromHeight(52),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        textStyle: const TextStyle(fontWeight: FontWeight.w700, fontSize: 16),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        foregroundColor: LXColors.textLight,
        side: BorderSide(color: LXColors.borderLight),
        minimumSize: const Size.fromHeight(48),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(foregroundColor: LXColors.electricBlueLight),
    ),
    navigationBarTheme: NavigationBarThemeData(
      backgroundColor: LXColors.obsidianLight,
      indicatorColor: LXColors.electricBlueLight.withValues(alpha: 0.18),
      iconTheme: WidgetStateProperty.resolveWith((states) => IconThemeData(
            color: states.contains(WidgetState.selected) ? LXColors.electricBlueLight : LXColors.mutedLight,
          )),
      labelTextStyle: WidgetStateProperty.resolveWith((states) => TextStyle(
            fontSize: 12,
            fontWeight: states.contains(WidgetState.selected) ? FontWeight.w700 : FontWeight.w500,
            color: states.contains(WidgetState.selected) ? LXColors.textLight : LXColors.mutedLight,
          )),
    ),
    snackBarTheme: SnackBarThemeData(
      backgroundColor: LXColors.surfaceLight3,
      contentTextStyle: TextStyle(color: LXColors.textLight),
      behavior: SnackBarBehavior.floating,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
    ),
    listTileTheme: ListTileThemeData(
      iconColor: LXColors.mutedLight,
      textColor: LXColors.textLight,
      subtitleTextStyle: TextStyle(color: LXColors.mutedLight, fontSize: 13),
    ),
    dividerColor: LXColors.borderLight,
    iconTheme: IconThemeData(color: LXColors.mutedLight),
    textTheme: textTheme,
  );
}

ThemeData darkTheme() {
  final base = ThemeData.dark(useMaterial3: true);
  final textTheme = base.textTheme.copyWith(
    displaySmall: const TextStyle(fontSize: 34, fontWeight: FontWeight.w800, color: LXColors.text, height: 1.1),
    headlineSmall: const TextStyle(fontSize: 24, fontWeight: FontWeight.w800, color: LXColors.text),
    titleLarge: const TextStyle(fontSize: 20, fontWeight: FontWeight.w800, color: LXColors.text),
    titleMedium: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: LXColors.text),
    bodyLarge: const TextStyle(fontSize: 16, color: LXColors.text, height: 1.4),
    bodyMedium: const TextStyle(fontSize: 14, color: LXColors.muted, height: 1.4),
    bodySmall: const TextStyle(fontSize: 12, color: LXColors.textMuted, height: 1.35),
    labelLarge: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: Colors.white),
    labelMedium: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: LXColors.muted),
  );

  return base.copyWith(
    scaffoldBackgroundColor: LXColors.obsidian,
    colorScheme: const ColorScheme.dark(
      primary: LXColors.electricBlue,
      secondary: LXColors.electricIndigo,
      surface: LXColors.surface,
      error: LXColors.danger,
      onPrimary: Colors.white,
      onSecondary: Colors.white,
      onSurface: LXColors.text,
      onError: Colors.white,
      secondaryContainer: LXColors.surface3,
      outline: LXColors.border,
    ),
    appBarTheme: const AppBarTheme(
      backgroundColor: Colors.transparent,
      foregroundColor: LXColors.text,
      elevation: 0,
      centerTitle: false,
      titleTextStyle: TextStyle(fontSize: 22, fontWeight: FontWeight.w800, color: LXColors.text),
    ),
    cardTheme: CardThemeData(
      color: LXColors.surface,
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: const BorderSide(color: LXColors.border, width: 1),
      ),
      clipBehavior: Clip.antiAlias,
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: LXColors.surface2,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: const BorderSide(color: LXColors.border, width: 1),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: const BorderSide(color: LXColors.border, width: 1),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: const BorderSide(color: LXColors.electricBlue, width: 1.6),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: const BorderSide(color: LXColors.danger, width: 1),
      ),
      labelStyle: const TextStyle(color: LXColors.muted),
      hintStyle: const TextStyle(color: LXColors.textMuted),
      prefixIconColor: LXColors.muted,
      suffixIconColor: LXColors.muted,
    ),
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: LXColors.primaryButton,
        foregroundColor: Colors.white,
        minimumSize: const Size.fromHeight(52),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        textStyle: const TextStyle(fontWeight: FontWeight.w700, fontSize: 16),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        foregroundColor: LXColors.text,
        side: const BorderSide(color: LXColors.border),
        minimumSize: const Size.fromHeight(48),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(foregroundColor: LXColors.electricBlue),
    ),
    navigationBarTheme: NavigationBarThemeData(
      backgroundColor: LXColors.obsidian,
      indicatorColor: LXColors.electricBlue.withValues(alpha: 0.18),
      iconTheme: WidgetStateProperty.resolveWith((states) => IconThemeData(
            color: states.contains(WidgetState.selected) ? LXColors.electricBlue : LXColors.muted,
          )),
      labelTextStyle: WidgetStateProperty.resolveWith((states) => TextStyle(
            fontSize: 12,
            fontWeight: states.contains(WidgetState.selected) ? FontWeight.w700 : FontWeight.w500,
            color: states.contains(WidgetState.selected) ? LXColors.text : LXColors.muted,
          )),
    ),
    snackBarTheme: SnackBarThemeData(
      backgroundColor: LXColors.surface3,
      contentTextStyle: const TextStyle(color: LXColors.text),
      behavior: SnackBarBehavior.floating,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
    ),
    listTileTheme: const ListTileThemeData(
      iconColor: LXColors.muted,
      textColor: LXColors.text,
      subtitleTextStyle: TextStyle(color: LXColors.muted, fontSize: 13),
    ),
    dividerColor: LXColors.border,
    iconTheme: const IconThemeData(color: LXColors.muted),
    textTheme: textTheme,
  );
}

ThemeData theme(bool isDark) => isDark ? darkTheme() : lightTheme();
