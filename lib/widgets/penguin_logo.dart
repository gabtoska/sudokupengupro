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
  late AnimationController _bounceController;
  late AnimationController _blinkController;
  late Animation<double> _bounceAnimation;

  @override
  void initState() {
    super.initState();
    _bounceController = AnimationController(
      duration: const Duration(milliseconds: 1500),
      vsync: this,
    );
    _bounceAnimation = Tween<double>(begin: 0, end: 1).animate(
      CurvedAnimation(parent: _bounceController, curve: Curves.elasticOut),
    );

    _blinkController = AnimationController(
      duration: const Duration(milliseconds: 200),
      vsync: this,
    );

    _bounceController.repeat(reverse: true);
    Future.delayed(const Duration(seconds: 3), () {
      if (mounted) _blinkController.forward().then((_) => _blinkController.reverse());
    });
  }

  @override
  void dispose() {
    _bounceController.dispose();
    _blinkController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _bounceAnimation,
      builder: (context, child) {
        return Transform.translate(
          offset: Offset(0, -8 * _bounceAnimation.value),
          child: child,
        );
      },
      child: SizedBox(
        width: widget.size,
        height: widget.size,
        child: CustomPaint(
          painter: _PenguinPainter(happy: widget.happy),
        ),
      ),
    );
  }
}

class _PenguinPainter extends CustomPainter {
  final bool happy;

  _PenguinPainter({this.happy = false});

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.width / 100;
    final center = Offset(size.width / 2, size.height / 2);

