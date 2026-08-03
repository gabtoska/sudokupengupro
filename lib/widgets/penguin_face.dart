import 'dart:async';
import 'package:flutter/material.dart';
import 'penguin_logo.dart';

/// Penguin face that reacts to game state: happy, sad, or crying.
class PenguinFace extends StatefulWidget {
  final PenguinMood mood;
  final String? message;
  final double size;
  final bool keepMood;

  const PenguinFace({
    super.key,
    required this.mood,
    this.message,
    this.size = 80,
    this.keepMood = false,
  });

  @override
  State<PenguinFace> createState() => _PenguinFaceState();
}

class _PenguinFaceState extends State<PenguinFace>
    with SingleTickerProviderStateMixin {
  late AnimationController _moodController;
  final LayerLink _bubbleLink = LayerLink();
  final OverlayPortalController _bubbleController = OverlayPortalController();
  PenguinMood _displayMood = PenguinMood.neutral;
  String? _displayMessage;
  Timer? _resetTimer;

  @override
  void initState() {
    super.initState();
    _moodController = AnimationController(
      duration: const Duration(milliseconds: 400),
      vsync: this,
    );
    _displayMood = widget.mood;
    _displayMessage = widget.message;
    // Kept shown for the widget's lifetime; whether anything is actually
    // rendered is decided in build. Calling show()/hide() from
    // didUpdateWidget asserts, since that runs during build.
    _bubbleController.show();
  }

  @override
  void didUpdateWidget(PenguinFace oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.mood != widget.mood || oldWidget.message != widget.message) {
      setState(() {
        _displayMood = widget.mood;
        _displayMessage = widget.message;
      });
      _moodController.forward(from: 0);

      // Mood decays back to neutral on its own; the message is owned by the
      // parent, so it is never cleared here — clearing it locally left the
      // bubble stuck whenever a message arrived with a neutral mood.
      _resetTimer?.cancel();
      if (!widget.keepMood && widget.mood != PenguinMood.neutral) {
        _resetTimer = Timer(const Duration(seconds: 2), () {
          if (mounted) {
            setState(() => _displayMood = PenguinMood.neutral);
            _moodController.forward(from: 0);
          }
        });
      }
    }
  }

  @override
  void dispose() {
    _resetTimer?.cancel();
    _moodController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final penguin = AnimatedBuilder(
      animation: _moodController,
      builder: (context, _) {
        final t = Curves.easeOutBack.transform(_moodController.value);
        return Transform.scale(
          scale: 1 + 0.15 * (1 - (t - 0.5).abs() * 2),
          child: SizedBox(
            width: widget.size,
            height: widget.size,
            child: CustomPaint(
              painter: _PenguinFacePainter(mood: _displayMood),
            ),
          ),
        );
      },
    );

    // The bubble floats in the Overlay, so it takes no layout space and never
    // displaces the sibling stat chips. CompositedTransformFollower keeps it
    // pinned to the penguin while scrolling.
    return SizedBox(
      width: widget.size,
      height: widget.size,
      child: CompositedTransformTarget(
        link: _bubbleLink,
        child: OverlayPortal(
          controller: _bubbleController,
          overlayChildBuilder: (context) {
            if (_displayMessage == null) return const SizedBox.shrink();
            return CompositedTransformFollower(
              link: _bubbleLink,
              // Tail drops out of the cloud's bottom-left onto the beak (~52%
              // down the 100x100 mascot canvas), so the bubble floats above
              // and right of the penguin. It renders in the root Overlay,
              // which paints over the app bar rather than clipping.
              targetAnchor: Alignment.topLeft,
              followerAnchor: Alignment.topLeft,
              offset: Offset(widget.size * 0.4, widget.size * 0.5),
              // The overlay hands out full-screen constraints. A Stack lays
              // its non-positioned child out at natural size anchored to the
              // top-left, which is the origin the follower's maths assumes;
              // UnconstrainedBox instead centred it and the bubble drifted.
              child: Stack(
                alignment: Alignment.topLeft,
                children: [
                  // Lifts the bubble by its own height so it sits above the
                  // penguin — the height depends on how the text wraps, so a
                  // fractional shift avoids having to measure it.
                  FractionalTranslation(
                    translation: const Offset(0, -1),
                    child: _BubbleTransition(
                      key: ValueKey(_displayMessage),
                      child: _SpeechBubble(message: _displayMessage!),
                    ),
                  ),
                ],
              ),
            );
          },
          child: penguin,
        ),
      ),
    );
  }
}

/// Bubble entrance: swells out of the beak while rising and fading in, with a
/// gentle settle at the end rather than a hard elastic snap.
class _BubbleTransition extends StatefulWidget {
  final Widget child;

  const _BubbleTransition({super.key, required this.child});

  @override
  State<_BubbleTransition> createState() => _BubbleTransitionState();
}

