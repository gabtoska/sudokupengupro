import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/layout.dart';

enum PenguinExpression { neutral, happy, sad, thinking }

class PenguinLogo extends StatelessWidget {
  final double size;
  final bool animated;
  final PenguinExpression expression;

  /// Draws a luminous medallion behind the mascot on light and dark themes.
  final bool backdrop;

  const PenguinLogo({
    super.key,
    this.size = 120,
    this.animated = false,
    this.expression = PenguinExpression.neutral,
    this.backdrop = true,
  });

  @override
  Widget build(BuildContext context) {
    final drawingSize = size * (backdrop ? 0.72 : 1.0);
    final penguin = animated && !MediaQuery.disableAnimationsOf(context)
        ? _AnimatedPenguin(size: drawingSize, expression: expression)
        : SizedBox(
            width: drawingSize,
            height: drawingSize,
            child: CustomPaint(
              painter: _PenguinPainter(expression: expression),
            ),
          );

    if (!backdrop) {
      return SizedBox(
        width: size,
        height: size,
        child: Center(child: RepaintBoundary(child: penguin)),
      );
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
      child: RepaintBoundary(child: penguin),
    );
  }
}

class _AnimatedPenguin extends StatefulWidget {
  final double size;
  final PenguinExpression expression;

  const _AnimatedPenguin({required this.size, required this.expression});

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
        final bobAmount = widget.expression == PenguinExpression.sad
            ? 0.015
            : 0.04;
        final tiltAmount = widget.expression == PenguinExpression.sad
            ? 0.025
            : 0.07;
        return Transform.translate(
          offset: Offset(0, -widget.size * bobAmount * bob),
          child: Transform.rotate(
            angle: (bob - 0.5) * tiltAmount,
            child: SizedBox(
              width: widget.size,
              height: widget.size,
              child: CustomPaint(
                painter: _PenguinPainter(
                  expression: widget.expression,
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

class _PenguinPainter extends CustomPainter {
  final PenguinExpression expression;
  final double blink;
  final double lift;

  _PenguinPainter({
    this.expression = PenguinExpression.neutral,
    this.blink = 0,
    this.lift = 0.5,
  });

  @override
  void paint(Canvas canvas, Size size) => paintPenguin(
    canvas,
    size,
    expression: expression,
    blink: blink,
    lift: lift,
  );

  @override
  bool shouldRepaint(covariant _PenguinPainter old) =>
      expression != old.expression || blink != old.blink || lift != old.lift;
}

/// Paints the chibi mascot on a virtual 100x100 canvas so it stays crisp.
void paintPenguin(
  Canvas canvas,
  Size size, {
  PenguinExpression expression = PenguinExpression.neutral,
  double blink = 0,
  double lift = 0.5,
  bool shadow = true,
}) {
  final happy = expression == PenguinExpression.happy;
  final sad = expression == PenguinExpression.sad;
  final thinking = expression == PenguinExpression.thinking;
  final s = size.width / 100;
  Offset p(double x, double y) => Offset(x * s, y * s);
  Rect box(double cx, double cy, double w, double h) =>
      Rect.fromCenter(center: p(cx, cy), width: w * s, height: h * s);

  if (shadow) {
    canvas.drawOval(
      box(50, 94, 52 - lift * 6, 8),
      Paint()
        ..color = const Color(0xFF1A2340).withValues(alpha: 0.18 - lift * 0.05)
        ..maskFilter = MaskFilter.blur(BlurStyle.normal, 3 * s),
    );
  }

  final feetPaint = Paint()..color = AppColors.penguinFeet;
  final toePaint = Paint()
    ..color = AppColors.penguinBeakDark.withValues(alpha: 0.45)
    ..style = PaintingStyle.stroke
    ..strokeWidth = 1.2 * s
    ..strokeCap = StrokeCap.round;
  for (final dx in const [-13.0, 13.0]) {
    canvas.drawRRect(
      RRect.fromRectAndRadius(box(50 + dx, 87, 22, 12), Radius.circular(6 * s)),
      feetPaint,
    );
    for (final tx in const [-4.5, 4.5]) {
      canvas.drawLine(p(50 + dx + tx, 86), p(50 + dx + tx, 92), toePaint);
    }
  }

  // A tiny tousled tuft adds vulnerability and personality.
  final tuft = Path()
    ..moveTo(p(45.5, 17).dx, p(45.5, 17).dy)
    ..quadraticBezierTo(p(44, 6).dx, p(44, 6).dy, p(51, 9).dx, p(51, 9).dy)
    ..quadraticBezierTo(
      p(57, 5).dx,
      p(57, 5).dy,
      p(55.5, 18).dx,
      p(55.5, 18).dy,
    )
    ..close();
  canvas.drawPath(tuft, Paint()..color = AppColors.penguinBodyDark);

  // An oversized head and rounded body make the silhouette soft and cute.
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

  // The silhouette joins in with the expression: celebratory, droopy or calm.
  final flipperPaint = Paint()..color = AppColors.penguinBodyLight;
  for (final dir in const [-1.0, 1.0]) {
    final start = p(
      50 + dir * 20,
      happy
          ? 52
          : sad
          ? 49
          : 46,
    );
    final outer = happy
        ? p(50 + dir * 48, 51)
        : sad
        ? p(50 + dir * 34, 70)
        : p(50 + dir * 37, 62);
    final tip = happy
        ? p(50 + dir * 40, 26)
        : sad
        ? p(50 + dir * 22, 84)
        : p(50 + dir * 29, 80);
    final inner = happy
        ? p(50 + dir * 22, 38)
        : sad
        ? p(50 + dir * 17, 72)
        : p(50 + dir * 20, 70);
    canvas.drawPath(
      Path()
        ..moveTo(start.dx, start.dy)
        ..quadraticBezierTo(outer.dx, outer.dy, tip.dx, tip.dy)
        ..quadraticBezierTo(inner.dx, inner.dy, start.dx, start.dy)
        ..close(),
      flipperPaint,
    );
  }

  // Face mask and belly merge into a soft heart-like white front.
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

  canvas.drawOval(
    box(35, 21, 18, 10),
    Paint()..color = Colors.white.withValues(alpha: 0.14),
  );

  // Blush makes the neutral expression read as shy instead of sad.
  final cheekPaint = Paint()
    ..color = AppColors.penguinCheek.withValues(
      alpha: happy
          ? 0.62
          : sad
          ? 0.2
          : 0.34,
    )
    ..maskFilter = MaskFilter.blur(BlurStyle.normal, 1.5 * s);
  for (final dx in const [-17.5, 17.5]) {
    canvas.drawOval(box(50 + dx, 49, 11, 7.5), cheekPaint);
  }

  // Each message state gets a distinct face, rather than only a pose change.
  final openness = (1 - blink).clamp(0.0, 1.0);
  for (final dx in const [-9.0, 9.0]) {
    final cx = 50 + dx;
    if (happy && openness >= 0.12) {
      final eye = Path()
        ..moveTo(p(cx - 6, 40).dx, p(cx - 6, 40).dy)
        ..quadraticBezierTo(
          p(cx, 33).dx,
          p(cx, 33).dy,
          p(cx + 6, 40).dx,
          p(cx + 6, 40).dy,
        );
      canvas.drawPath(
        eye,
        Paint()
          ..color = AppColors.penguinBodyDark
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2.8 * s
          ..strokeCap = StrokeCap.round,
      );
      continue;
    }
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
      box(cx, sad ? 40 : 38, 15, (sad ? 17 : 16) * openness),
      Paint()..color = AppColors.penguinBodyDark,
    );
    canvas.drawOval(
      box(
        cx - 2.4,
        (sad ? 36.5 : 34.6) + 3.4 * (1 - openness),
        5.6,
        5.6 * openness,
      ),
      Paint()..color = Colors.white.withValues(alpha: 0.95),
    );
    canvas.drawOval(
      box(cx + 2.6, 41 - 3 * (1 - openness), 2.6, 2.6 * openness),
      Paint()..color = Colors.white.withValues(alpha: 0.7),
    );
  }

  final browPaint = Paint()
    ..color = AppColors.penguinBodyDark
    ..style = PaintingStyle.stroke
    ..strokeWidth = 2.1 * s
    ..strokeCap = StrokeCap.round;
  if (sad) {
    canvas.drawLine(p(34, 32), p(45, 29), browPaint);
    canvas.drawLine(p(55, 29), p(66, 32), browPaint);

    // One glossy tear keeps the sad face gentle rather than angry.
    final tear = Path()
      ..moveTo(p(68, 43).dx, p(68, 43).dy)
      ..quadraticBezierTo(
        p(73, 49).dx,
        p(73, 49).dy,
        p(68, 52).dx,
        p(68, 52).dy,
      )
      ..quadraticBezierTo(
        p(63, 49).dx,
        p(63, 49).dy,
        p(68, 43).dx,
        p(68, 43).dy,
      )
      ..close();
    canvas.drawPath(tear, Paint()..color = const Color(0xFF75C9FF));
    canvas.drawCircle(p(66.8, 47.2), 1.1 * s, Paint()..color = Colors.white);
  } else if (thinking) {
    canvas.drawLine(p(34, 30), p(45, 32), browPaint);
    canvas.drawLine(p(55, 31), p(66, 29), browPaint);
  }

  final beak = Path()
    ..moveTo(
      p(sad ? 45 : 43.6, sad ? 51 : 49.5).dx,
      p(sad ? 45 : 43.6, sad ? 51 : 49.5).dy,
    )
    ..quadraticBezierTo(
      p(50, 47.4).dx,
      p(50, 47.4).dy,
      p(sad ? 55 : 56.4, sad ? 51 : 49.5).dx,
      p(sad ? 55 : 56.4, sad ? 51 : 49.5).dy,
    )
    ..quadraticBezierTo(
      p(sad ? 53 : 53.6, sad ? 55 : 56.4).dx,
      p(sad ? 53 : 53.6, sad ? 55 : 56.4).dy,
      p(50, sad ? 55.2 : 56.8).dx,
      p(50, sad ? 55.2 : 56.8).dy,
    )
    ..quadraticBezierTo(
      p(sad ? 47 : 46.4, sad ? 55 : 56.4).dx,
      p(sad ? 47 : 46.4, sad ? 55 : 56.4).dy,
      p(sad ? 45 : 43.6, sad ? 51 : 49.5).dx,
      p(sad ? 45 : 43.6, sad ? 51 : 49.5).dy,
    )
    ..close();
  canvas.drawPath(beak, Paint()..color = AppColors.penguinBeak);
  final mouthPaint = Paint()
    ..color = AppColors.penguinBeakDark.withValues(alpha: 0.7)
    ..style = PaintingStyle.stroke
    ..strokeWidth = 1.25 * s
    ..strokeCap = StrokeCap.round;
  final mouth = Path()
    ..moveTo(p(46, sad ? 54 : 52.5).dx, p(46, sad ? 54 : 52.5).dy);
  if (sad) {
    mouth.quadraticBezierTo(
      p(50, 50.7).dx,
      p(50, 50.7).dy,
      p(54, 54).dx,
      p(54, 54).dy,
    );
  } else {
    mouth.quadraticBezierTo(
      p(50, happy ? 56 : 54.5).dx,
      p(50, happy ? 56 : 54.5).dy,
      p(54, 52.5).dx,
      p(54, 52.5).dy,
    );
  }
  canvas.drawPath(mouth, mouthPaint);

  // A cozy coral scarf replaces the formal bow tie.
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
