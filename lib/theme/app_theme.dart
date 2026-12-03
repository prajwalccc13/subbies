import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import 'package:subbies/models/subscription.dart';

const tabularFigures = [FontFeature.tabularFigures()];

/// Core brand tokens for Subbies (Espresso Brown, Soft Coral, Warm Cream & Apricot).
class AppBrandColors {
  static const espresso = Color(0xFF3B2820);
  static const deepEspresso = Color(0xFF1C1411);
  static const elevatedEspresso = Color(0xFF281D19);
  static const espressoInk = Color(0xFF2A1A14);

  static const softCoral = Color(0xFFF27D65);
  static const deepCoral = Color(0xFFC24F38);

  static const warmCream = Color(0xFFFDF6EE);
  static const warmIvory = Color(0xFFFFFBF7);
  static const softApricot = Color(0xFFF8E5D3);
  static const warmApricot = Color(0xFFFAD6B8);

  static const warmMocha = Color(0xFF6E564B);
  static const warmSand = Color(0xFFC9B5A8);
}

class AppTheme {
  static final ColorScheme _lightScheme = ColorScheme.fromSeed(
    seedColor: AppBrandColors.softCoral,
    brightness: Brightness.light,
  ).copyWith(
    primary: AppBrandColors.espresso,
    onPrimary: AppBrandColors.warmCream,
    primaryContainer: AppBrandColors.warmApricot,
    onPrimaryContainer: AppBrandColors.espresso,
    secondary: AppBrandColors.softCoral,
    onSecondary: AppBrandColors.espressoInk,
    secondaryContainer: AppBrandColors.softApricot,
    onSecondaryContainer: AppBrandColors.espresso,
    tertiary: AppBrandColors.deepCoral,
    onTertiary: AppBrandColors.warmIvory,
    surface: AppBrandColors.warmCream,
    onSurface: AppBrandColors.espresso,
    onSurfaceVariant: AppBrandColors.warmMocha,
    surfaceContainerLowest: AppBrandColors.warmIvory,
    surfaceContainerLow: AppBrandColors.softApricot,
    surfaceContainer: const Color(0xFFF5DEC9),
    surfaceContainerHigh: AppBrandColors.warmApricot,
    outline: const Color(0xFFBFA392),
    outlineVariant: const Color(0xFFE8D4C3),
    error: const Color(0xFFB83227),
    onError: Colors.white,
  );

  static final ColorScheme _darkScheme = ColorScheme.fromSeed(
    seedColor: AppBrandColors.softCoral,
    brightness: Brightness.dark,
  ).copyWith(
    primary: AppBrandColors.softCoral,
    onPrimary: AppBrandColors.espressoInk,
    primaryContainer: const Color(0xFF4A2B22),
    onPrimaryContainer: AppBrandColors.warmApricot,
    secondary: AppBrandColors.warmApricot,
    onSecondary: AppBrandColors.espressoInk,
    secondaryContainer: AppBrandColors.espresso,
    onSecondaryContainer: AppBrandColors.warmCream,
    tertiary: AppBrandColors.softCoral,
    onTertiary: AppBrandColors.espressoInk,
    surface: AppBrandColors.deepEspresso,
    onSurface: AppBrandColors.warmCream,
    onSurfaceVariant: AppBrandColors.warmSand,
    surfaceContainerLowest: AppBrandColors.elevatedEspresso,
    surfaceContainerLow: const Color(0xFF231915),
    surfaceContainer: const Color(0xFF32241F),
    surfaceContainerHigh: const Color(0xFF3D2C26),
    outline: AppBrandColors.warmMocha,
    outlineVariant: const Color(0xFF3D2D26),
    error: const Color(0xFFF28B82),
    onError: AppBrandColors.espressoInk,
  );

  static final ThemeData light = _build(_lightScheme);
  static final ThemeData dark = _build(_darkScheme);

