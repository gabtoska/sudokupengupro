import 'package:flutter/material.dart';
import '../theme/app_colors.dart';
import 'penguin_logo.dart';

/// Vector artwork behind every launcher icon.
///
/// [AppIconArt.background] paints the branded gradient plate with a faint
/// Sudoku grid, [AppIconArt.foreground] paints only the mascot inside Android's
/// adaptive-icon safe zone, and [AppIconPainter] combines both for platforms
/// that need a single flattened image.
class AppIconArt {
  AppIconArt._();

  /// Fraction of an adaptive icon that must stay inside the safe zone.
  static const double adaptiveSafeZone = 66 / 108;

  static void background(Canvas canvas, Size size, {double corner = 0}) {
    final rect = Rect.fromLTWH(0, 0, size.width, size.height);

    final plate = Paint()
      ..shader = const LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [Color(0xFF6E9BFF), AppColors.brandBlue, Color(0xFF3C5FD0)],
        stops: [0, 0.5, 1],
      ).createShader(rect);

    if (corner > 0) {
      canvas.drawRRect(
        RRect.fromRectAndRadius(rect, Radius.circular(corner)),
        plate,
      );
      canvas.save();
      canvas.clipRRect(
        RRect.fromRectAndRadius(rect, Radius.circular(corner)),
      );
    } else {
      canvas.drawRect(rect, plate);
      canvas.save();
    }

    // Soft light bloom in the upper-left for depth.
    canvas.drawCircle(
      Offset(size.width * 0.24, size.height * 0.18),
      size.width * 0.55,
      Paint()
        ..shader = RadialGradient(
          colors: [
            Colors.white.withValues(alpha: 0.22),
            Colors.white.withValues(alpha: 0),
          ],
        ).createShader(
          Rect.fromCircle(
            center: Offset(size.width * 0.24, size.height * 0.18),
            radius: size.width * 0.55,
          ),
        ),
    );

    // Faint 3x3 Sudoku grid so the icon reads as a puzzle app at a glance.
    final gridPaint = Paint()
      ..color = Colors.white.withValues(alpha: 0.14)
      ..style = PaintingStyle.stroke
      ..strokeWidth = size.width * 0.014
      ..strokeCap = StrokeCap.round;
    for (int i = 1; i <= 2; i++) {
      final t = i / 3;
      canvas.drawLine(
        Offset(size.width * t, size.height * 0.1),
        Offset(size.width * t, size.height * 0.9),
        gridPaint,
      );
      canvas.drawLine(
        Offset(size.width * 0.1, size.height * t),
        Offset(size.width * 0.9, size.height * t),
        gridPaint,
      );
    }

    canvas.restore();
  }

  /// Draws the mascot scaled to [scale] of the shortest edge, centred.
  static void foreground(Canvas canvas, Size size, {double scale = 0.62}) {
    final extent = size.shortestSide * scale;
    canvas.save();
    canvas.translate(
      (size.width - extent) / 2,
      (size.height - extent) / 2 + extent * 0.02,
    );
    paintPenguin(canvas, Size(extent, extent), shadow: false);
    canvas.restore();
  }
}

/// Flattened icon (background + mascot) used for iOS, web and legacy Android.
class AppIconPainter extends CustomPainter {
  /// Corner radius in pixels; 0 keeps the plate square (iOS masks it itself).
  final double corner;

  /// Extra padding so maskable/adaptive variants survive aggressive cropping.
  final double mascotScale;

  const AppIconPainter({this.corner = 0, this.mascotScale = 0.62});

  @override
  void paint(Canvas canvas, Size size) {
    AppIconArt.background(canvas, size, corner: corner);
    AppIconArt.foreground(canvas, size, scale: mascotScale);
  }

  @override
  bool shouldRepaint(covariant AppIconPainter old) =>
      corner != old.corner || mascotScale != old.mascotScale;
}
