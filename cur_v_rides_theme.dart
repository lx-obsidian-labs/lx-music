import 'package:material_ui/material_ui.dart';

/// Shared LX V-Rides design tokens & theme.
/// Premium OLED dark visual architecture with electric blue & cyan cyber glows,
/// glassmorphism surfaces, sleek typography and high-contrast touch points.
abstract final class VRideColors {
  // Deep OLED canvas background tones
  static const obsidian = Color(0xFF07090E);
  static const obsidianLight = Color(0xFF0D111A);
  
  // Glassmorphic & card surface colors
  static const surface = Color(0xFF101522);
  static const elevated = Color(0xFF171E2F);
  static const elevatedSoft = Color(0xFF202A3E);
  static const glass = Color(0xD8101522);
  static const glassBorder = Color(0x3338BDF8);

  // Vibrant primary accents & cyber glows
  static const electricBlue = Color(0xFF2563EB);
  static const cyanGlow = Color(0xFF38BDF8);
  static const blueGlow = Color(0xFF60A5FA);
  static const lavender = Color(0xFFA855F7);
  static const success = Color(0xFF10B981);
  static const warning = Color(0xFFF59E0B);
  
  // Neutral typography & separator palette
  static const white = Color(0xFFF8FAFC);
  static const textSecondary = Color(0xFFCBD5E1);
  static const muted = Color(0xFF64748B);
  static const border = Color(0xFF1E293B);
  static const borderActive = Color(0xFF3B82F6);
  
  // Route language tokens
  static const routeLine = Color(0xFF3B82F6);
  static const routeMuted = Color(0xFF334155);

  // Gradients for premium cards and buttons
  static const primaryGradient = LinearGradient(
    colors: [Color(0xFF2563EB), Color(0xFF1D4ED8)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const cyanGradient = LinearGradient(
    colors: [Color(0xFF00F2FE), Color(0xFF4FACFE)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const surfaceGradient = LinearGradient(
    colors: [Color(0xFF141A29), Color(0xFF0F1420)],
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
  );
}

abstract final class VRideRadii {
  static const card = 24.0;
  static const control = 18.0;
  static const island = 32.0;
  static const pill = 100.0;
}

abstract final class VRideMotion {
  static const quick = Duration(milliseconds: 180);
  static const standard = Duration(milliseconds: 280);
  static const expressive = Duration(milliseconds: 420);
}

abstract final class VRidesTheme {
  static ThemeData dark() {
    final scheme = ColorScheme.fromSeed(
      seedColor: VRideColors.electricBlue,
      brightness: Brightness.dark,
      surface: VRideColors.surface,
    );
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      colorScheme: scheme.copyWith(
        primary: VRideColors.electricBlue,
        onPrimary: Colors.white,
        secondary: VRideColors.cyanGlow,
        onSecondary: VRideColors.obsidian,
        surface: VRideColors.surface,
        surfaceContainer: VRideColors.elevated,
        error: const Color(0xFFEF4444),
      ),
      scaffoldBackgroundColor: VRideColors.obsidian,
      appBarTheme: const AppBarTheme(
        backgroundColor: VRideColors.obsidian,
        foregroundColor: VRideColors.white,
        elevation: 0,
        centerTitle: false,
        titleTextStyle: TextStyle(
          color: VRideColors.white,
          fontSize: 19,
          fontWeight: FontWeight.w800,
          letterSpacing: -0.4,
        ),
      ),
      textTheme: ThemeData.dark().textTheme.apply(
        bodyColor: VRideColors.white,
        displayColor: VRideColors.white,
      ),
      dividerColor: VRideColors.border,
      cardTheme: CardThemeData(
        color: VRideColors.surface,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(VRideRadii.card),
          side: const BorderSide(color: VRideColors.border, width: 1),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: VRideColors.elevated,
        hintStyle: const TextStyle(color: VRideColors.muted, fontSize: 13),
        labelStyle: const TextStyle(color: VRideColors.muted, fontSize: 13),
        contentPadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(VRideRadii.control),
          borderSide: const BorderSide(color: VRideColors.border),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(VRideRadii.control),
          borderSide: const BorderSide(color: VRideColors.border),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(VRideRadii.control),
          borderSide: const BorderSide(color: VRideColors.cyanGlow, width: 1.5),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: VRideColors.electricBlue,
          foregroundColor: Colors.white,
          disabledBackgroundColor: VRideColors.elevated,
          disabledForegroundColor: VRideColors.muted,
          minimumSize: const Size.fromHeight(54),
          elevation: 2,
          shadowColor: VRideColors.electricBlue.withValues(alpha: 0.4),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
          ),
          textStyle: const TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.w700,
            letterSpacing: -0.2,
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: VRideColors.white,
          minimumSize: const Size.fromHeight(52),
          side: const BorderSide(color: VRideColors.border, width: 1.2),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
          ),
          textStyle: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: VRideColors.cyanGlow,
          textStyle: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13),
        ),
      ),
      sliderTheme: SliderThemeData(
        activeTrackColor: VRideColors.cyanGlow,
        inactiveTrackColor: VRideColors.elevated,
        thumbColor: VRideColors.white,
        overlayColor: VRideColors.cyanGlow.withValues(alpha: 0.2),
        trackHeight: 6,
        thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 10),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: VRideColors.glass,
        elevation: 0,
        indicatorColor: VRideColors.electricBlue.withValues(alpha: 0.22),
        labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
        iconTheme: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return const IconThemeData(color: VRideColors.cyanGlow, size: 24);
          }
          return const IconThemeData(color: VRideColors.muted, size: 22);
        }),
        labelTextStyle: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return const TextStyle(
              color: VRideColors.cyanGlow,
              fontSize: 11,
              fontWeight: FontWeight.w800,
              letterSpacing: 0.3,
            );
          }
          return const TextStyle(
            color: VRideColors.muted,
            fontSize: 11,
            fontWeight: FontWeight.w600,
          );
        }),
      ),
      bottomNavigationBarTheme: BottomNavigationBarThemeData(
        backgroundColor: VRideColors.obsidian,
        selectedItemColor: VRideColors.cyanGlow,
        unselectedItemColor: VRideColors.muted,
        selectedLabelStyle: const TextStyle(fontWeight: FontWeight.w800, fontSize: 11),
        unselectedLabelStyle: const TextStyle(fontWeight: FontWeight.w500, fontSize: 11),
        type: BottomNavigationBarType.fixed,
        elevation: 12,
      ),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: VRideColors.elevated,
        contentTextStyle: const TextStyle(color: VRideColors.white, fontWeight: FontWeight.w600),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: const BorderSide(color: VRideColors.border),
        ),
        behavior: SnackBarBehavior.floating,
      ),
      bottomSheetTheme: const BottomSheetThemeData(
        backgroundColor: VRideColors.surface,
        modalBackgroundColor: VRideColors.surface,
        surfaceTintColor: Colors.transparent,
        showDragHandle: true,
        dragHandleColor: VRideColors.muted,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
        ),
      ),
    );
  }
}

