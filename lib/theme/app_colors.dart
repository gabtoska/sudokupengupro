import 'package:flutter/material.dart';

/// Premium color palette for Sudoku Pingu Pro.
///
/// Two carefully tuned sets — a soft, airy light theme and a deep, near-black
/// dark theme — plus a shared set of brand and semantic accents. Values are
/// hand-picked for AA contrast and an iOS-native, "featured on the App Store"
/// feel.
class AppColors {
  AppColors._();

  // ── Brand + semantic accents (shared across themes) ──────────────────────
  static const Color brandBlue = Color(0xFF4C7DF0);
  static const Color brandBlueDark = Color(0xFF6E9BFF);
  static const Color brandMint = Color(0xFF25C29A);
  static const Color brandMintDark = Color(0xFF4FE0BC);
  static const Color brandAmber = Color(0xFFF5A524);
  static const Color brandCoral = Color(0xFFF26D6D);
  static const Color brandCoralDark = Color(0xFFFF8A8A);
  static const Color brandViolet = Color(0xFF9B8CFF);

  // Difficulty hues (used by cards, dots, badges).
  static const Color diffEasy = Color(0xFF25C29A);
  static const Color diffMedium = Color(0xFF4C7DF0);
  static const Color diffHard = Color(0xFFF5A524);
  static const Color diffExpert = Color(0xFFF26D6D);

  // ── Light theme ──────────────────────────────────────────────────────────
  static const Color lightBackground = Color(0xFFF1F3F9);
  static const Color lightBackgroundAlt = Color(0xFFE7EBF5);
  static const Color lightSurface = Color(0xFFFFFFFF);
  static const Color lightSurfaceAlt = Color(0xFFF7F8FC);
  static const Color lightCard = Color(0xFFFFFFFF);
  static const Color lightPrimary = brandBlue;
  static const Color lightPrimaryContainer = Color(0xFFDCE7FD);
  static const Color lightSecondary = brandMint;
  static const Color lightText = Color(0xFF11151F);
  static const Color lightTextSecondary = Color(0xFF69707F);
  static const Color lightTextTertiary = Color(0xFFA2A8B6);
  static const Color lightError = brandCoral;
  static const Color lightErrorContainer = Color(0xFFFCE3E3);
  static const Color lightSuccess = brandMint;
  static const Color lightBorder = Color(0xFFE6E9F1);
  static const Color lightDivider = Color(0xFFEDEFF5);

  // Grid + cell states (light)
  static const Color lightGridThin = Color(0xFFE4E7F0);
  static const Color lightGridThick = Color(0xFFB6BDCC);
  static const Color lightSelectedCell = Color(0xFFC9D9FB);
  static const Color lightSameNumberCell = Color(0xFFDFE9FC);
  static const Color lightPeerCell = Color(0xFFEDF1FA);
  static const Color lightGivenNumber = Color(0xFF11151F);
  static const Color lightUserNumber = brandBlue;
  static const Color lightNoteNumber = Color(0xFF9198A8);

  // ── Dark theme (premium near-black) ──────────────────────────────────────
  static const Color darkBackground = Color(0xFF0B0C11);
  static const Color darkBackgroundAlt = Color(0xFF12141D);
  static const Color darkSurface = Color(0xFF161922);
  static const Color darkSurfaceAlt = Color(0xFF1D212C);
  static const Color darkCard = Color(0xFF161922);
  static const Color darkPrimary = brandBlueDark;
  static const Color darkPrimaryContainer = Color(0xFF243156);
  static const Color darkSecondary = brandMintDark;
  static const Color darkText = Color(0xFFEDEFF5);
  static const Color darkTextSecondary = Color(0xFF9AA1B2);
  static const Color darkTextTertiary = Color(0xFF616779);
  static const Color darkError = brandCoralDark;
  static const Color darkErrorContainer = Color(0xFF3B2328);
  static const Color darkSuccess = brandMintDark;
  static const Color darkBorder = Color(0xFF262A35);
  static const Color darkDivider = Color(0xFF222630);

  // Grid + cell states (dark)
  static const Color darkGridThin = Color(0xFF262A35);
  static const Color darkGridThick = Color(0xFF3B4150);
  static const Color darkSelectedCell = Color(0xFF2C3B63);
  static const Color darkSameNumberCell = Color(0xFF222C44);
  static const Color darkPeerCell = Color(0xFF1A1E29);
  static const Color darkGivenNumber = Color(0xFFEDEFF5);
  static const Color darkUserNumber = brandBlueDark;
  static const Color darkNoteNumber = Color(0xFF7E869A);

  // ── Penguin mascot ───────────────────────────────────────────────────────
  static const Color penguinBody = Color(0xFF2E3446);
  static const Color penguinBodyDark = Color(0xFF1E2331);
  static const Color penguinBodyLight = Color(0xFF454D66);
  static const Color penguinBelly = Color(0xFFFFFFFF);
  static const Color penguinBellyShade = Color(0xFFEDF1FA);
  static const Color penguinBeak = Color(0xFFFFB43C);
  static const Color penguinBeakDark = Color(0xFFE08A12);
  static const Color penguinFeet = Color(0xFFF5A524);
  static const Color penguinCheek = Color(0xFFFF8FA3);
  static const Color penguinScarf = Color(0xFFFF7A85);
  static const Color penguinScarfDark = Color(0xFFD9505F);
  static const Color penguinHat = Color(0xFF3E7A6E);
  static const Color penguinHatDark = Color(0xFF2E6058);
  static const Color penguinHatLight = Color(0xFF4F9184);
  static const Color penguinPompom = Color(0xFFE84C4C);
  static const Color penguinPompomShade = Color(0xFFC13636);
  static const Color penguinAccent = brandBlue;
}
