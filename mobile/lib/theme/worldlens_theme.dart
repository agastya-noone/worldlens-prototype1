import 'package:google_fonts/google_fonts.dart';
import 'package:material_ui/material_ui.dart';

import 'worldlens_colors.dart';

/// Typography styles matching the WorldLens React prototype:
/// - Display: Bricolage Grotesque (500, 600, 700)
/// - Body/UI: Plus Jakarta Sans (400, 500, 600, 700)
/// - Mono/Metadata: JetBrains Mono (400, 500) with tabular figures
abstract final class WorldLensTypography {
  static TextStyle display({
    double size = 28,
    FontWeight weight = FontWeight.w600,
    Color color = WorldLensColors.warmWhite,
    double height = 1.1,
    double letterSpacing = -0.025,
  }) {
    return GoogleFonts.bricolageGrotesque(
      fontSize: size,
      fontWeight: weight,
      color: color,
      height: height,
      letterSpacing: size * letterSpacing,
    );
  }

  static TextStyle body({
    double size = 14,
    FontWeight weight = FontWeight.w400,
    Color color = WorldLensColors.warmWhite,
    double height = 1.5,
    double letterSpacing = 0,
  }) {
    return GoogleFonts.plusJakartaSans(
      fontSize: size,
      fontWeight: weight,
      color: color,
      height: height,
      letterSpacing: letterSpacing,
    );
  }

  static TextStyle mono({
    double size = 12,
    FontWeight weight = FontWeight.w400,
    Color color = WorldLensColors.stone,
    double height = 1.3,
    double letterSpacing = 0,
  }) {
    return GoogleFonts.jetBrainsMono(
      fontSize: size,
      fontWeight: weight,
      color: color,
      height: height,
      letterSpacing: letterSpacing,
      fontFeatures: const [FontFeature.tabularFigures()],
    );
  }
}

/// Centralized dark ThemeData configuration for WorldLens.
abstract final class WorldLensTheme {
  static ThemeData get dark {
    final colorScheme = const ColorScheme.dark(
      brightness: Brightness.dark,
      primary: WorldLensColors.limePulse,
      onPrimary: WorldLensColors.obsidian,
      secondary: WorldLensColors.elevated,
      onSecondary: WorldLensColors.warmWhite,
      surface: WorldLensColors.charcoal,
      onSurface: WorldLensColors.warmWhite,
      error: WorldLensColors.error,
      onError: WorldLensColors.obsidian,
      outline: WorldLensColors.borderDefault,
    );

    final textTheme = TextTheme(
      displayLarge: WorldLensTypography.display(
        size: 38,
        weight: FontWeight.w600,
        height: 1.03,
        letterSpacing: -0.03,
      ),
      displayMedium: WorldLensTypography.display(
        size: 30,
        weight: FontWeight.w600,
        height: 1.1,
        letterSpacing: -0.025,
      ),
      headlineMedium: WorldLensTypography.display(
        size: 28,
        weight: FontWeight.w600,
        height: 1.1,
        letterSpacing: -0.025,
      ),
      headlineSmall: WorldLensTypography.display(
        size: 20,
        weight: FontWeight.w600,
        height: 1.2,
        letterSpacing: -0.02,
      ),
      titleLarge: WorldLensTypography.display(
        size: 18,
        weight: FontWeight.w600,
        height: 1.25,
      ),
      titleMedium: WorldLensTypography.display(
        size: 16,
        weight: FontWeight.w600,
        height: 1.3,
      ),
      titleSmall: WorldLensTypography.body(
        size: 14,
        weight: FontWeight.w600,
        height: 1.35,
      ),
      bodyLarge: WorldLensTypography.body(
        size: 15,
        color: WorldLensColors.bodyText,
        height: 1.65,
      ),
      bodyMedium: WorldLensTypography.body(
        size: 14,
        color: WorldLensColors.stone,
        height: 1.5,
      ),
      bodySmall: WorldLensTypography.body(
        size: 12,
        color: WorldLensColors.muted,
        height: 1.4,
      ),
      labelLarge: WorldLensTypography.body(
        size: 14,
        weight: FontWeight.w600,
        color: WorldLensColors.obsidian,
      ),
      labelMedium: WorldLensTypography.mono(
        size: 12,
        weight: FontWeight.w500,
        color: WorldLensColors.stone,
      ),
      labelSmall: WorldLensTypography.mono(
        size: 11,
        weight: FontWeight.w400,
        color: WorldLensColors.stone,
      ),
    );

    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: WorldLensColors.obsidian,
      canvasColor: WorldLensColors.obsidian,
      textTheme: textTheme,
      splashFactory: InkSparkle.splashFactory,
      dividerTheme: const DividerThemeData(
        color: WorldLensColors.borderStrong,
        thickness: 1,
        space: 1,
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: Colors.transparent,
        foregroundColor: WorldLensColors.warmWhite,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: true,
        titleTextStyle: WorldLensTypography.display(
          size: 16,
          weight: FontWeight.w600,
        ),
      ),
      cardTheme: CardThemeData(
        color: WorldLensColors.charcoal,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(24),
          side: const BorderSide(
            color: WorldLensColors.borderDefault,
            width: 1,
          ),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: WorldLensColors.surfaceInput,
        hintStyle: WorldLensTypography.body(
          size: 14,
          color: WorldLensColors.muted,
        ),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 14,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: WorldLensColors.borderStrong),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: WorldLensColors.borderStrong),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(
            color: WorldLensColors.limePulse.withValues(alpha: 0.6),
          ),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: WorldLensColors.error),
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: WorldLensColors.limePulse,
          foregroundColor: WorldLensColors.obsidian,
          elevation: 0,
          minimumSize: const Size.fromHeight(48),
          textStyle: WorldLensTypography.body(
            size: 14,
            weight: FontWeight.w600,
            color: WorldLensColors.obsidian,
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
        ),
      ),
      textSelectionTheme: const TextSelectionThemeData(
        cursorColor: WorldLensColors.limePulse,
        selectionColor: WorldLensColors.limePulse,
        selectionHandleColor: WorldLensColors.limePulse,
      ),
    );
  }
}
