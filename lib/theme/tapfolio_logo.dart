import 'dart:math' as math;

import 'package:flutter/material.dart';

import 'app_colors.dart';
import 'app_theme.dart';

/// The Tapfolio logo, drawn in code (vector), so it is sharp at any size and
/// the signal waves can be animated one by one (see the startup animation).
///
/// Three pieces:
/// - [TapfolioMark]: the custom "T" symbol with 3 NFC waves.
/// - [TapfolioWordmark]: the symbol used as the "T" of "Tapfolio".
/// - [TapfolioAppIcon]: the symbol on a navy rounded square (app icon look).
///
/// The same drawing is used to generate the Android and web icons
/// (tool/generate_icons.dart), so every logo in the product matches.

/// The "T" symbol: a slanted top bar (the profile card), a cut stem, and
/// three signal waves coming out of the bar (the NFC tap).
class TapfolioMark extends StatelessWidget {
  const TapfolioMark({
    super.key,
    this.size = 48,
    this.onDark,
    this.waves = const [1, 1, 1],
  });

  final double size;

  /// White T for dark backgrounds, navy T for light ones.
  /// Null = decide from the current theme.
  final bool? onDark;

  /// How visible each wave is, from the inside out (0 = hidden, 1 = full).
  /// The startup animation changes these to make the waves pulse.
  final List<double> waves;

  @override
  Widget build(BuildContext context) {
    final dark = onDark ?? Theme.of(context).brightness == Brightness.dark;
    return Semantics(
      label: 'Tapfolio logo',
      image: true,
      child: CustomPaint(
        size: Size.square(size),
        painter: TapfolioMarkPainter(onDark: dark, waves: waves),
      ),
    );
  }
}

/// Draws the symbol inside a 100 x 100 grid, scaled to the given size.
class TapfolioMarkPainter extends CustomPainter {
  TapfolioMarkPainter({required this.onDark, this.waves = const [1, 1, 1]});

  final bool onDark;
  final List<double> waves;

  // ---- Shape of the T (in 100 x 100 grid units) ----
  // Top bar: a parallelogram, both ends cut at the same angle.
  static final _bar = Path()
    ..moveTo(14, 30)
    ..lineTo(68, 30)
    ..lineTo(61, 40)
    ..lineTo(6, 40)
    ..close();

  // Stem: straight on the left, slightly narrowing, cut to a point at the
  // bottom left.
  static final _stem = Path()
    ..moveTo(25, 40)
    ..lineTo(40, 40)
    ..lineTo(38, 75)
    ..lineTo(25, 90)
    ..close();

  // Waves: quarter circles around a point just past the bar's right end.
  static const _waveCenter = Offset(66, 33);
  static const _waveRadii = [10.0, 18.0, 26.0];
  static const _waveWidth = 5.4;
  static const _waveColors = [
    Color(0xFF9BB8FF), // inner: light blue
    Color(0xFF5C8DFF),
    AppColors.electricBlue, // outer: brand blue
  ];

  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    canvas.scale(size.width / 100, size.height / 100);

    // The T: soft gradient, like light falling on a card.
    final tColors = onDark
        ? const [Colors.white, Color(0xFFB6C6FF)]
        : const [AppColors.deepNavy, Color(0xFF2C3F8C)];
    final tPaint = Paint()
      ..isAntiAlias = true
      ..shader = LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: tColors,
      ).createShader(const Rect.fromLTWH(6, 30, 62, 60));
    canvas.drawPath(_bar, tPaint);
    canvas.drawPath(_stem, tPaint);

    // The waves, from the inside out.
    for (var i = 0; i < 3; i++) {
      final visible = i < waves.length ? waves[i].clamp(0.0, 1.0) : 1.0;
      if (visible == 0) continue;
      final paint = Paint()
        ..isAntiAlias = true
        ..style = PaintingStyle.stroke
        ..strokeWidth = _waveWidth
        ..strokeCap = StrokeCap.butt
        ..color = _waveColors[i].withValues(alpha: visible);
      // From pointing up (-95°) to pointing right (-15°).
      canvas.drawArc(
        Rect.fromCircle(center: _waveCenter, radius: _waveRadii[i]),
        _degrees(-95),
        _degrees(80),
        false,
        paint,
      );
    }
    canvas.restore();
  }

  static double _degrees(double d) => d * math.pi / 180;

  @override
  bool shouldRepaint(TapfolioMarkPainter old) =>
      old.onDark != onDark || old.waves != waves;
}

