// Generates every app icon PNG from the logo drawn in code
// (lib/theme/tapfolio_logo.dart), so all icons match the in-app logo.
//
// Run from the project folder:
//   flutter test tool/generate_icons.dart
//
// It is a "test" only because flutter test can draw widgets without a
// phone. It writes files and checks nothing.
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tapfolio_v1/theme/tapfolio_logo.dart';

/// Android sizes: density folder -> pixels for a 48dp icon.
const androidLegacy = {
  'mdpi': 48,
  'hdpi': 72,
  'xhdpi': 96,
  'xxhdpi': 144,
  'xxxhdpi': 192,
};

/// Android adaptive icon layers are 108dp (the system crops them to a
/// circle, squircle, etc.).
const androidAdaptive = {
  'mdpi': 108,
  'hdpi': 162,
  'xhdpi': 216,
  'xxhdpi': 324,
  'xxxhdpi': 432,
};

const res = 'android/app/src/main/res';

void main() {
  testWidgets('generate icons', (tester) async {
    // Classic icon (older Android): full rounded app icon.
    for (final MapEntry(key: dpi, value: px) in androidLegacy.entries) {
      await _save(
        tester,
        TapfolioAppIcon(size: px.toDouble()),
        px,
        '$res/mipmap-$dpi/ic_launcher.png',
      );
    }

    // Adaptive icon (Android 8+): background and symbol are separate
    // layers. The symbol stays inside the 66dp "safe zone" in the middle.
    for (final MapEntry(key: dpi, value: px) in androidAdaptive.entries) {
      final size = px.toDouble();
      await _save(
        tester,
        SizedBox.square(
          dimension: size,
          child: const CustomPaint(painter: IconBackgroundPainter()),
        ),
        px,
        '$res/mipmap-$dpi/ic_launcher_background.png',
      );
      await _save(
        tester,
        SizedBox.square(
          dimension: size,
          child: Center(child: TapfolioMark(size: size * 0.52, onDark: true)),
        ),
        px,
        '$res/mipmap-$dpi/ic_launcher_foreground.png',
      );
    }

    // Web: browser tab icon and installable web-app icons.
    await _save(tester, const TapfolioAppIcon(size: 32), 32, 'web/favicon.png');
    for (final px in [192, 512]) {
      await _save(
        tester,
        TapfolioAppIcon(size: px.toDouble()),
        px,
        'web/icons/Icon-$px.png',
      );
      // "Maskable" icons fill the square; the device cuts the shape.
      await _save(
        tester,
        TapfolioAppIcon(size: px.toDouble(), rounded: false),
        px,
        'web/icons/Icon-maskable-$px.png',
      );
    }
  });
}

/// Draws [widget] at exactly [px] x [px] pixels and saves it as a PNG.
Future<void> _save(
  WidgetTester tester,
  Widget widget,
  int px,
  String path,
) async {
  tester.view.physicalSize = Size(px.toDouble(), px.toDouble());
  tester.view.devicePixelRatio = 1;

  final key = GlobalKey();
  await tester.pumpWidget(
    Directionality(
      textDirection: TextDirection.ltr,
      child: Center(
        child: RepaintBoundary(key: key, child: widget),
      ),
    ),
  );

  final boundary =
      key.currentContext!.findRenderObject()! as RenderRepaintBoundary;
  await tester.runAsync(() async {
    final image = await boundary.toImage();
    final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
    File(path)
      ..createSync(recursive: true)
      ..writeAsBytesSync(bytes!.buffer.asUint8List());
  });
  // ignore: avoid_print
  print('wrote $path ($px x $px)');
}