    // Shadow
    final shadowPaint = Paint()
      ..color = Colors.black.withValues(alpha:0.08)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 4);
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(center.dx, center.dy + 42 * s),
        width: 50 * s,
        height: 8 * s,
      ),
      shadowPaint,
    );

    // Body (rounded rectangle / oval)
    final bodyPaint = Paint()
      ..color = AppColors.penguinBody
      ..style = PaintingStyle.fill;
    final bodyRect = RRect.fromRectAndRadius(
      Rect.fromCenter(
        center: Offset(center.dx, center.dy + 5 * s),
        width: 56 * s,
        height: 70 * s,
      ),
      Radius.circular(28 * s),
    );
    canvas.drawRRect(bodyRect, bodyPaint);

    // Belly (white oval)
    final bellyPaint = Paint()
      ..color = AppColors.penguinBelly
      ..style = PaintingStyle.fill;
    final bellyRect = RRect.fromRectAndRadius(
      Rect.fromCenter(
        center: Offset(center.dx, center.dy + 10 * s),
        width: 36 * s,
        height: 50 * s,
      ),
      Radius.circular(18 * s),
    );
    canvas.drawRRect(bellyRect, bellyPaint);

    // Head (circle)
    final headPaint = Paint()
      ..color = AppColors.penguinBody
      ..style = PaintingStyle.fill;
    canvas.drawCircle(
      Offset(center.dx, center.dy - 25 * s),
      26 * s,
      headPaint,
    );

    // Face area (white)
    final facePaint = Paint()
      ..color = AppColors.penguinBelly
      ..style = PaintingStyle.fill;
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(center.dx, center.dy - 20 * s),
        width: 30 * s,
        height: 24 * s,
      ),
      facePaint,
    );

    // Eyes
    final eyePaint = Paint()
      ..color = AppColors.penguinBody
      ..style = PaintingStyle.fill;
    final eyeY = center.dy - 28 * s;
    canvas.drawCircle(Offset(center.dx - 8 * s, eyeY), 4 * s, eyePaint);
    canvas.drawCircle(Offset(center.dx + 8 * s, eyeY), 4 * s, eyePaint);

    // Eye shine
    final shinePaint = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.fill;
    canvas.drawCircle(Offset(center.dx - 7 * s, eyeY - 1.5 * s), 1.5 * s, shinePaint);
    canvas.drawCircle(Offset(center.dx + 9 * s, eyeY - 1.5 * s), 1.5 * s, shinePaint);

    // Beak
    final beakPaint = Paint()
      ..color = AppColors.penguinBeak
      ..style = PaintingStyle.fill;
    final beakPath = Path();
    beakPath.moveTo(center.dx - 5 * s, center.dy - 22 * s);
    beakPath.lineTo(center.dx + 5 * s, center.dy - 22 * s);
    beakPath.lineTo(center.dx, center.dy - 15 * s);
    beakPath.close();
    canvas.drawPath(beakPath, beakPaint);

    // Happy cheeks (if happy)
    if (happy) {
      final cheekPaint = Paint()
        ..color = AppColors.penguinBeak.withValues(alpha:0.3)
        ..style = PaintingStyle.fill;
      canvas.drawCircle(Offset(center.dx - 14 * s, center.dy - 20 * s), 5 * s, cheekPaint);
      canvas.drawCircle(Offset(center.dx + 14 * s, center.dy - 20 * s), 5 * s, cheekPaint);

      // Happy smile
      final smilePaint = Paint()
        ..color = AppColors.penguinBody
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2 * s;
      final smileRect = Rect.fromCenter(
        center: Offset(center.dx, center.dy - 14 * s),
        width: 12 * s,
        height: 8 * s,
      );
      canvas.drawArc(smileRect, 0, 3.14159, false, smilePaint);
    }

    // Wings
    final wingPaint = Paint()
      ..color = AppColors.penguinBody
      ..style = PaintingStyle.fill;
    final leftWing = Path();
    leftWing.moveTo(center.dx - 26 * s, center.dy - 5 * s);
    leftWing.quadraticBezierTo(
      center.dx - 38 * s, center.dy + 10 * s,
      center.dx - 30 * s, center.dy + 25 * s,
    );
    leftWing.quadraticBezierTo(
      center.dx - 24 * s, center.dy + 20 * s,
      center.dx - 22 * s, center.dy + 5 * s,
    );
    leftWing.close();
    canvas.drawPath(leftWing, wingPaint);

    final rightWing = Path();
    rightWing.moveTo(center.dx + 26 * s, center.dy - 5 * s);
    rightWing.quadraticBezierTo(
      center.dx + 38 * s, center.dy + 10 * s,
      center.dx + 30 * s, center.dy + 25 * s,
    );
    rightWing.quadraticBezierTo(
      center.dx + 24 * s, center.dy + 20 * s,
      center.dx + 22 * s, center.dy + 5 * s,
    );
    rightWing.close();
    canvas.drawPath(rightWing, wingPaint);

    // Feet
    final feetPaint = Paint()
      ..color = AppColors.penguinFeet
      ..style = PaintingStyle.fill;
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(center.dx - 10 * s, center.dy + 42 * s),
        width: 14 * s,
        height: 8 * s,
      ),
      feetPaint,
    );
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(center.dx + 10 * s, center.dy + 42 * s),
        width: 14 * s,
        height: 8 * s,
      ),
      feetPaint,
    );

    // Accent bow tie
    final accentPaint = Paint()
      ..color = AppColors.penguinAccent
      ..style = PaintingStyle.fill;
    final bowTie = Path();
    bowTie.moveTo(center.dx - 10 * s, center.dy - 10 * s);
    bowTie.lineTo(center.dx - 3 * s, center.dy - 6 * s);
    bowTie.lineTo(center.dx - 3 * s, center.dy - 14 * s);
    bowTie.close();
    bowTie.moveTo(center.dx + 10 * s, center.dy - 10 * s);
    bowTie.lineTo(center.dx + 3 * s, center.dy - 6 * s);
    bowTie.lineTo(center.dx + 3 * s, center.dy - 14 * s);
    bowTie.close();
    canvas.drawPath(bowTie, accentPaint);
    canvas.drawCircle(Offset(center.dx, center.dy - 10 * s), 3 * s, accentPaint);
  }

  @override
  bool shouldRepaint(covariant _PenguinPainter oldDelegate) =>
      happy != oldDelegate.happy;
}
