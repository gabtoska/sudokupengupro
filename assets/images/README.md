# Sudoku Pengu Pro - Image Assets

This directory is for any additional image assets. The penguin mascot logo is
rendered as a Flutter CustomPainter widget (see lib/widgets/penguin_logo.dart),
so no external image file is required for the penguin.

## iOS App Icon

To generate proper iOS app icons from the penguin logo:

1. Export the penguin logo as a 1024x1024 PNG (use the CustomPainter or recreate in Figma/Illustrator)
2. Use [flutter_launcher_icons](https://pub.dev/packages/flutter_launcher_icons) or Xcode Asset Catalog
3. Place generated icons in `ios/Runner/Assets.xcassets/AppIcon.appiconset/`

## Splash Screen

The iOS launch screen uses a storyboard with a penguin emoji and app name.
See `ios/Runner/Base.lproj/LaunchScreen.storyboard`.