  static ThemeData _build(ColorScheme colors) {
    final isDark = colors.brightness == Brightness.dark;
    final base = (isDark
            ? ThemeData.dark(useMaterial3: true)
            : ThemeData.light(useMaterial3: true))
        .copyWith(
      colorScheme: colors,
      scaffoldBackgroundColor: colors.surface,
    );

    final text = base.textTheme.apply(
      fontFamily: GoogleFonts.manrope().fontFamily,
      bodyColor: colors.onSurface,
      displayColor: colors.onSurface,
    );

    final border = OutlineInputBorder(
      borderRadius: BorderRadius.circular(12),
      borderSide: BorderSide(color: colors.outlineVariant),
    );

    final indicatorTint = AppBrandColors.softCoral.withValues(
      alpha: isDark ? 0.22 : 0.24,
    );

    return base.copyWith(
      textTheme: text,

      appBarTheme: AppBarTheme(
        backgroundColor: colors.surface,
        foregroundColor: colors.onSurface,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        titleTextStyle: text.titleLarge?.copyWith(fontWeight: FontWeight.w700),
      ),

      cardTheme: CardThemeData(
        color: colors.surfaceContainerLowest,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: BorderSide(color: colors.outlineVariant.withValues(alpha: 0.6)),
        ),
      ),

      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: isDark
            ? AppBrandColors.elevatedEspresso
            : AppBrandColors.softApricot.withValues(alpha: 0.65),
        elevation: 0,
        indicatorColor: indicatorTint,
        iconTheme: WidgetStateProperty.resolveWith((states) {
          final selected = states.contains(WidgetState.selected);
          return IconThemeData(
            color: selected
                ? (isDark ? AppBrandColors.softCoral : AppBrandColors.espresso)
                : colors.onSurfaceVariant,
          );
        }),
        labelTextStyle: WidgetStateProperty.resolveWith((states) {
          final selected = states.contains(WidgetState.selected);
          return text.labelMedium?.copyWith(
            fontWeight: selected ? FontWeight.w700 : FontWeight.w600,
            color: selected ? colors.onSurface : colors.onSurfaceVariant,
          );
        }),
      ),

      navigationRailTheme: NavigationRailThemeData(
        backgroundColor: isDark
            ? AppBrandColors.elevatedEspresso
            : AppBrandColors.softApricot.withValues(alpha: 0.55),
        indicatorColor: indicatorTint,
        selectedIconTheme: IconThemeData(
          color: isDark ? AppBrandColors.softCoral : AppBrandColors.espresso,
        ),
        unselectedIconTheme: IconThemeData(color: colors.onSurfaceVariant),
        selectedLabelTextStyle: text.labelLarge?.copyWith(
          fontWeight: FontWeight.w700,
          color: colors.onSurface,
        ),
        unselectedLabelTextStyle:
            text.labelLarge?.copyWith(color: colors.onSurfaceVariant),
      ),

      dividerTheme: DividerThemeData(
        color: colors.outlineVariant,
        thickness: 1,
        space: 1,
      ),

      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: colors.surfaceContainerLowest,
        border: border,
        enabledBorder: border,
        focusedBorder: border.copyWith(
          borderSide: const BorderSide(
            color: AppBrandColors.softCoral,
            width: 1.8,
          ),
        ),
      ),

      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: colors.primary,
          foregroundColor: colors.onPrimary,
          minimumSize: const Size.fromHeight(54),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
          textStyle: text.labelLarge?.copyWith(
            fontSize: 16,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),

      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: colors.onSurface,
          side: BorderSide(color: colors.outlineVariant),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
        ),
      ),

      chipTheme: base.chipTheme.copyWith(
        selectedColor: isDark
            ? AppBrandColors.softCoral.withValues(alpha: 0.24)
            : AppBrandColors.warmApricot,
        backgroundColor: colors.surfaceContainerLowest,
        side: BorderSide(color: colors.outlineVariant),
        labelStyle: text.labelLarge?.copyWith(color: colors.onSurface),
      ),

      segmentedButtonTheme: SegmentedButtonThemeData(
        style: SegmentedButton.styleFrom(
          selectedBackgroundColor: colors.primary,
          selectedForegroundColor: colors.onPrimary,
          foregroundColor: colors.onSurface,
          side: BorderSide(color: colors.outlineVariant),
        ),
      ),

      switchTheme: SwitchThemeData(
        thumbColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return isDark ? AppBrandColors.espressoInk : Colors.white;
          }
          return colors.onSurfaceVariant;
        }),
        trackColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return AppBrandColors.softCoral;
          }
          return colors.surfaceContainer;
        }),
      ),

      floatingActionButtonTheme: FloatingActionButtonThemeData(
        backgroundColor: AppBrandColors.softCoral,
        foregroundColor: AppBrandColors.espressoInk,
        elevation: 1,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      ),
    );
  }
}

extension CategoryColor on SubscriptionCategory {
  Color get color => switch (this) {
        SubscriptionCategory.entertainment => const Color(0xFFF27D65),
        SubscriptionCategory.music => const Color(0xFFB56576),
        SubscriptionCategory.productivity => const Color(0xFF4A7C7E),
        SubscriptionCategory.utilities => const Color(0xFF8C705F),
        SubscriptionCategory.health => const Color(0xFF5D9B74),
        SubscriptionCategory.other => const Color(0xFFD99A4E),
      };
}

extension SubscriptionColor on Subscription {
  Color get color =>
      brandColor != null ? Color(brandColor!) : category.color;
}

/// High-contrast highlight color for free trial countdowns and alerts.
Color trialColor(BuildContext context) =>
    Theme.of(context).brightness == Brightness.dark
        ? AppBrandColors.softCoral
        : AppBrandColors.deepCoral;
