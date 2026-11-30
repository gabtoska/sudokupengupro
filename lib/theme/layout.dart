import 'package:animations/animations.dart';
import 'package:flutter/material.dart';

import 'app_tokens.dart';

/// Window-size rules. Layouts follow the space available, never the device
/// type, so split-screen, foldables and desktop windows all work.
class AppLayout {
  AppLayout._();

  /// From here navigation moves from the bottom bar to the side rail.
  static const double railWidth = 720;

  /// From here pages may use two columns.
  static const double twoColumns = 840;

  static const double contentMax = 1040;
  static const double readingMax = 680;

  static bool useRail(BuildContext context) =>
      MediaQuery.sizeOf(context).width >= railWidth;

  static double gutter(double width) =>
      width < 360 ? AppSpacing.md : (width < 600 ? AppSpacing.lg : 28);
}

/// A scrolling page body with centered, width-limited content that clears the
/// system bars and the floating navigation bar.
class PageBody extends StatelessWidget {
  final double maxWidth;
  final List<Widget> children;

  const PageBody({
    super.key,
    required this.children,
    this.maxWidth = AppLayout.contentMax,
  });

  @override
  Widget build(BuildContext context) {
    final insets = MediaQuery.paddingOf(context);
    return LayoutBuilder(builder: (context, box) {
      final gutter = AppLayout.gutter(box.maxWidth);
      return SingleChildScrollView(
        padding: EdgeInsets.fromLTRB(
          gutter + insets.left,
          insets.top + AppSpacing.md,
          gutter + insets.right,
          insets.bottom + AppSpacing.xl,
        ),
        child: Center(
          child: ConstrainedBox(
            constraints: BoxConstraints(maxWidth: maxWidth),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: children,
            ),
          ),
        ),
      );
    });
  }
}

/// Equal-width tiles that wrap to as many columns as fit, with every row as
/// tall as its tallest tile (so larger text never overflows).
class TileGrid extends StatelessWidget {
  final double minTileWidth;
  final int maxColumns;
  final double gap;
  final List<Widget> children;

  const TileGrid({
    super.key,
    required this.minTileWidth,
    required this.children,
    this.maxColumns = 4,
    this.gap = AppSpacing.sm,
  });

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(builder: (context, box) {
      final columns = ((box.maxWidth + gap) / (minTileWidth + gap))
          .floor()
          .clamp(1, maxColumns);
      return Column(
        children: [
          for (var i = 0; i < children.length; i += columns)
            Padding(
              padding: EdgeInsets.only(top: i == 0 ? 0 : gap),
              child: IntrinsicHeight(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    for (var c = 0; c < columns; c++) ...[
                      if (c > 0) SizedBox(width: gap),
                      Expanded(
                        child: i + c < children.length
                            ? children[i + c]
                            : const SizedBox.shrink(),
                      ),
                    ],
                  ],
                ),
              ),
            ),
        ],
      );
    });
  }
}

bool reduceMotion(BuildContext context) =>
    MediaQuery.disableAnimationsOf(context);

/// The app's page transition: a shared-axis zoom, or an instant cut when
/// motion is reduced.
Route<T> appRoute<T>(BuildContext context, Widget page) {
  final still = reduceMotion(context);
  return PageRouteBuilder<T>(
    transitionDuration:
        still ? Duration.zero : const Duration(milliseconds: 320),
    reverseTransitionDuration:
        still ? Duration.zero : const Duration(milliseconds: 260),
    pageBuilder: (_, _, _) => page,
    transitionsBuilder: (_, animation, secondary, child) =>
        SharedAxisTransition(
      animation: animation,
      secondaryAnimation: secondary,
      transitionType: SharedAxisTransitionType.scaled,
      fillColor: Colors.transparent,
      child: child,
    ),
  );
}
