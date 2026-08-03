import 'package:confetti/confetti.dart';
import 'package:flutter/material.dart';

class ConfettiOverlay extends StatefulWidget {
  final bool celebrate;
  final int trigger;
  final Widget child;

  const ConfettiOverlay({
    super.key,
    required this.celebrate,
    this.trigger = 0,
    required this.child,
  });

  @override
  State<ConfettiOverlay> createState() => _ConfettiOverlayState();
}

class _ConfettiOverlayState extends State<ConfettiOverlay> {
  late ConfettiController _controller;

  @override
  void initState() {
    super.initState();
    _controller = ConfettiController(duration: const Duration(seconds: 3));
  }

  @override
  void didUpdateWidget(ConfettiOverlay oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.celebrate &&
        (!oldWidget.celebrate || oldWidget.trigger != widget.trigger)) {
      _controller.play();
    }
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
        if (widget.celebrate)
          Align(
            alignment: Alignment.topCenter,
            child: ConfettiWidget(
              confettiController: _controller,
              blastDirectionality: BlastDirectionality.explosive,
              maxBlastForce: 20,
              minBlastForce: 8,
              numberOfParticles: 25,
              gravity: 0.3,
              colors: const [
                Color(0xFF4C7DF0),
                Color(0xFF25C29A),
                Color(0xFFF5A524),
                Color(0xFFF26D6D),
                Color(0xFF9B8CFF),
              ],
            ),
          ),
      ],
    );
  }
}
