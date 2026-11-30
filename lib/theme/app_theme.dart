import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import '../models/difficulty.dart';
import 'app_colors.dart';
import 'app_palette.dart';
import 'app_tokens.dart';

/// The app's custom design system. Built on Material 3 primitives but stripped
/// of the default Material look: bundled Inter typeface, iOS-style page
/// transitions, transparent chrome, 20px radii and soft, layered depth.
class AppTheme {
  AppTheme._();

  static const String fontFamily = 'Inter';

  static const _pageTransitions = PageTransitionsTheme(
    builders: {
      TargetPlatform.android: CupertinoPageTransitionsBuilder(),
      TargetPlatform.iOS: CupertinoPageTransitionsBuilder(),
      TargetPlatform.macOS: CupertinoPageTransitionsBuilder(),
      TargetPlatform.windows: CupertinoPageTransitionsBuilder(),
      TargetPlatform.linux: CupertinoPageTransitionsBuilder(),
    },
  );

  static TextStyle _font(
    double size,
    FontWeight weight,
    double spacing,
    Color color,
  ) =>
      TextStyle(
        fontFamily: fontFamily,
        fontSize: size,
        fontWeight: weight,
        letterSpacing: spacing,
        color: color,
      );

  /// Builds the text theme from Material's sizing defaults, swapping in Inter
  /// and tuning weight + tracking. Using `apply` + `copyWith` preserves each
  /// slot's font size (rebuilding the styles from scratch would drop it).
  static TextTheme _textTheme(Brightness brightness) {
    final base = (brightness == Brightness.light
            ? ThemeData.light()
            : ThemeData.dark())
        .textTheme;
    final color =
        brightness == Brightness.light ? AppColors.lightText : AppColors.darkText;

    final t = base.apply(
      fontFamily: fontFamily,
      bodyColor: color,
      displayColor: color,
    );

    return t.copyWith(
      bodyLarge: t.bodyLarge?.copyWith(letterSpacing: 0),
      bodyMedium: t.bodyMedium?.copyWith(letterSpacing: 0),
      bodySmall: t.bodySmall?.copyWith(letterSpacing: 0),
      labelMedium: t.labelMedium?.copyWith(letterSpacing: 0),
      displayLarge:
          t.displayLarge?.copyWith(fontWeight: FontWeight.w800, letterSpacing: -1.0),
      displayMedium:
          t.displayMedium?.copyWith(fontWeight: FontWeight.w800, letterSpacing: -0.8),
      displaySmall:
          t.displaySmall?.copyWith(fontWeight: FontWeight.w700, letterSpacing: -0.6),
      headlineLarge:
          t.headlineLarge?.copyWith(fontWeight: FontWeight.w700, letterSpacing: -0.6),
      headlineMedium:
          t.headlineMedium?.copyWith(fontWeight: FontWeight.w700, letterSpacing: -0.5),
      headlineSmall:
          t.headlineSmall?.copyWith(fontWeight: FontWeight.w700, letterSpacing: -0.4),
      titleLarge:
          t.titleLarge?.copyWith(fontWeight: FontWeight.w700, letterSpacing: -0.3),
      titleMedium:
          t.titleMedium?.copyWith(fontWeight: FontWeight.w600, letterSpacing: -0.2),
      titleSmall:
          t.titleSmall?.copyWith(fontWeight: FontWeight.w600, letterSpacing: -0.1),
    );
  }

