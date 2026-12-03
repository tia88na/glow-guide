import 'package:material_ui/material_ui.dart';

import 'glow_colors.dart';

/// Serif for titles, as in the canvas. No font files are bundled (that would
/// need a pubspec change), so this uses the serif the phone already has:
/// Noto Serif on Android, Georgia on iOS. Close to the canvas, not identical.
const glowSerif = 'serif';
const glowSerifFallback = ['Noto Serif', 'Georgia'];

/// Soft shadow under white cards.
const glowCardShadow = [
  BoxShadow(color: Color(0x0D261D1A), blurRadius: 2, offset: Offset(0, 1)),
  BoxShadow(color: Color(0x0F261D1A), blurRadius: 20, offset: Offset(0, 8)),
];

ThemeData buildGlowTheme() {
  final scheme = ColorScheme.fromSeed(
    seedColor: GlowColors.primary,
    primary: GlowColors.primary,
    onPrimary: Colors.white,
    surface: GlowColors.background,
    onSurface: GlowColors.ink,
  );
  final base = ThemeData(colorScheme: scheme);
  final text = base.textTheme;

  // Each style starts from Material's style for the platform, so the font
  // family stays the platform's own (Roboto on Android, San Francisco on
  // iOS); only size, spacing, weight and colour follow the canvas.
  TextStyle restyle(
    TextStyle? from, {
    required double size,
    required double height,
    required Color color,
    FontWeight weight = FontWeight.w400,
    double letterSpacing = 0,
    bool serif = false,
  }) {
    return (from ?? const TextStyle()).copyWith(
      fontFamily: serif ? glowSerif : null,
      fontFamilyFallback: serif ? glowSerifFallback : null,
      fontSize: size,
      height: height,
      letterSpacing: letterSpacing,
      fontWeight: weight,
      color: color,
    );
  }

  final buttonText = restyle(
    text.labelLarge,
    size: 15,
    height: 1.3,
    weight: FontWeight.w600,
    color: GlowColors.ink,
  );
  final buttonShape =
      RoundedRectangleBorder(borderRadius: BorderRadius.circular(16));

  return base.copyWith(
    scaffoldBackgroundColor: GlowColors.background,
    textTheme: text.copyWith(
      // Screen titles.
      headlineMedium: restyle(
        text.headlineMedium,
        size: 30,
        height: 1.15,
        letterSpacing: -0.3,
        weight: FontWeight.w600,
        color: GlowColors.ink,
        serif: true,
      ),
      // Bottom sheet titles.
      titleLarge: restyle(
        text.titleLarge,
        size: 22,
        height: 1.2,
        weight: FontWeight.w600,
        color: GlowColors.ink,
        serif: true,
      ),
      // Values and card titles.
      titleMedium: restyle(
        text.titleMedium,
        size: 15.5,
        height: 1.3,
        weight: FontWeight.w600,
        color: GlowColors.ink,
      ),
      // Section headings ("Senin için").
      titleSmall: restyle(
        text.titleSmall,
        size: 13,
        height: 1.3,
        weight: FontWeight.w600,
        color: GlowColors.inkFaint,
      ),
      // Lead paragraph under a title.
      bodyLarge: restyle(
        text.bodyLarge,
        size: 15,
        height: 1.45,
        color: GlowColors.inkSoft,
      ),
      bodyMedium: restyle(
        text.bodyMedium,
        size: 14,
        height: 1.42,
        color: GlowColors.inkSoft,
      ),
      // Labels above a value.
      labelMedium: restyle(
        text.labelMedium,
        size: 12.5,
        height: 1.3,
        color: GlowColors.inkFaint,
      ),
      labelSmall: restyle(
        text.labelSmall,
        size: 11,
        height: 1.3,
        letterSpacing: 0.8,
        weight: FontWeight.w500,
        color: GlowColors.inkFaint,
      ),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        backgroundColor: GlowColors.primary,
        foregroundColor: Colors.white,
        minimumSize: const Size.fromHeight(54),
        textStyle: buttonText,
        shape: buttonShape,
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        backgroundColor: GlowColors.surface,
        foregroundColor: GlowColors.ink,
        minimumSize: const Size.fromHeight(54),
        textStyle: buttonText,
        side: const BorderSide(color: GlowColors.outlineStrong),
        shape: buttonShape,
      ),
    ),
    bottomSheetTheme: const BottomSheetThemeData(
      backgroundColor: GlowColors.background,
      showDragHandle: true,
      dragHandleColor: GlowColors.handle,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
    ),
    // Messages float, like the bottom bar of the main screens, and open
    // just above it.
    snackBarTheme: const SnackBarThemeData(
      behavior: SnackBarBehavior.floating,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.all(Radius.circular(14)),
      ),
    ),
  );
}
