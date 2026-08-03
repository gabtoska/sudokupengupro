import 'package:flutter/material.dart';
import 'penguin_logo.dart';

/// Penguin face that reacts to game state: happy, sad, or crying.
class PenguinFace extends StatefulWidget {
  final PenguinMood mood;
  final double size;

  const PenguinFace({
    super.key,
    required this.mood,
    this.size = 80,
  });

  @override
  State<PenguinFace> createState() => _PenguinFaceState();
}

class _PenguinFaceState extends State<PenguinFace>
    with SingleTickerProviderStateMixin {
  late AnimationController _moodController;
  PenguinMood _previousMood = PenguinMood.neutral;

  @override
  void initState() {
    super.initState();
    _moodController = AnimationController(
      duration: const Duration(milliseconds: 400),
      vsync: this,
    );
    _previousMood = widget.mood;
  }

  @override
  void didUpdateWidget(PenguinFace oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.mood != widget.mood) {
      _previousMood = oldWidget.mood;
      _moodController.forward(from: 0);
    }
  }

  @override
  void dispose() {
    _moodController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _moodController,
      builder: (context, _) {
        final t = Curves.easeOutBack.transform(_moodController.value);
        return Transform.scale(
          scale: 1 + 0.15 * (1 - (t - 0.5).abs() * 2),
          child: SizedBox(
            width: widget.size,
            height: widget.size,
            child: CustomPaint(
              painter: _PenguinFacePainter(mood: widget.mood),
            ),
          ),
        );
      },
    );
  }
}

enum PenguinMood { neutral, happy, sad, crying }

class _PenguinFacePainter extends CustomPainter {
  final PenguinMood mood;

  _PenguinFacePainter({required this.mood});

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.width / 100;
    Offset p(double x, double y) => Offset(x * s, y * s);
    Rect box(double cx, double cy, double w, double h) =>
        Rect.fromCenter(center: p(cx, cy), width: w * s, height: h * s);

    paintPenguin(
      canvas,
      size,
      happy: mood == PenguinMood.happy,
      shadow: false,
    );

    // Overlay sad/crying expressions on top of the base face.
    if (mood == PenguinMood.sad || mood == PenguinMood.crying) {
      _paintSadExpression(canvas, size, s, p, box);
    }
    if (mood == PenguinMood.crying) {
      _paintTears(canvas, s, p);
    }
  }

  void _paintSadExpression(
    Canvas canvas,
    Size size,
    double s,
    Offset Function(double, double) p,
    Rect Function(double, double, double, double) box,
  ) {
    // Downturned mouth
    final mouthPaint = Paint()
      ..color = const Color(0xFF2E3446)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.2 * s
      ..strokeCap = StrokeCap.round;
    final mouthRect = box(50, 56, 14, 8);
    canvas.drawArc(mouthRect, 0.2, 2.74, false, mouthPaint);

    // Eyebrows angled down
    final browPaint = Paint()
      ..color = const Color(0xFF2E3446)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2 * s
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(p(36, 34), p(42, 36), browPaint);
    canvas.drawLine(p(64, 34), p(58, 36), browPaint);
  }

  void _paintTears(
    Canvas canvas,
    double s,
    Offset Function(double, double) p,
  ) {
    final tearPaint = Paint()
      ..color = const Color(0xFF6E9BFF).withValues(alpha: 0.7)
      ..style = PaintingStyle.fill;
    for (final dx in const [-12.0, 12.0]) {
      final tear = Path()
        ..moveTo(p(50 + dx, 44).dx, p(50 + dx, 44).dy)
        ..quadraticBezierTo(
          p(50 + dx - 2, 50).dx,
          p(50 + dx - 2, 50).dy,
          p(50 + dx, 54).dx,
          p(50 + dx, 54).dy,
        )
        ..quadraticBezierTo(
          p(50 + dx + 2, 50).dx,
          p(50 + dx + 2, 50).dy,
          p(50 + dx, 44).dx,
          p(50 + dx, 44).dy,
        )
        ..close();
      canvas.drawPath(tear, tearPaint);
    }
  }

  @override
  bool shouldRepaint(covariant _PenguinFacePainter old) => mood != old.mood;
}