class _BubbleTransitionState extends State<_BubbleTransition>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    duration: const Duration(milliseconds: 520),
    vsync: this,
  )..forward();

  late final Animation<double> _scale = CurvedAnimation(
    parent: _controller,
    curve: Curves.easeOutBack,
  );

  late final Animation<double> _fade = CurvedAnimation(
    parent: _controller,
    // Fades in over the first half so the shape is never a hard pop.
    curve: const Interval(0, 0.55, curve: Curves.easeOut),
  );

  late final Animation<double> _rise = CurvedAnimation(
    parent: _controller,
    curve: Curves.easeOutCubic,
  );

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) => Transform.translate(
        // Drifts up into place from the beak.
        offset: Offset(0, 10 * (1 - _rise.value)),
        child: Transform.scale(
          // Grows out of the tail tip at the bubble's bottom-left.
          scale: 0.7 + 0.3 * _scale.value,
          alignment: Alignment.bottomLeft,
          child: Opacity(
            // easeOutBack overshoots; Opacity asserts on out-of-range values.
            opacity: _fade.value.clamp(0.0, 1.0),
            child: child,
          ),
        ),
      ),
      child: widget.child,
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
    // Downturned mouth, below the beak.
    final mouthPaint = Paint()
      ..color = const Color(0xFF2E3446)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2 * s
      ..strokeCap = StrokeCap.round;
    canvas.drawArc(box(50, 53.5, 10, 6), 0.2, 2.74, false, mouthPaint);

    // Eyebrows angled down over the smaller eyes.
    final browPaint = Paint()
      ..color = const Color(0xFF2E3446)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.8 * s
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(p(38, 30), p(44, 32), browPaint);
    canvas.drawLine(p(62, 30), p(56, 32), browPaint);
  }

  void _paintTears(
    Canvas canvas,
    double s,
    Offset Function(double, double) p,
  ) {
    final tearPaint = Paint()
      ..color = const Color(0xFF6E9BFF).withValues(alpha: 0.7)
      ..style = PaintingStyle.fill;
    for (final dx in const [-10.0, 10.0]) {
      final tear = Path()
        ..moveTo(p(50 + dx, 41).dx, p(50 + dx, 41).dy)
        ..quadraticBezierTo(
          p(50 + dx - 2, 46).dx,
          p(50 + dx - 2, 46).dy,
          p(50 + dx, 50).dx,
          p(50 + dx, 50).dy,
        )
        ..quadraticBezierTo(
          p(50 + dx + 2, 46).dx,
          p(50 + dx + 2, 46).dy,
          p(50 + dx, 41).dx,
          p(50 + dx, 41).dy,
        )
        ..close();
      canvas.drawPath(tear, tearPaint);
    }
  }

  @override
  bool shouldRepaint(covariant _PenguinFacePainter old) => mood != old.mood;
}

/// Comic-style cloud speech bubble whose tail points down-left at the
/// penguin's beak.
class _SpeechBubble extends StatelessWidget {
  final String message;

  /// Room reserved below the cloud for the tail that reaches the beak.
  static const tailDrop = 16.0;

  /// Margin the scallops and outline bulge into, kept clear of the text.
  static const puffInset = 8.0;

  const _SpeechBubble({required this.message});

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      painter: _SpeechBubblePainter(),
      child: Container(
        // Overlay children get no width constraint from the layout, so the
        // bubble caps itself.
        constraints: const BoxConstraints(maxWidth: 170),
        padding: const EdgeInsets.only(
          left: 12 + puffInset,
          right: 12 + puffInset,
          top: 8 + puffInset,
          bottom: 8 + puffInset + tailDrop,
        ),
        child: Text(
          message,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: Theme.of(context).textTheme.bodySmall?.copyWith(
            color: const Color(0xFF1A1A1A),
            fontWeight: FontWeight.w800,
            fontSize: 12,
            height: 1.2,
          ),
          textAlign: TextAlign.center,
        ),
      ),
    );
  }
}

/// Comic cloud bubble: a scalloped puff built from overlapping circles with a
/// bold outline, plus a tapering tail out of the bottom-left toward the beak.
class _SpeechBubblePainter extends CustomPainter {
  static const _ink = Color(0xFF1A1A1A);

  @override
  void paint(Canvas canvas, Size size) {
    const drop = _SpeechBubble.tailDrop;
    // The cloud occupies everything above the reserved tail strip, inset so the
    // scallops and the 2.5px outline stay inside the paint bounds instead of
    // being clipped along the top edge.
    final body = Rect.fromLTWH(0, 0, size.width, size.height - drop)
        .deflate(_SpeechBubble.puffInset);

    final cloud = Path();
    cloud.addRRect(
      RRect.fromRectAndRadius(
        body.deflate(4),
        Radius.circular(body.height / 2),
      ),
    );

    // Scallops around the perimeter make the puffy cloud silhouette. Radii
    // vary so the outline reads hand-drawn rather than mechanical.
    void puff(double fx, double fy, double r) {
      cloud.addOval(Rect.fromCircle(
        center: Offset(body.left + body.width * fx, body.top + body.height * fy),
        radius: r,
      ));
    }

    final unit = body.height / 2;
    puff(0.16, 0.34, unit * 0.78);
    puff(0.38, 0.20, unit * 0.86);
    puff(0.62, 0.20, unit * 0.82);
    puff(0.84, 0.34, unit * 0.76);
    puff(0.86, 0.68, unit * 0.72);
    puff(0.62, 0.82, unit * 0.78);
    puff(0.38, 0.82, unit * 0.74);
    puff(0.15, 0.66, unit * 0.70);

    // Tail: a curved wedge dropping from the cloud's lower-left to the beak.
    final root = Offset(body.left + body.width * 0.20, body.bottom - 4);
    final tip = Offset(body.left + 2, size.height);
    final tail = Path()
      ..moveTo(root.dx + 13, root.dy - 4)
      ..quadraticBezierTo(root.dx + 6, root.dy + drop * 0.55, tip.dx, tip.dy)
      ..quadraticBezierTo(
          root.dx - 1, root.dy + drop * 0.25, root.dx - 4, root.dy - 6)
      ..close();

    final shape = Path.combine(PathOperation.union, cloud, tail);

    canvas.drawShadow(shape, Colors.black.withValues(alpha: 0.35), 3, false);
    canvas.drawPath(shape, Paint()..color = Colors.white);
    canvas.drawPath(
      shape,
      Paint()
        ..color = _ink
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.5
        ..strokeJoin = StrokeJoin.round,
    );
  }

  @override
  bool shouldRepaint(covariant _SpeechBubblePainter old) => false;
}
