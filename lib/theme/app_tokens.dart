import 'package:flutter/material.dart';
import 'app_colors.dart';

/// Corner radii. 20 (`lg`) is the app's signature radius.
class AppRadius {
  AppRadius._();

  static const double xs = 8;
  static const double sm = 12;
  static const double md = 16;
  static const double lg = 20; // signature radius
  static const double xl = 26;
  static const double xxl = 34;
  static const double pill = 999;

  static BorderRadius get brSm => BorderRadius.circular(sm);
  static BorderRadius get brMd => BorderRadius.circular(md);
  static BorderRadius get brLg => BorderRadius.circular(lg);
  static BorderRadius get brXl => BorderRadius.circular(xl);
}

/// A consistent 4-point spacing scale.
class AppSpacing {
  AppSpacing._();

  static const double xxs = 4;
  static const double xs = 8;
  static const double sm = 12;
  static const double md = 16;
  static const double lg = 20;
  static const double xl = 24;
  static const double xxl = 32;
  static const double huge = 44;
}

/// Motion durations. Kept short and snappy for a responsive 60fps feel.
class AppDurations {
  AppDurations._();

  static const Duration instant = Duration(milliseconds: 90);
  static const Duration fast = Duration(milliseconds: 160);
  static const Duration medium = Duration(milliseconds: 260);
  static const Duration slow = Duration(milliseconds: 420);
  static const Duration cellPop = Duration(milliseconds: 240);
  static const Duration press = Duration(milliseconds: 110);
}

/// Curated easing curves.
class AppCurves {
  AppCurves._();

  /// Soft overshoot used for entrances and cell pops.
  static const Curve spring = Curves.easeOutBack;

  /// Smooth deceleration for most state transitions.
  static const Curve smooth = Curves.easeOutCubic;

  /// Material 3 "emphasized" easing — expressive but controlled.
  static const Curve emphasized = Cubic(0.2, 0.0, 0.0, 1.0);

  /// Gentle press feedback.
  static const Curve press = Curves.easeOut;
}

/// Layered, low-opacity shadows tuned per brightness. Dark theme leans on
/// hairline borders rather than heavy shadows, so its shadows stay whisper soft.
class AppShadows {
  AppShadows._();

  static List<BoxShadow> soft(Brightness b) {
    if (b == Brightness.dark) {
      return const [
        BoxShadow(
          color: Color(0x33000000),
          blurRadius: 16,
          offset: Offset(0, 6),
        ),
      ];
    }
    return const [
      BoxShadow(
        color: Color(0x0F1A2340),
        blurRadius: 18,
        offset: Offset(0, 8),
      ),
      BoxShadow(
        color: Color(0x0A1A2340),
        blurRadius: 4,
        offset: Offset(0, 1),
      ),
    ];
  }

  static List<BoxShadow> card(Brightness b) {
    if (b == Brightness.dark) {
      return const [
        BoxShadow(
          color: Color(0x40000000),
          blurRadius: 20,
          offset: Offset(0, 8),
        ),
      ];
    }
    return const [
      BoxShadow(
        color: Color(0x141A2340),
        blurRadius: 24,
        offset: Offset(0, 12),
      ),
      BoxShadow(
        color: Color(0x0A1A2340),
        blurRadius: 6,
        offset: Offset(0, 2),
      ),
    ];
  }

  /// Prominent shadow for floating controls (number pad, primary buttons).
  static List<BoxShadow> floating(Brightness b) {
    if (b == Brightness.dark) {
      return const [
        BoxShadow(
          color: Color(0x59000000),
          blurRadius: 28,
          offset: Offset(0, 14),
        ),
      ];
    }
    return const [
      BoxShadow(
        color: Color(0x1F1A2340),
        blurRadius: 30,
        offset: Offset(0, 16),
      ),
      BoxShadow(
        color: Color(0x0F1A2340),
        blurRadius: 8,
        offset: Offset(0, 3),
      ),
    ];
  }

  /// Colored glow used to make accent surfaces feel lit.
  static List<BoxShadow> glow(Color color, {double opacity = 0.35}) {
    return [
      BoxShadow(
        color: color.withValues(alpha: opacity),
        blurRadius: 22,
        offset: const Offset(0, 10),
      ),
    ];
  }
}

/// Ambient background gradients for full-screen scaffolds.
class AppGradients {
  AppGradients._();

  static LinearGradient background(Brightness b) {
    if (b == Brightness.dark) {
      return const LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [AppColors.darkBackgroundAlt, AppColors.darkBackground],
      );
    }
    return const LinearGradient(
      begin: Alignment.topCenter,
      end: Alignment.bottomCenter,
      colors: [AppColors.lightSurface, AppColors.lightBackground],
    );
  }

  static LinearGradient accent(Color color) => LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [color, Color.lerp(color, Colors.black, 0.22)!],
      );

  static LinearGradient forColor(Color color) => LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [
          color,
          Color.lerp(color, Colors.black, 0.15)!,
        ],
      );
}
