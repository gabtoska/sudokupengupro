import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'app_colors.dart';

class AppTheme {
  AppTheme._();

  static ThemeData get light => ThemeData(
        useMaterial3: true,
        brightness: Brightness.light,
        colorScheme: const ColorScheme.light(
          primary: AppColors.lightPrimary,
          onPrimary: Colors.white,
          primaryContainer: AppColors.lightPrimaryContainer,
          onPrimaryContainer: AppColors.lightText,
          secondary: AppColors.lightSecondary,
          onSecondary: Colors.white,
          surface: AppColors.lightSurface,
          onSurface: AppColors.lightText,
          error: AppColors.lightError,
          onError: Colors.white,
          errorContainer: AppColors.lightErrorContainer,
          onErrorContainer: AppColors.lightError,
        ),
        scaffoldBackgroundColor: AppColors.lightBackground,
        textTheme: GoogleFonts.poppinsTextTheme(ThemeData.light().textTheme).apply(
          bodyColor: AppColors.lightText,
          displayColor: AppColors.lightText,
        ),
        appBarTheme: AppBarTheme(
          backgroundColor: AppColors.lightBackground,
          foregroundColor: AppColors.lightText,
          elevation: 0,
          scrolledUnderElevation: 0,
          centerTitle: true,
          titleTextStyle: GoogleFonts.poppins(
            fontSize: 20,
            fontWeight: FontWeight.w600,
            color: AppColors.lightText,
          ),
        ),
        cardTheme: CardThemeData(
          color: AppColors.lightCard,
          elevation: 2,
          shadowColor: const Color(0xFF2E3440).withValues(alpha:0.08),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          margin: EdgeInsets.zero,
        ),
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            backgroundColor: AppColors.lightPrimary,
            foregroundColor: Colors.white,
            elevation: 2,
            shadowColor: AppColors.lightPrimary.withValues(alpha:0.3),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14),
            ),
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
            textStyle: GoogleFonts.poppins(
              fontSize: 16,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
        textButtonTheme: TextButtonThemeData(
          style: TextButton.styleFrom(
            foregroundColor: AppColors.lightPrimary,
            textStyle: GoogleFonts.poppins(
              fontSize: 15,
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
        outlinedButtonTheme: OutlinedButtonThemeData(
          style: OutlinedButton.styleFrom(
            foregroundColor: AppColors.lightPrimary,
            side: BorderSide(color: AppColors.lightPrimary.withValues(alpha:0.4)),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14),
            ),
            textStyle: GoogleFonts.poppins(
              fontSize: 16,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
        dividerTheme: DividerThemeData(
          color: AppColors.lightDivider,
          thickness: 1,
          space: 1,
        ),
        sliderTheme: SliderThemeData(
          activeTrackColor: AppColors.lightPrimary,
          inactiveTrackColor: AppColors.lightPrimary.withValues(alpha:0.2),
          thumbColor: AppColors.lightPrimary,
          overlayColor: AppColors.lightPrimary.withValues(alpha:0.1),
          trackHeight: 4,
        ),
        switchTheme: SwitchThemeData(
          thumbColor: WidgetStateProperty.resolveWith((states) {
            if (states.contains(WidgetState.selected)) {
              return Colors.white;
            }
            return Colors.white;
          }),
          trackColor: WidgetStateProperty.resolveWith((states) {
            if (states.contains(WidgetState.selected)) {
              return AppColors.lightPrimary;
            }
            return AppColors.lightDivider;
          }),
        ),
        listTileTheme: ListTileThemeData(
          textColor: AppColors.lightText,
          iconColor: AppColors.lightPrimary,
          titleTextStyle: GoogleFonts.poppins(
            fontSize: 16,
            fontWeight: FontWeight.w500,
            color: AppColors.lightText,
          ),
        ),
        dialogTheme: DialogThemeData(
          backgroundColor: AppColors.lightSurface,
          elevation: 4,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          titleTextStyle: GoogleFonts.poppins(
            fontSize: 20,
            fontWeight: FontWeight.w600,
            color: AppColors.lightText,
          ),
          contentTextStyle: GoogleFonts.poppins(
            fontSize: 15,
            color: AppColors.lightTextSecondary,
          ),
        ),
        snackBarTheme: SnackBarThemeData(
          backgroundColor: AppColors.lightText,
          contentTextStyle: GoogleFonts.poppins(
            color: Colors.white,
            fontSize: 14,
          ),
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      );

  static ThemeData get dark => ThemeData(
        useMaterial3: true,
        brightness: Brightness.dark,
        colorScheme: const ColorScheme.dark(
          primary: AppColors.darkPrimary,
          onPrimary: AppColors.darkBackground,
          primaryContainer: AppColors.darkPrimaryContainer,
          onPrimaryContainer: AppColors.darkText,
          secondary: AppColors.darkSecondary,
          onSecondary: AppColors.darkBackground,
          surface: AppColors.darkSurface,
          onSurface: AppColors.darkText,
          error: AppColors.darkError,
          onError: AppColors.darkBackground,
          errorContainer: AppColors.darkErrorContainer,
          onErrorContainer: AppColors.darkError,
        ),
        scaffoldBackgroundColor: AppColors.darkBackground,
        textTheme: GoogleFonts.poppinsTextTheme(ThemeData.dark().textTheme).apply(
          bodyColor: AppColors.darkText,
          displayColor: AppColors.darkText,
        ),
        appBarTheme: AppBarTheme(
          backgroundColor: AppColors.darkBackground,
          foregroundColor: AppColors.darkText,
          elevation: 0,
          scrolledUnderElevation: 0,
          centerTitle: true,
          titleTextStyle: GoogleFonts.poppins(
            fontSize: 20,
            fontWeight: FontWeight.w600,
            color: AppColors.darkText,
          ),
        ),
        cardTheme: CardThemeData(
          color: AppColors.darkCard,
          elevation: 2,
          shadowColor: Colors.black.withValues(alpha:0.3),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          margin: EdgeInsets.zero,
        ),
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            backgroundColor: AppColors.darkPrimary,
            foregroundColor: AppColors.darkBackground,
            elevation: 2,
            shadowColor: AppColors.darkPrimary.withValues(alpha:0.3),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14),
            ),
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
            textStyle: GoogleFonts.poppins(
              fontSize: 16,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
        textButtonTheme: TextButtonThemeData(
          style: TextButton.styleFrom(
            foregroundColor: AppColors.darkPrimary,
            textStyle: GoogleFonts.poppins(
              fontSize: 15,
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
        outlinedButtonTheme: OutlinedButtonThemeData(
          style: OutlinedButton.styleFrom(
            foregroundColor: AppColors.darkPrimary,
            side: BorderSide(color: AppColors.darkPrimary.withValues(alpha:0.4)),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14),
            ),
            textStyle: GoogleFonts.poppins(
              fontSize: 16,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
        dividerTheme: DividerThemeData(
          color: AppColors.darkDivider,
          thickness: 1,
          space: 1,
        ),
        sliderTheme: SliderThemeData(
          activeTrackColor: AppColors.darkPrimary,
          inactiveTrackColor: AppColors.darkPrimary.withValues(alpha:0.2),
          thumbColor: AppColors.darkPrimary,
          overlayColor: AppColors.darkPrimary.withValues(alpha:0.1),
          trackHeight: 4,
        ),
        switchTheme: SwitchThemeData(
          thumbColor: WidgetStateProperty.resolveWith((states) {
            if (states.contains(WidgetState.selected)) {
              return AppColors.darkBackground;
            }
            return AppColors.darkBackground;
          }),
          trackColor: WidgetStateProperty.resolveWith((states) {
            if (states.contains(WidgetState.selected)) {
              return AppColors.darkPrimary;
            }
            return AppColors.darkDivider;
          }),
        ),
        listTileTheme: ListTileThemeData(
          textColor: AppColors.darkText,
          iconColor: AppColors.darkPrimary,
          titleTextStyle: GoogleFonts.poppins(
            fontSize: 16,
            fontWeight: FontWeight.w500,
            color: AppColors.darkText,
          ),
        ),
        dialogTheme: DialogThemeData(
          backgroundColor: AppColors.darkSurface,
          elevation: 4,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          titleTextStyle: GoogleFonts.poppins(
            fontSize: 20,
            fontWeight: FontWeight.w600,
            color: AppColors.darkText,
          ),
          contentTextStyle: GoogleFonts.poppins(
            fontSize: 15,
            color: AppColors.darkTextSecondary,
          ),
        ),
        snackBarTheme: SnackBarThemeData(
          backgroundColor: AppColors.darkSurface,
          contentTextStyle: GoogleFonts.poppins(
            color: AppColors.darkText,
            fontSize: 14,
          ),
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      );

  // Grid-specific colors based on brightness
  static Color gridBackground(Brightness brightness) =>
      brightness == Brightness.light ? AppColors.lightSurface : AppColors.darkSurface;

  static Color gridThickDivider(Brightness brightness) =>
      brightness == Brightness.light ? AppColors.lightText : AppColors.darkText;

  static Color gridThinDivider(Brightness brightness) =>
      brightness == Brightness.light ? AppColors.lightDivider : AppColors.darkDivider;

  static Color selectedCellColor(Brightness brightness) =>
      brightness == Brightness.light ? AppColors.lightSelectedCell : AppColors.darkSelectedCell;

  static Color sameNumberCellColor(Brightness brightness) =>
      brightness == Brightness.light ? AppColors.lightSameNumberCell : AppColors.darkSameNumberCell;

  static Color peerCellColor(Brightness brightness) =>
      brightness == Brightness.light ? AppColors.lightPeerCell : AppColors.darkPeerCell;

  static Color errorCellColor(Brightness brightness) =>
      brightness == Brightness.light ? AppColors.lightErrorContainer : AppColors.darkErrorContainer;

  static Color givenNumberColor(Brightness brightness) =>
      brightness == Brightness.light ? AppColors.lightGivenNumber : AppColors.darkGivenNumber;

  static Color userNumberColor(Brightness brightness) =>
      brightness == Brightness.light ? AppColors.lightUserNumber : AppColors.darkUserNumber;

  static Color noteNumberColor(Brightness brightness) =>
      brightness == Brightness.light ? AppColors.lightNoteNumber : AppColors.darkNoteNumber;

  static Color errorNumberColor(Brightness brightness) =>
      brightness == Brightness.light ? AppColors.lightError : AppColors.darkError;
}
