import 'package:flutter/material.dart';
import '../theme/app_colors.dart';
import '../theme/layout.dart';

class PenguinLogo extends StatelessWidget {
  final double size;
  final bool animated;
  final bool happy;

  /// Draws a luminous circular medallion behind the mascot so the dark-bodied
  /// penguin reads crisply on both light and dark themes.
  final bool backdrop;

  const PenguinLogo({
    super.key,
    this.size = 120,
    this.animated = false,
    this.happy = false,
    this.backdrop = true,
  });

  @override
  Widget build(BuildContext context) {
    final penguin = animated
        ? _AnimatedPenguin(size: size * 0.72, happy: happy)
        : SizedBox(
            width: size * 0.72,
            height: size * 0.72,
            child: CustomPaint(painter: _PenguinPainter(happy: happy)),
          );

    if (!backdrop) {
      return SizedBox(width: size, height: size, child: Center(child: penguin));
    }

    final accent = Theme.of(context).colorScheme.primary;
    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: const RadialGradient(
          center: Alignment(-0.2, -0.35),
          radius: 0.95,
          colors: [Color(0xFFFFFFFF), Color(0xFFE8EDF8)],
        ),
        boxShadow: [
          BoxShadow(
            color: accent.withValues(alpha: 0.28),
            blurRadius: size * 0.24,
            offset: Offset(0, size * 0.08),
          ),
          BoxShadow(
            color: const Color(0x1A1A2340),
            blurRadius: size * 0.12,
            offset: Offset(0, size * 0.03),
          ),
        ],
      ),
      child: penguin,
    );
  }
}

class _AnimatedPenguin extends StatefulWidget {
  final double size;
  final bool happy;

  const _AnimatedPenguin({required this.size, required this.happy});

  @override
  State<_AnimatedPenguin> createState() => _AnimatedPenguinState();
}

