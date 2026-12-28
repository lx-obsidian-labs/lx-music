import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class LXColors {
  static const obsidian = Color(0xFF090A0F);
  static const electricBlue = Color(0xFF3978FF);
  static const blueGlow = Color(0xFF1747A8);
  static const surface = Color(0xFF12141C);
  static const surface2 = Color(0xFF1A1D28);
  static const surface3 = Color(0xFF222635);
  static const muted = Color(0xFF9299AA);
  static const text = Color(0xFFF5F7FC);
  static const danger = Color(0xFFFF5574);
  static const success = Color(0xFF42D99A);
  static const border = Color(0xFF292E3D);
}

ThemeData lxTheme() {
  final base = ThemeData.dark(useMaterial3: true);
  final spaceGrotesk = GoogleFonts.spaceGroteskTextTheme(base.textTheme);
  final shape = RoundedRectangleBorder(borderRadius: BorderRadius.circular(18));
  return base.copyWith(
    scaffoldBackgroundColor: LXColors.obsidian,
    colorScheme: const ColorScheme.dark(
      primary: LXColors.electricBlue,
      secondary: Color(0xFF8CAEFF),
      surface: LXColors.surface,
      error: LXColors.danger,
      onPrimary: Colors.white,
      onSurface: LXColors.text,
    ),
    iconTheme: const IconThemeData(color: LXColors.muted, size: 22),
    textTheme: spaceGrotesk.apply(bodyColor: LXColors.text, displayColor: LXColors.text).copyWith(
      headlineLarge: GoogleFonts.spaceGrotesk(fontSize: 34, fontWeight: FontWeight.w700, letterSpacing: -1.35, height: 1.08),
      headlineMedium: GoogleFonts.spaceGrotesk(fontSize: 28, fontWeight: FontWeight.w700, letterSpacing: -1.0, height: 1.12),
      titleLarge: GoogleFonts.spaceGrotesk(fontSize: 21, fontWeight: FontWeight.w700, letterSpacing: -0.55),
      titleMedium: GoogleFonts.spaceGrotesk(fontSize: 16, fontWeight: FontWeight.w650, letterSpacing: -0.15),
      bodyLarge: GoogleFonts.spaceGrotesk(fontSize: 15, height: 1.5, letterSpacing: 0.05),
      bodyMedium: GoogleFonts.spaceGrotesk(fontSize: 14, height: 1.48, letterSpacing: 0.02),
      labelLarge: GoogleFonts.spaceGrotesk(fontSize: 14, fontWeight: FontWeight.w700, letterSpacing: 0.15),
    ),
    appBarTheme: AppBarTheme(
      backgroundColor: LXColors.obsidian, foregroundColor: LXColors.text,
      elevation: 0, scrolledUnderElevation: 0, centerTitle: false,
      titleTextStyle: GoogleFonts.spaceGrotesk(color: LXColors.text, fontSize: 22, fontWeight: FontWeight.w700, letterSpacing: -0.6),
      iconTheme: const IconThemeData(color: LXColors.text, size: 23),
      actionsIconTheme: const IconThemeData(color: LXColors.muted, size: 22),
    ),
    iconButtonTheme: IconButtonThemeData(
      style: IconButton.styleFrom(
        foregroundColor: LXColors.text,
        highlightColor: LXColors.electricBlue.withValues(alpha: 0.14),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(13)),
      ),
    ),
    cardTheme: CardThemeData(
      color: LXColors.surface, elevation: 0, margin: EdgeInsets.zero,
      shape: shape.copyWith(side: const BorderSide(color: LXColors.border)),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true, fillColor: LXColors.surface2,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 17),
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide.none),
      enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: const BorderSide(color: LXColors.border)),
      focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: const BorderSide(color: LXColors.electricBlue, width: 1.5)),
      labelStyle: const TextStyle(color: LXColors.muted), hintStyle: const TextStyle(color: LXColors.muted),
      prefixIconColor: LXColors.muted, suffixIconColor: LXColors.muted,
    ),
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: LXColors.electricBlue, foregroundColor: Colors.white,
        minimumSize: const Size.fromHeight(52), elevation: 0,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        textStyle: GoogleFonts.spaceGrotesk(fontWeight: FontWeight.w700, fontSize: 15, letterSpacing: 0.1),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        foregroundColor: LXColors.text, minimumSize: const Size.fromHeight(50),
        side: const BorderSide(color: LXColors.border),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        textStyle: GoogleFonts.spaceGrotesk(fontWeight: FontWeight.w650),
      ),
    ),
    navigationBarTheme: NavigationBarThemeData(
      height: 70, backgroundColor: const Color(0xFF0E1017),
      indicatorColor: LXColors.electricBlue.withValues(alpha: 0.16), elevation: 0,
      labelTextStyle: WidgetStateProperty.resolveWith((states) => GoogleFonts.spaceGrotesk(
        fontSize: 11, fontWeight: states.contains(WidgetState.selected) ? FontWeight.w700 : FontWeight.w500,
        color: states.contains(WidgetState.selected) ? LXColors.text : LXColors.muted,
      )),
      iconTheme: WidgetStateProperty.resolveWith((states) => IconThemeData(
        color: states.contains(WidgetState.selected) ? LXColors.electricBlue : LXColors.muted, size: 23,
      )),
    ),
    sliderTheme: base.sliderTheme.copyWith(
      activeTrackColor: LXColors.electricBlue, inactiveTrackColor: LXColors.surface3,
      thumbColor: Colors.white, overlayColor: LXColors.electricBlue.withValues(alpha: 0.14), trackHeight: 3,
    ),
    snackBarTheme: SnackBarThemeData(
      backgroundColor: LXColors.surface3,
      contentTextStyle: GoogleFonts.spaceGrotesk(color: LXColors.text, fontWeight: FontWeight.w600),
      behavior: SnackBarBehavior.floating,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
    ),
    dividerColor: LXColors.border,
  );
}
