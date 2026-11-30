import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sudokupengupro/models/difficulty.dart';
import 'package:sudokupengupro/theme/app_palette.dart';
import 'package:sudokupengupro/theme/app_theme.dart';

double contrast(Color a, Color b) {
  final x = a.computeLuminance(), y = b.computeLuminance();
  return (max(x, y) + 0.05) / (min(x, y) + 0.05);
}

/// WCAG AA: 4.5:1 for text, 3:1 for meaningful graphics.
void main() {
  for (final p in AppPalette.values) {
    for (final b in Brightness.values) {
      test('${p.label} ${b.name} meets AA', () {
        final theme = AppTheme.build(b, p);
        final board = theme.extension<BoardColors>()!;
        final surface = AppTheme.surface(b);
        void text(String name, Color fg, Color bg) =>
            expect(contrast(fg, bg), greaterThanOrEqualTo(4.5), reason: name);

        for (final (name, bg) in [
          ('surface', surface),
          ('peer', board.peer),
          ('same', board.sameNumber),
          ('selected', board.selected),
          ('related', board.related),
        ]) {
          text('digit on $name', board.userDigit, bg);
          text('given on $name', AppTheme.givenNumberColor(b), bg);
          text('note on $name', AppTheme.noteNumberColor(b), bg);
        }
        text('error', AppTheme.errorNumberColor(b), AppTheme.errorCellColor(b));
        for (final bg in [surface, AppTheme.background(b)]) {
          text('secondary', AppTheme.textSecondary(b), bg);
          text('tertiary', AppTheme.textTertiary(b), bg);
          text('accent', theme.colorScheme.primary, bg);
        }
        text('button', theme.colorScheme.onPrimary, theme.colorScheme.primary);
        for (final d in Difficulty.values) {
          text(d.name, AppTheme.difficulty(d, b), surface);
        }
        expect(contrast(AppTheme.gridThickDivider(b), surface),
            greaterThanOrEqualTo(3));
      });
    }
  }
}
