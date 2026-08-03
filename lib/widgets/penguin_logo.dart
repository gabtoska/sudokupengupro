import 'package:flutter/material.dart';
import '../theme/app_colors.dart';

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
  )..repeat(reverse: true);

  late final Animation<double> _bob = CurvedAnimation(
    parent: _bobController,
    curve: Curves.easeInOutSine,
  );

  late final AnimationController _blinkController = AnimationController(
    duration: const Duration(milliseconds: 3400),
    vsync: this,
  )..repeat();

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
    for (final dx in const [-13.0, 13.0]) {
      canvas.drawRRect(
        RRect.fromRectAndRadius(
            box(50 + dx, 87, 22, 12), Radius.circular(6 * s)),
        feetPaint,
      );
      for (final tx in const [-4.5, 4.5]) {
        canvas.drawLine(
          p(50 + dx + tx, 86),
          p(50 + dx + tx, 92),
          toePaint,
        );
      }
    }

    // ── Hair tuft (drawn behind the head) ──────────────────────────────────
    final darkPaint = Paint()..color = AppColors.penguinBodyDark;
    final tuft = Path()
      ..moveTo(p(45.5, 17).dx, p(45.5, 17).dy)
      ..quadraticBezierTo(p(44, 6).dx, p(44, 6).dy, p(51, 9).dx, p(51, 9).dy)
      ..quadraticBezierTo(p(57, 5).dx, p(57, 5).dy, p(55.5, 18).dx, p(55.5, 18).dy)
      ..close();
    canvas.drawPath(tuft, darkPaint);

    // ── Body + head as one soft blob ───────────────────────────────────────
    final bodyPath = Path()
      ..addOval(box(50, 62, 58, 56))
      ..addOval(box(50, 37, 54, 52));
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
      final start = p(50 + dir * 20, happy ? 52 : 46);
      final outer = happy ? p(50 + dir * 48, 51) : p(50 + dir * 37, 62);
      final tip = happy ? p(50 + dir * 40, 26) : p(50 + dir * 29, 80);
      final inner = happy ? p(50 + dir * 22, 38) : p(50 + dir * 20, 70);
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
      ..addOval(box(50, 66, 42, 46))
      ..addOval(box(41, 40, 30, 34))
      ..addOval(box(59, 40, 30, 34));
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
      box(35, 21, 18, 10),
      Paint()..color = Colors.white.withValues(alpha: 0.14),
    );

    // ── Rosy cheeks ────────────────────────────────────────────────────────
    final cheekPaint = Paint()
      ..color = AppColors.penguinCheek.withValues(alpha: happy ? 0.55 : 0.34)
      ..maskFilter = MaskFilter.blur(BlurStyle.normal, 1.5 * s);
    for (final dx in const [-17.5, 17.5]) {
      canvas.drawOval(box(50 + dx, 49, 11, 7.5), cheekPaint);
    }

    // ── Eyes ───────────────────────────────────────────────────────────────
    final openness = (1 - blink).clamp(0.0, 1.0);
    for (final dx in const [-9.0, 9.0]) {
      final cx = 50 + dx;
      if (openness < 0.12) {
        canvas.drawArc(
          box(cx, 38, 13, 9),
          3.6,
          1.9,
          false,
          Paint()
            ..color = AppColors.penguinBodyDark
            ..style = PaintingStyle.stroke
            ..strokeWidth = 2.2 * s
            ..strokeCap = StrokeCap.round,
        );
        continue;
      }
      canvas.drawOval(
        box(cx, 38, 15, 16 * openness),
        Paint()..color = AppColors.penguinBodyDark,
      );
      canvas.drawOval(
        box(cx - 2.4, 34.6 + 3.4 * (1 - openness), 5.6, 5.6 * openness),
        Paint()..color = Colors.white.withValues(alpha: 0.95),
      );
      canvas.drawOval(
        box(cx + 2.6, 41 - 3 * (1 - openness), 2.6, 2.6 * openness),
        Paint()..color = Colors.white.withValues(alpha: 0.7),
      );
    }

    // ── Beak ───────────────────────────────────────────────────────────────
    final beak = Path()
      ..moveTo(p(43.6, 49.5).dx, p(43.6, 49.5).dy)
      ..quadraticBezierTo(
          p(50, 47.4).dx, p(50, 47.4).dy, p(56.4, 49.5).dx, p(56.4, 49.5).dy)
      ..quadraticBezierTo(
          p(53.6, 56.4).dx, p(53.6, 56.4).dy, p(50, 56.8).dx, p(50, 56.8).dy)
      ..quadraticBezierTo(
          p(46.4, 56.4).dx, p(46.4, 56.4).dy, p(43.6, 49.5).dx, p(43.6, 49.5).dy)
      ..close();
    canvas.drawPath(beak, Paint()..color = AppColors.penguinBeak);
    canvas.drawPath(
      Path()
        ..moveTo(p(45.4, 52.6).dx, p(45.4, 52.6).dy)
        ..quadraticBezierTo(
            p(50, 54.4).dx, p(50, 54.4).dy, p(54.6, 52.6).dx, p(54.6, 52.6).dy)
        ..quadraticBezierTo(
            p(53.4, 56.4).dx, p(53.4, 56.4).dy, p(50, 56.8).dx, p(50, 56.8).dy)
        ..quadraticBezierTo(p(46.6, 56.4).dx, p(46.6, 56.4).dy,
            p(45.4, 52.6).dx, p(45.4, 52.6).dy)
        ..close(),
      Paint()..color = AppColors.penguinBeakDark.withValues(alpha: 0.55),
    );

    // ── Cozy scarf ─────────────────────────────────────────────────────────
    canvas.save();
    canvas.translate(p(70, 73).dx, p(70, 73).dy);
    canvas.rotate(0.32);
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(center: Offset.zero, width: 9.5 * s, height: 19 * s),
        Radius.circular(4.5 * s),
      ),
      Paint()..color = AppColors.penguinScarfDark,
    );
    canvas.restore();

    canvas.drawRRect(
      RRect.fromRectAndRadius(box(50, 63.5, 47, 9), Radius.circular(4.5 * s)),
      Paint()..color = AppColors.penguinScarf,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(box(50, 61.6, 41, 2.2), Radius.circular(1.1 * s)),
      Paint()..color = Colors.white.withValues(alpha: 0.3),
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(box(50, 66.4, 41, 1.9), Radius.circular(1 * s)),
      Paint()..color = AppColors.penguinScarfDark.withValues(alpha: 0.4),
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(box(68, 64.5, 11, 11), Radius.circular(5 * s)),
      Paint()..color = AppColors.penguinScarf,
    );
  }
}

