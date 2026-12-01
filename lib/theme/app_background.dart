import 'dart:math' as math;

import 'package:flutter/material.dart';

import 'app_colors.dart';

/// The app background, behind every screen:
/// - Dark mode: a deep navy-to-black gradient (top to bottom) with two soft
///   glows: electric blue near the top, a lighter blue bottom-right.
/// - Light mode: a soft off-white gradient with faint glows.
///
/// The glows drift slowly, so the screen feels alive without distracting.
/// - "Remove animations" turned on in the phone's settings: the glows stand
///   still.
/// - Every screen has its own AppBackground, but they all follow the same
///   clock ([_clock]), so the glows don't jump when you open a new screen.
///
/// It is only a decoration: put the screen's content in [child].
class AppBackground extends StatefulWidget {
  const AppBackground({super.key, required this.child});

  final Widget child;

  /// One full loop of the drifting movement.
  static const period = Duration(seconds: 18);

  @override
  State<AppBackground> createState() => _AppBackgroundState();
}

/// Shared clock for all backgrounds (starts when the app starts).
final _clock = Stopwatch()..start();

class _AppBackgroundState extends State<AppBackground>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: AppBackground.period,
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.disableAnimationsOf(context)) {
      _controller.stop(); // still picture
    } else if (!_controller.isAnimating) {
      // Continue from the shared clock, then loop forever.
      final ms = AppBackground.period.inMilliseconds;
      _controller.value = (_clock.elapsedMilliseconds % ms) / ms;
      _controller.repeat();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    // Three layers on top of each other (a Stack):
    // 1. the gradient, 2. the glows, 3. the screen itself.
    return Stack(
      fit: StackFit.expand,
      children: [
        DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: isDark
                  ? const [AppColors.navyTop, AppColors.black]
                  : const [AppColors.offWhiteTop, AppColors.offWhiteBottom],
            ),
          ),
        ),
        // Only the painter repaints on every frame; the screen on top
        // (child) is not rebuilt.
        // RepaintBoundary: the moving glows repaint alone, not the screen.
        RepaintBoundary(
          child: CustomPaint(
            painter: _GlowPainter(
              progress: _controller,
              // Softer glows in light mode so text stays easy to read.
              strength: isDark ? 1.0 : 0.35,
            ),
          ),
        ),
        widget.child,
      ],
    );
  }
}

/// Paints the two blurry blue glows.
///
/// A glow is a radial gradient (solid blue in the middle, fading to
/// transparent), squeezed into a tilted oval. That looks like a blurred
/// shape but is much cheaper than a real blur.
class _GlowPainter extends CustomPainter {
  _GlowPainter({required this.progress, required this.strength})
    : super(repaint: progress);

  final Animation<double> progress;
  final double strength;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final angle = progress.value * 2 * math.pi; // 0 .. one full circle

    // Top glow: wide, tilted, slowly swaying left and right.
    _glow(
      canvas,
      center: Offset(
        w * (0.50 + 0.10 * math.sin(angle)),
        h * (-0.03 + 0.025 * math.cos(angle)),
      ),
      radiusX: w * (0.95 + 0.06 * math.sin(angle * 2)),
      radiusY: w * 0.45,
      rotation: -0.37 + 0.10 * math.sin(angle), // about -21°, wobbling
      opacity: 0.8,
      color: AppColors.electricBlue,
    );

    // Bottom-right glow: smaller, drifting the other way.
    _glow(
      canvas,
      center: Offset(
        w * (1.0 - 0.07 * math.cos(angle)),
        h * (1.02 - 0.03 * math.sin(angle + 1)),
      ),
      radiusX: w * 0.55,
      radiusY: w * (0.75 + 0.05 * math.cos(angle * 2)),
      rotation: -0.68 + 0.12 * math.cos(angle), // about -39°
      opacity: 0.6,
      color: AppColors.glowBlue,
    );
  }

  void _glow(
    Canvas canvas, {
    required Offset center,
    required double radiusX,
    required double radiusY,
    required double rotation,
    required double opacity,
    required Color color,
  }) {
    canvas.save();
    canvas.translate(center.dx, center.dy);
    canvas.rotate(rotation);
    canvas.scale(radiusX, radiusY); // a circle of radius 1 becomes the oval
    final circle = Rect.fromCircle(center: Offset.zero, radius: 1);
    canvas.drawOval(
      circle,
      Paint()
        ..shader = RadialGradient(
          colors: [
            color.withValues(alpha: opacity * strength),
            color.withValues(alpha: opacity * 0.35 * strength),
            color.withValues(alpha: 0),
          ],
          stops: const [0.0, 0.45, 1.0],
        ).createShader(circle),
    );
    canvas.restore();
  }

  @override
  bool shouldRepaint(_GlowPainter oldDelegate) =>
      oldDelegate.strength != strength || oldDelegate.progress != progress;
}