  static ThemeData build(Brightness brightness, AppPalette palette) {
    final isLight = brightness == Brightness.light;
    final primary = palette.accent(brightness);
    final surface = isLight ? AppColors.lightSurface : AppColors.darkSurface;
    final background =
        isLight ? AppColors.lightBackground : AppColors.darkBackground;
    final text = isLight ? AppColors.lightText : AppColors.darkText;
    final textSecondary =
        isLight ? AppColors.lightTextSecondary : AppColors.darkTextSecondary;
    final error = isLight ? AppColors.lightError : AppColors.darkError;
    final textTheme = _textTheme(brightness);

    return ThemeData(
      useMaterial3: true,
      extensions: [BoardColors.of(palette, brightness, surface)],
      brightness: brightness,
      fontFamily: fontFamily,
      scaffoldBackgroundColor: background,
      splashFactory: NoSplash.splashFactory,
      highlightColor: primary.withValues(alpha: 0.06),
      pageTransitionsTheme: _pageTransitions,
      textTheme: textTheme,
      colorScheme: ColorScheme(
        brightness: brightness,
        primary: primary,
        onPrimary: isLight ? Colors.white : AppColors.darkBackground,
        primaryContainer:
            Color.lerp(surface, primary, isLight ? 0.13 : 0.24)!,
        onPrimaryContainer: text,
        secondary: primary,
        // Selected chips and segments follow the palette.
        secondaryContainer:
            Color.lerp(surface, primary, isLight ? 0.16 : 0.28)!,
        onSecondaryContainer: text,
        onSecondary: isLight ? Colors.white : AppColors.darkBackground,
        surface: surface,
        onSurface: text,
        surfaceContainerHighest:
            isLight ? AppColors.lightSurfaceAlt : AppColors.darkSurfaceAlt,
        onSurfaceVariant: textSecondary,
        outline: isLight ? AppColors.lightBorder : AppColors.darkBorder,
        outlineVariant: isLight ? AppColors.lightDivider : AppColors.darkDivider,
        error: error,
        onError: isLight ? Colors.white : AppColors.darkBackground,
        errorContainer:
            isLight ? AppColors.lightErrorContainer : AppColors.darkErrorContainer,
        onErrorContainer: error,
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: Colors.transparent,
        surfaceTintColor: Colors.transparent,
        foregroundColor: text,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: true,
        titleTextStyle: _font(18, FontWeight.w700, -0.3, text),
      ),
      cardTheme: CardThemeData(
        color: surface,
        elevation: 0,
        shape: RoundedRectangleBorder(borderRadius: AppRadius.brLg),
        margin: EdgeInsets.zero,
        clipBehavior: Clip.antiAlias,
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: primary,
          foregroundColor: isLight ? Colors.white : AppColors.darkBackground,
          elevation: 0,
          shadowColor: Colors.transparent,
          shape: RoundedRectangleBorder(borderRadius: AppRadius.brMd),
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
          textStyle: _font(16, FontWeight.w700, -0.2, Colors.white),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          shape: RoundedRectangleBorder(borderRadius: AppRadius.brMd),
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
          textStyle: _font(15, FontWeight.w700, -0.1, Colors.white),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: primary,
          textStyle: _font(15, FontWeight.w600, 0, primary),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: primary,
          side: BorderSide(color: primary.withValues(alpha: 0.35)),
          shape: RoundedRectangleBorder(borderRadius: AppRadius.brMd),
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
          textStyle: _font(16, FontWeight.w700, 0, primary),
        ),
      ),
      dividerTheme: DividerThemeData(
        color: isLight ? AppColors.lightDivider : AppColors.darkDivider,
        thickness: 1,
        space: 1,
      ),
      sliderTheme: SliderThemeData(
        activeTrackColor: primary,
        inactiveTrackColor: primary.withValues(alpha: 0.15),
        thumbColor: Colors.white,
        overlayColor: primary.withValues(alpha: 0.12),
        trackHeight: 6,
        trackShape: const RoundedRectSliderTrackShape(),
      ),
      switchTheme: SwitchThemeData(
        thumbColor: WidgetStateProperty.all(Colors.white),
        trackColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) return primary;
          return isLight ? const Color(0xFF8D96A8) : const Color(0xFF5A6377);
        }),
        trackOutlineColor: WidgetStateProperty.all(Colors.transparent),
      ),
      listTileTheme: ListTileThemeData(
        textColor: text,
        iconColor: primary,
        titleTextStyle: _font(16, FontWeight.w600, -0.2, text),
        subtitleTextStyle: _font(13, FontWeight.w500, 0, textSecondary),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: surface,
        elevation: 0,
        shape: RoundedRectangleBorder(borderRadius: AppRadius.brXl),
        titleTextStyle: _font(19, FontWeight.w700, -0.3, text),
        contentTextStyle: _font(15, FontWeight.w500, 0, textSecondary)
            .copyWith(height: 1.4),
      ),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: isLight ? AppColors.lightText : AppColors.darkSurfaceAlt,
        contentTextStyle: _font(14, FontWeight.w600, 0,
            isLight ? Colors.white : AppColors.darkText),
        behavior: SnackBarBehavior.floating,
        elevation: 0,
        shape: RoundedRectangleBorder(borderRadius: AppRadius.brMd),
      ),
      dropdownMenuTheme: DropdownMenuThemeData(
        menuStyle: MenuStyle(
          backgroundColor: WidgetStateProperty.all(surface),
          shape: WidgetStateProperty.all(
            RoundedRectangleBorder(borderRadius: AppRadius.brMd),
          ),
        ),
      ),
    );
  }

  static ThemeData get light => build(Brightness.light, AppPalette.glacier);
  static ThemeData get dark => build(Brightness.dark, AppPalette.glacier);

  // ── Brightness-based accessors used by grid & cell widgets ───────────────
  static bool _isLight(Brightness b) => b == Brightness.light;

  static Color background(Brightness b) =>
      _isLight(b) ? AppColors.lightBackground : AppColors.darkBackground;

  static Color surface(Brightness b) =>
      _isLight(b) ? AppColors.lightSurface : AppColors.darkSurface;

  static Color surfaceAlt(Brightness b) =>
      _isLight(b) ? AppColors.lightSurfaceAlt : AppColors.darkSurfaceAlt;

  static Color border(Brightness b) =>
      _isLight(b) ? AppColors.lightBorder : AppColors.darkBorder;

  static Color textSecondary(Brightness b) =>
      _isLight(b) ? AppColors.lightTextSecondary : AppColors.darkTextSecondary;

  static Color textTertiary(Brightness b) =>
      _isLight(b) ? AppColors.lightTextTertiary : AppColors.darkTextTertiary;

  static Color gridBackground(Brightness b) => surface(b);

  static Color gridThickDivider(Brightness b) =>
      _isLight(b) ? AppColors.lightGridThick : AppColors.darkGridThick;

  static Color gridThinDivider(Brightness b) =>
      _isLight(b) ? AppColors.lightGridThin : AppColors.darkGridThin;

  static Color errorCellColor(Brightness b) =>
      _isLight(b) ? AppColors.lightErrorContainer : AppColors.darkErrorContainer;

  static Color givenNumberColor(Brightness b) =>
      _isLight(b) ? AppColors.lightGivenNumber : AppColors.darkGivenNumber;

  static Color noteNumberColor(Brightness b) =>
      _isLight(b) ? AppColors.lightNoteNumber : AppColors.darkNoteNumber;

  static Color errorNumberColor(Brightness b) =>
      _isLight(b) ? AppColors.lightError : AppColors.darkError;

  static Color successColor(Brightness b) =>
      _isLight(b) ? AppColors.lightSuccess : AppColors.darkSuccess;

  /// Difficulty hue that stays readable on the theme's surfaces.
  static Color difficulty(Difficulty d, Brightness b) {
    final base = switch (d) {
      Difficulty.easy => AppColors.diffEasy,
      Difficulty.medium => AppColors.diffMedium,
      Difficulty.hard => AppColors.diffHard,
      Difficulty.expert => AppColors.diffExpert,
    };
    return _isLight(b) ? base : Color.lerp(base, Colors.white, 0.45)!;
  }
}
