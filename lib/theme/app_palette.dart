import 'package:flutter/material.dart';

/// Player-selectable accent palettes. Every board color is derived from the
/// accent; `test/contrast_test.dart` checks each one against WCAG AA.
enum AppPalette {
  glacier('Glacier', Color(0xFF2B5FD9), Color(0xFF82A9FF)),
  aurora('Aurora', Color(0xFF0B7560), Color(0xFF4FE0BC)),
  twilight('Twilight', Color(0xFF6446D0), Color(0xFFB5A6FF)),
  ember('Ember', Color(0xFF9C5008), Color(0xFFFFBD74)),
  berry('Berry', Color(0xFFAD2C76), Color(0xFFFF9BD2));

  final String label;
  final Color light;
  final Color dark;

  const AppPalette(this.label, this.light, this.dark);

  Color accent(Brightness b) => b == Brightness.light ? light : dark;
}

/// Board colors for the active palette and brightness.
class BoardColors extends ThemeExtension<BoardColors> {
  final Color selected;
  final Color sameNumber;
  final Color peer;
  final Color related;
  final Color userDigit;

  const BoardColors({
    required this.selected,
    required this.sameNumber,
    required this.peer,
    required this.related,
    required this.userDigit,
  });

  factory BoardColors.of(AppPalette palette, Brightness b, Color surface) {
    final accent = palette.accent(b);
    final light = b == Brightness.light;
    Color tint(double t) => Color.lerp(surface, accent, t)!;
    return BoardColors(
      selected: tint(light ? 0.22 : 0.30),
      sameNumber: tint(light ? 0.14 : 0.19),
      peer: tint(light ? 0.06 : 0.07),
      related:
          Color.lerp(surface, const Color(0xFFF5A524), light ? 0.22 : 0.18)!,
      userDigit: Color.lerp(accent, light ? Colors.black : Colors.white, 0.2)!,
    );
  }

  static BoardColors get(BuildContext context) =>
      Theme.of(context).extension<BoardColors>()!;

  @override
  BoardColors copyWith() => this;

  @override
  BoardColors lerp(BoardColors? other, double t) {
    if (other == null) return this;
    Color mix(Color a, Color b) => Color.lerp(a, b, t)!;
    return BoardColors(
      selected: mix(selected, other.selected),
      sameNumber: mix(sameNumber, other.sameNumber),
      peer: mix(peer, other.peer),
      related: mix(related, other.related),
      userDigit: mix(userDigit, other.userDigit),
    );
  }
}