/// "Tapfolio" written with the custom symbol as its "T".
class TapfolioWordmark extends StatelessWidget {
  const TapfolioWordmark({
    super.key,
    this.height = 40,
    this.onDark,
    this.waves = const [1, 1, 1],
    this.lettersReveal = 1,
  });

  /// Height of the symbol. The letters are sized to match it.
  final double height;
  final bool? onDark;

  /// Passed to the symbol (see [TapfolioMark.waves]).
  final List<double> waves;

  /// How much of "apfolio" is shown: 0 = only the T symbol (centered),
  /// 1 = the full word. The startup animation slides it in with this.
  final double lettersReveal;

  @override
  Widget build(BuildContext context) {
    final dark = onDark ?? Theme.of(context).brightness == Brightness.dark;
    final textColor = dark ? AppColors.softWhite : AppColors.midnightNavy;
    final reveal = lettersReveal.clamp(0.0, 1.0);

    return Semantics(
      label: 'Tapfolio',
      excludeSemantics: true,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          TapfolioMark(size: height, onDark: dark, waves: waves),
          // Pull the letters in a little: the waves leave empty space at the
          // right of the symbol's box. (Outside the clip, so the "a" is
          // never cut off.)
          Transform.translate(
            offset: Offset(-height * 0.06, 0),
            // The letters' width grows from 0 to full, so the symbol moves
            // left as the word appears (and stays centered when hidden).
            child: ClipRect(
              child: Align(
                alignment: Alignment.centerLeft,
                widthFactor: reveal,
                child: Opacity(
                  opacity: reveal,
                  // Slide in from the right while revealing.
                  child: Transform.translate(
                    offset: Offset((1 - reveal) * height * 0.3, 0),
                    // Put the letters' baseline at 80% of the symbol's height,
                    // so the T's stem dips slightly below the line like a
                    // descender.
                    child: Baseline(
                      baseline: height * 0.80,
                      baselineType: TextBaseline.alphabetic,
                      child: Text(
                        'apfolio',
                        style: TextStyle(
                          fontFamily: AppTheme.fontFamily,
                          fontSize: height * 0.60,
                          fontWeight: FontWeight.w600,
                          letterSpacing: -height * 0.01,
                          height: 1,
                          color: textColor,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// The symbol on a navy rounded square with a soft blue glow
/// (the app icon look). [rounded] = false fills the whole square, which is
/// what Android and "maskable" web icons need (the system cuts the shape).
class TapfolioAppIcon extends StatelessWidget {
  const TapfolioAppIcon({super.key, this.size = 64, this.rounded = true});

  final double size;
  final bool rounded;

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(rounded ? size * 0.23 : 0);
    return Semantics(
      label: 'Tapfolio logo',
      image: true,
      excludeSemantics: true,
      child: ClipRRect(
        borderRadius: radius,
        child: SizedBox.square(
          dimension: size,
          child: CustomPaint(
            painter: const IconBackgroundPainter(),
            child: Center(child: TapfolioMark(size: size * 0.66, onDark: true)),
          ),
        ),
      ),
    );
  }
}

/// Navy square with a blue glow in the lower right and a hint of violet,
/// like the reference app icon.
class IconBackgroundPainter extends CustomPainter {
  const IconBackgroundPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    canvas.drawRect(rect, Paint()..color = AppColors.midnightNavy);
    canvas.drawRect(
      rect,
      Paint()
        ..shader = RadialGradient(
          center: const Alignment(1.0, 1.1),
          radius: 0.95,
          colors: [
            AppColors.electricViolet.withValues(alpha: 0.75),
            AppColors.electricBlue.withValues(alpha: 0.35),
            Colors.transparent,
          ],
          stops: const [0.0, 0.5, 1.0],
        ).createShader(rect),
    );
    canvas.drawRect(
      rect,
      Paint()
        ..shader = RadialGradient(
          center: const Alignment(-0.9, -1.0),
          radius: 1.0,
          colors: [
            AppColors.electricBlue.withValues(alpha: 0.30),
            Colors.transparent,
          ],
        ).createShader(rect),
    );
  }

  @override
  bool shouldRepaint(IconBackgroundPainter oldDelegate) => false;
}
