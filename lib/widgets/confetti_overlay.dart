import 'dart:math' as math;

import 'package:confetti/confetti.dart';
import 'package:flutter/material.dart';

import '../theme/layout.dart';

/// Fires confetti over [child] whenever [trigger] changes, and once on first
/// build when [onStart] is set. Stays still when motion is reduced.
class ConfettiOverlay extends StatefulWidget {
  final int trigger;
  final bool onStart;
  final Widget child;

  const ConfettiOverlay({
    super.key,
    this.trigger = 0,
    this.onStart = false,
    required this.child,
  });

  @override
  State<ConfettiOverlay> createState() => _ConfettiOverlayState();
}

class _ConfettiOverlayState extends State<ConfettiOverlay> {
  late final ConfettiController _controller;

  @override
  void initState() {
    super.initState();
    _controller = ConfettiController(
      duration: Duration(milliseconds: widget.onStart ? 1600 : 350),
    );
    if (widget.onStart) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _play());
    }
  }

  void _play() {
    if (mounted && !reduceMotion(context)) _controller.play();
  }

  @override
  void didUpdateWidget(ConfettiOverlay old) {
    super.didUpdateWidget(old);
    if (widget.trigger != old.trigger && widget.trigger != 0) _play();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        widget.child,
        Align(
          alignment: Alignment.topCenter,
          child: IgnorePointer(
            child: ConfettiWidget(
              confettiController: _controller,
              blastDirection: math.pi / 2,
              blastDirectionality: BlastDirectionality.explosive,
              maxBlastForce: 22,
              minBlastForce: 8,
              numberOfParticles: widget.onStart ? 14 : 8,
              gravity: 0.25,
              colors: const [
                Color(0xFF4C7DF0),
                Color(0xFF25C29A),
                Color(0xFFF5A524),
                Color(0xFFF26D6D),
                Color(0xFF9B8CFF),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
