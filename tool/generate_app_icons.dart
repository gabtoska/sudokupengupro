// Regenerates every launcher icon from the in-app vector artwork.
//
// Run with:
//   flutter test tool/generate_app_icons.dart
//
// It rasterises `AppIconPainter` (brand gradient plate + the penguin mascot)
// into the Android mipmaps, the iOS AppIcon asset catalog and the web icons.
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sudokupengupro/widgets/app_icon_art.dart';

/// Android density buckets: folder suffix -> scale relative to mdpi.
const _densities = <String, double>{
  'mdpi': 1,
  'hdpi': 1.5,
  'xhdpi': 2,
  'xxhdpi': 3,
  'xxxhdpi': 4,
};

/// iOS asset-catalog filename -> pixel size, matching Contents.json.
const _iosIcons = <String, int>{
  'Icon-App-20x20@1x.png': 20,
  'Icon-App-20x20@2x.png': 40,
  'Icon-App-20x20@3x.png': 60,
  'Icon-App-29x29@1x.png': 29,
  'Icon-App-29x29@2x.png': 58,
  'Icon-App-29x29@3x.png': 87,
  'Icon-App-40x40@1x.png': 40,
  'Icon-App-40x40@2x.png': 80,
  'Icon-App-40x40@3x.png': 120,
  'Icon-App-60x60@2x.png': 120,
  'Icon-App-60x60@3x.png': 180,
  'Icon-App-76x76@1x.png': 76,
  'Icon-App-76x76@2x.png': 152,
  'Icon-App-83.5x83.5@2x.png': 167,
  'Icon-App-1024x1024@1x.png': 1024,
};

Future<void> _writePng(
  String path,
  int pixels,
  void Function(Canvas canvas, Size size) paint,
) async {
  final recorder = ui.PictureRecorder();
  final size = Size(pixels.toDouble(), pixels.toDouble());
  paint(Canvas(recorder), size);
  final image = await recorder.endRecording().toImage(pixels, pixels);
  final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
  image.dispose();

  final file = File(path);
  file.parent.createSync(recursive: true);
  file.writeAsBytesSync(bytes!.buffer.asUint8List());
  // ignore: avoid_print
  print('wrote $path (${pixels}px)');
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('generate launcher icons', () async {
    // ── Android ────────────────────────────────────────────────────────────
    const androidRes = 'android/app/src/main/res';
    for (final entry in _densities.entries) {
      final dir = '$androidRes/mipmap-${entry.key}';

      // Legacy square-with-rounded-corners icon (48dp base).
      final legacy = (48 * entry.value).round();
      await _writePng(
        '$dir/ic_launcher.png',
        legacy,
        (canvas, size) => AppIconPainter(corner: legacy * 0.22).paint(canvas, size),
      );

      // Adaptive icon layers (108dp base, mascot kept inside the safe zone).
      final adaptive = (108 * entry.value).round();
      await _writePng(
        '$dir/ic_launcher_background.png',
        adaptive,
        (canvas, size) => AppIconArt.background(canvas, size),
      );
      await _writePng(
        '$dir/ic_launcher_foreground.png',
        adaptive,
        (canvas, size) => AppIconArt.foreground(
          canvas,
          size,
          scale: AppIconArt.adaptiveSafeZone * 1.12,
        ),
      );
    }

    // ── iOS ────────────────────────────────────────────────────────────────
    const iosDir = 'ios/Runner/Assets.xcassets/AppIcon.appiconset';
    for (final entry in _iosIcons.entries) {
      await _writePng(
        '$iosDir/${entry.key}',
        entry.value,
        // iOS applies its own squircle mask, so keep the plate square.
        (canvas, size) => const AppIconPainter().paint(canvas, size),
      );
    }

    // ── Web ────────────────────────────────────────────────────────────────
    await _writePng(
      'web/favicon.png',
      32,
      (canvas, size) => AppIconPainter(corner: 32 * 0.22).paint(canvas, size),
    );
    for (final pixels in const [192, 512]) {
      await _writePng(
        'web/icons/Icon-$pixels.png',
        pixels,
        (canvas, size) =>
            AppIconPainter(corner: pixels * 0.22).paint(canvas, size),
      );
      await _writePng(
        'web/icons/Icon-maskable-$pixels.png',
        pixels,
        // Maskable icons get cropped hard, so go full bleed with a smaller mascot.
        (canvas, size) =>
            const AppIconPainter(mascotScale: 0.48).paint(canvas, size),
      );
    }
  });
}
