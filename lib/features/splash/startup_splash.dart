import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../theme/app_colors.dart';
import '../../theme/tapfolio_logo.dart';

/// Branded startup animation, shown once when the app opens.
///
/// It plays ON TOP of [child] (the real first screen), so the app keeps
/// starting underneath (checking who is signed in, loading data) and
/// nothing waits for the animation. When it ends it fades away and only
/// [child] is left. It never plays again while the app is open (signing
/// out, going back, etc. do not replay it).
///
/// Timeline (about 2.6 seconds):
///   1. Appear    - the T symbol fades in with a soft blue glow.
///   2. Tap       - the 3 waves light up one by one, rings ripple out,
///                  then the waves pulse again (like a phone finding a tag).
///   3. Wordmark  - "apfolio" slides in beside the T; the glow brightens.
///   4. Enter app - everything fades out and the app shows through.
///
/// If the phone's "remove animations" accessibility setting is on, a short
/// still version is shown instead (no movement).
class StartupSplash extends StatefulWidget {
  const StartupSplash({super.key, required this.child});

  final Widget child;

  static const duration = Duration(milliseconds: 2600);
  static const reducedDuration = Duration(milliseconds: 700);

  @override
  State<StartupSplash> createState() => _StartupSplashState();
}

class _StartupSplashState extends State<StartupSplash>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: StartupSplash.duration,
    // Keep our own timing. By default Flutter shortens animations to almost
    // nothing when "remove animations" is on; we already show a still
    // version then, and it should stay visible for its short duration.
    animationBehavior: AnimationBehavior.preserve,
  );
  bool _started = false;
  bool _reducedMotion = false;
  bool _done = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Started here (not in initState) because reading the accessibility
    // setting needs the context. `_started` makes sure it runs only once.
    if (_started) return;
    _started = true;
    _reducedMotion = MediaQuery.disableAnimationsOf(context);
    if (_reducedMotion) _controller.duration = StartupSplash.reducedDuration;
    _controller.forward().whenComplete(() {
      if (mounted) setState(() => _done = true);
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // The child always stays in the same place in the tree, so its state
    // (for example what the user typed) is kept when the splash goes away.
    return Stack(
      children: [
        // Screen readers ignore the app underneath while the splash shows.
        ExcludeSemantics(excluding: !_done, child: widget.child),
        if (!_done)
          Positioned.fill(
            // Taps cannot reach the app underneath during the animation.
            child: AbsorbPointer(
              key: const Key('startup-splash'),
              child: AnimatedBuilder(
                animation: _controller,
                builder: (context, _) => _SplashFrame(
                  t: _controller.value,
                  reducedMotion: _reducedMotion,
                ),
              ),
            ),
          ),
      ],
    );
  }
}

/// One frame of the animation, for a time [t] from 0.0 (start) to 1.0 (end).
class _SplashFrame extends StatelessWidget {
  const _SplashFrame({required this.t, required this.reducedMotion});

  final double t;
  final bool reducedMotion;

  /// Progress of one part of the timeline: 0 before [start], 1 after
  /// [end], eased in between.
  double _part(double start, double end, [Curve curve = Curves.easeOutCubic]) {
    final x = ((t - start) / (end - start)).clamp(0.0, 1.0);
    return curve.transform(x);
  }

  /// A smooth bump: 0 far from [center], 1 exactly at [center].
  double _bump(double center, double width) {
    final x = (t - center) / width;
    return math.exp(-x * x * 4);
  }

  static const _markHeight = 72.0;

  @override
  Widget build(BuildContext context) {
    final double appear, glow, letters, exit;
    final List<double> waves;
    final List<double> ripples;

    if (reducedMotion) {
      // Still version: full logo straight away, then a gentle fade out.
      appear = 1;
      glow = 0.55;
      letters = 1;
      waves = const [1, 1, 1];
      ripples = const [];
      exit = _part(0.55, 1.0, Curves.easeIn);
    } else {
      // 1. Appear
      appear = _part(0.0, 0.22);
      // 2. Tap: each wave lights up a little after the previous one, then
      //    all three dip and light up again in order (the "pulse").
      waves = [
        for (var i = 0; i < 3; i++)
          _part(0.22 + 0.07 * i, 0.32 + 0.07 * i) *
              (1 - 0.6 * _bump(0.50 + 0.05 * i, 0.07)),
      ];
      // Two rings ripple outward from the waves.
      ripples = [
        _part(0.28, 0.58, Curves.easeOut),
        _part(0.42, 0.72, Curves.easeOut),
      ];
      // 3. Wordmark + glow highlight
      letters = _part(0.58, 0.82);
      glow = 0.5 * _part(0.04, 0.35) + 0.4 * _bump(0.72, 0.10);
      // 4. Enter app
      exit = _part(0.86, 1.0, Curves.easeIn);
    }

    return Opacity(
      opacity: 1 - exit,
      child: Transform.scale(
        scale: 1 + 0.04 * exit, // slight zoom while fading into the app
        // Material (not just a color) so the text gets proper text styles;
        // same navy as the native splash, so the hand-over is invisible.
        child: Material(
          color: AppColors.midnightNavy,
          child: Stack(
            alignment: Alignment.center,
            children: [
              // Soft blue glow behind the logo.
              Container(
                width: 340,
                height: 340,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: RadialGradient(
                    colors: [
                      AppColors.electricBlue.withValues(alpha: 0.45 * glow),
                      AppColors.electricViolet.withValues(alpha: 0.15 * glow),
                      Colors.transparent,
                    ],
                    stops: const [0.0, 0.45, 1.0],
                  ),
                ),
              ),
              // Ripple rings, starting where the waves are on the symbol.
              if (ripples.isNotEmpty)
                CustomPaint(
                  size: const Size.square(_markHeight),
                  painter: _RipplePainter(ripples),
                ),
              Opacity(
                opacity: appear,
                child: Transform.scale(
                  scale: 0.9 + 0.1 * appear,
                  // Shrinks the logo on very narrow screens instead of
                  // letting it overflow.
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 24),
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: TapfolioWordmark(
                        height: _markHeight,
                        onDark: true,
                        waves: waves,
                        lettersReveal: letters,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Thin blue rings that grow and fade, centered on the symbol's waves.
/// Each value in [rings] is that ring's progress (0 = start, 1 = gone).
class _RipplePainter extends CustomPainter {
  _RipplePainter(this.rings);

  final List<double> rings;

  @override
  void paint(Canvas canvas, Size size) {
    // Where the waves start on the symbol (same point as in the logo
    // drawing: 66% across, 33% down).
    final center = Offset(size.width * 0.66, size.height * 0.33);
    for (final progress in rings) {
      if (progress <= 0 || progress >= 1) continue;
      final paint = Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2
        ..color = AppColors.electricBlue.withValues(
          alpha: 0.6 * (1 - progress),
        );
      canvas.drawCircle(center, size.width * (0.3 + 1.6 * progress), paint);
    }
  }

  @override
  bool shouldRepaint(_RipplePainter old) => true;
}