class _AnimatedPenguinState extends State<_AnimatedPenguin>
    with TickerProviderStateMixin {
  late final AnimationController _bobController = AnimationController(
    duration: const Duration(milliseconds: 2200),
    vsync: this,
  );

  late final Animation<double> _bob = CurvedAnimation(
    parent: _bobController,
    curve: Curves.easeInOutSine,
  );

  late final AnimationController _blinkController = AnimationController(
    duration: const Duration(milliseconds: 3400),
    vsync: this,
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (reduceMotion(context)) {
      _bobController.value = 0.5;
      _blinkController.value = 0;
    } else if (!_bobController.isAnimating) {
      _bobController.repeat(reverse: true);
      _blinkController.repeat();
    }
  }

  @override
  void dispose() {
    _bobController.dispose();
    _blinkController.dispose();
    super.dispose();
  }

  /// Eyes stay wide open for most of the loop, then snap shut for a beat.
  double _blinkAmount(double t) {
    const openUntil = 0.9;
    if (t < openUntil) return 0;
    final local = (t - openUntil) / (1 - openUntil);
    return local < 0.5 ? local * 2 : (1 - local) * 2;
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: Listenable.merge([_bob, _blinkController]),
      builder: (context, _) {
        final bob = _bob.value;
        return Transform.translate(
          offset: Offset(0, -widget.size * 0.04 * bob),
          child: Transform.rotate(
            angle: (bob - 0.5) * 0.07,
            child: SizedBox(
              width: widget.size,
              height: widget.size,
              child: CustomPaint(
                painter: _PenguinPainter(
                  happy: widget.happy,
                  blink: _blinkAmount(_blinkController.value),
                  lift: bob,
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

/// Chibi-proportioned penguin: oversized head, sparkly blinking eyes, rosy
/// cheeks, a cozy brand-blue scarf and a cheeky hair tuft. Everything is laid
/// out on a virtual 100x100 canvas so it scales crisply to any size.
class _PenguinPainter extends CustomPainter {
  final bool happy;
  final double blink;
  final double lift;

  _PenguinPainter({this.happy = false, this.blink = 0, this.lift = 0.5});

  @override
  void paint(Canvas canvas, Size size) =>
      paintPenguin(canvas, size, happy: happy, blink: blink, lift: lift);

  @override
  bool shouldRepaint(covariant _PenguinPainter old) =>
      happy != old.happy || blink != old.blink || lift != old.lift;
}

/// Paints the mascot into [size] using a virtual 100x100 layout, so the same
/// artwork backs the in-app logo and the generated launcher icons.
void paintPenguin(
  Canvas canvas,
  Size size, {
  bool happy = false,
  double blink = 0,
  double lift = 0.5,
  bool shadow = true,
}) {
  {
    final s = size.width / 100;
    Offset p(double x, double y) => Offset(x * s, y * s);
    Rect box(double cx, double cy, double w, double h) =>
        Rect.fromCenter(center: p(cx, cy), width: w * s, height: h * s);

    // ── Ground shadow ──────────────────────────────────────────────────────
    if (shadow) {
      canvas.drawOval(
        box(50, 94, 52 - lift * 6, 8),
        Paint()
          ..color = const Color(0xFF1A2340).withValues(alpha: 0.18 - lift * 0.05)
          ..maskFilter = MaskFilter.blur(BlurStyle.normal, 3 * s),
      );
    }

    // ── Feet ───────────────────────────────────────────────────────────────
    final feetPaint = Paint()..color = AppColors.penguinFeet;
    final toePaint = Paint()
      ..color = AppColors.penguinBeakDark.withValues(alpha: 0.45)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2 * s
      ..strokeCap = StrokeCap.round;
    for (final dx in const [-11.0, 11.0]) {
      canvas.drawRRect(
        RRect.fromRectAndRadius(
            box(50 + dx, 90, 20, 10), Radius.circular(5 * s)),
        feetPaint,
      );
      for (final tx in const [-4.0, 4.0]) {
        canvas.drawLine(
          p(50 + dx + tx, 89),
          p(50 + dx + tx, 94),
          toePaint,
        );
      }
    }

    // ── Body + head as one tall egg ────────────────────────────────────────
    // Narrower and taller than the old chibi blob, matching an upright
    // standing penguin.
    final bodyPath = Path()
      ..addOval(box(50, 63, 48, 62))
      ..addOval(box(50, 33, 43, 42));
    canvas.drawPath(
      bodyPath,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            AppColors.penguinBodyLight,
            AppColors.penguinBody,
            AppColors.penguinBodyDark,
          ],
          stops: [0, 0.55, 1],
        ).createShader(Rect.fromLTWH(0, 0, size.width, size.height)),
    );

    // ── Flippers (raised when celebrating) ─────────────────────────────────
    final flipperPaint = Paint()..color = AppColors.penguinBodyLight;
    for (final dir in const [-1.0, 1.0]) {
      final start = p(50 + dir * 18, happy ? 52 : 46);
      final outer = happy ? p(50 + dir * 44, 50) : p(50 + dir * 32, 62);
      final tip = happy ? p(50 + dir * 37, 24) : p(50 + dir * 26, 82);
      final inner = happy ? p(50 + dir * 20, 38) : p(50 + dir * 18, 72);
      canvas.drawPath(
        Path()
          ..moveTo(start.dx, start.dy)
          ..quadraticBezierTo(outer.dx, outer.dy, tip.dx, tip.dy)
          ..quadraticBezierTo(inner.dx, inner.dy, start.dx, start.dy)
          ..close(),
        flipperPaint,
      );
    }

    // ── White front (belly + face mask merge into one shape) ───────────────
    final frontPath = Path()
      ..addOval(box(50, 66, 36, 44))
      ..addOval(box(42, 37, 26, 30))
      ..addOval(box(58, 37, 26, 30));
    canvas.drawPath(
      frontPath,
      Paint()
        ..shader = const RadialGradient(
          center: Alignment(-0.25, -0.4),
          radius: 1.1,
          colors: [AppColors.penguinBelly, AppColors.penguinBellyShade],
        ).createShader(Rect.fromLTWH(0, 0, size.width, size.height)),
    );

    // ── Head sheen ─────────────────────────────────────────────────────────
    canvas.drawOval(
      box(38, 28, 14, 8),
      Paint()..color = Colors.white.withValues(alpha: 0.12),
    );

    // ── Rosy cheeks ────────────────────────────────────────────────────────
    final cheekPaint = Paint()
      ..color = AppColors.penguinCheek.withValues(alpha: happy ? 0.55 : 0.34)
      ..maskFilter = MaskFilter.blur(BlurStyle.normal, 1.5 * s);
    for (final dx in const [-15.0, 15.0]) {
      canvas.drawOval(box(50 + dx, 44, 9, 6), cheekPaint);
    }

    // ── Eyes (small and beady, like the reference) ─────────────────────────
    final openness = (1 - blink).clamp(0.0, 1.0);
    for (final dx in const [-8.0, 8.0]) {
      final cx = 50 + dx;
      if (openness < 0.12) {
        canvas.drawArc(
          box(cx, 36, 8, 6),
          3.6,
          1.9,
          false,
          Paint()
            ..color = AppColors.penguinBodyDark
            ..style = PaintingStyle.stroke
            ..strokeWidth = 1.8 * s
            ..strokeCap = StrokeCap.round,
        );
        continue;
      }
      canvas.drawOval(
        box(cx, 36, 9, 9.5 * openness),
        Paint()..color = AppColors.penguinBodyDark,
      );
      canvas.drawOval(
        box(cx - 1.5, 34 + 2 * (1 - openness), 3.2, 3.2 * openness),
        Paint()..color = Colors.white.withValues(alpha: 0.95),
      );
    }

    // ── Beak (small orange triangle) ───────────────────────────────────────
    final beak = Path()
      ..moveTo(p(45.5, 42.5).dx, p(45.5, 42.5).dy)
      ..lineTo(p(54.5, 42.5).dx, p(54.5, 42.5).dy)
      ..quadraticBezierTo(
          p(52.4, 49.6).dx, p(52.4, 49.6).dy, p(50, 50.2).dx, p(50, 50.2).dy)
      ..quadraticBezierTo(
          p(47.6, 49.6).dx, p(47.6, 49.6).dy, p(45.5, 42.5).dx, p(45.5, 42.5).dy)
      ..close();
    canvas.drawPath(beak, Paint()..color = AppColors.penguinBeak);
    // Shaded underside gives the beak a little dimension.
    canvas.drawPath(
      Path()
        ..moveTo(p(47.4, 46.6).dx, p(47.4, 46.6).dy)
        ..quadraticBezierTo(
            p(50, 47.8).dx, p(50, 47.8).dy, p(52.6, 46.6).dx, p(52.6, 46.6).dy)
        ..quadraticBezierTo(
            p(51.8, 49.5).dx, p(51.8, 49.5).dy, p(50, 50.2).dx, p(50, 50.2).dy)
        ..quadraticBezierTo(p(48.2, 49.5).dx, p(48.2, 49.5).dy, p(47.4, 46.6).dx,
            p(47.4, 46.6).dy)
        ..close(),
      Paint()..color = AppColors.penguinBeakDark.withValues(alpha: 0.5),
    );

    // ── Knit beanie with pom-pom ───────────────────────────────────────────
    // Sits on the crown of the head (head centre 33, half-height 21).
    final brim = box(50, 19.5, 46, 9);
    // Crown: a dome tucked behind the brim.
    canvas.drawPath(
      Path()
        ..moveTo(p(28.5, 20).dx, p(28.5, 20).dy)
        ..quadraticBezierTo(p(31, 5).dx, p(31, 5).dy, p(50, 6).dx, p(50, 6).dy)
        ..quadraticBezierTo(p(69, 5).dx, p(69, 5).dy, p(71.5, 20).dx, p(71.5, 20).dy)
        ..close(),
      Paint()..color = AppColors.penguinHat,
    );
    // Vertical knit ribbing across the crown.
    final ribPaint = Paint()
      ..color = AppColors.penguinHatDark.withValues(alpha: 0.45)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.3 * s
      ..strokeCap = StrokeCap.round;
    for (final rx in const [37.0, 43.5, 50.0, 56.5, 63.0]) {
      canvas.drawLine(p(rx, 9.5), p(rx, 16), ribPaint);
    }
    // Folded brim.
    canvas.drawRRect(
      RRect.fromRectAndRadius(brim, Radius.circular(4.5 * s)),
      Paint()..color = AppColors.penguinHatLight,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(box(50, 22.5, 46, 3), Radius.circular(1.5 * s)),
      Paint()..color = AppColors.penguinHatDark.withValues(alpha: 0.35),
    );
    // Pom-pom, overlapping the crown so it reads as attached. Coloured rather
    // than white so it stays visible on the light medallion backdrop.
    canvas.drawCircle(
      p(50, 5),
      7.5 * s,
      Paint()..color = AppColors.penguinPompom,
    );
    canvas.drawCircle(
      p(52.4, 7),
      3.4 * s,
      Paint()..color = AppColors.penguinPompomShade.withValues(alpha: 0.75),
    );
  }
}

