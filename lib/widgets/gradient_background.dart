import 'package:flutter/material.dart';
import '../theme/app_tokens.dart';

/// A Scaffold whose background is the app's ambient vertical gradient. Used on
/// every screen so the whole app shares one continuous canvas.
class GradientScaffold extends StatelessWidget {
  final Widget body;
  final Widget? bottomNavigationBar;
  final bool extendBody;

  const GradientScaffold({
    super.key,
    required this.body,
    this.bottomNavigationBar,
    this.extendBody = false,
  });

  @override
  Widget build(BuildContext context) {
    final brightness = Theme.of(context).brightness;
    return DecoratedBox(
      decoration: BoxDecoration(gradient: AppGradients.background(brightness)),
      child: Scaffold(
        backgroundColor: Colors.transparent,
        extendBody: extendBody,
        bottomNavigationBar: bottomNavigationBar,
        body: body,
      ),
    );
  }
}
