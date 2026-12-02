import 'package:flutter/material.dart';

import '../../theme/app_colors.dart';

/// The "searching for a sticker" animation (from the scan screen design):
/// a soft blue glow, a blue circle with a contactless icon in the middle,
/// and three thin blue rings that keep rippling outwards, like a phone
/// looking for an NFC tag.
///
/// It repeats while it is on screen. If the phone's "remove animations"
/// accessibility setting is on, the rings stand still (evenly spaced, like
/// the design).
class ScanPulse extends StatefulWidget {
  const ScanPulse({super.key, this.size = 200});

  /// Width and height of the rings area. The glow spreads a bit further.
  final double size;

  @override
  State<ScanPulse> createState() => _ScanPulseState();
}

class _ScanPulseState extends State<ScanPulse>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 2400),
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Start or stop when the accessibility setting changes.
    if (MediaQuery.disableAnimationsOf(context)) {
      _controller.stop();
      _controller.value = 0; // still frame: three evenly spaced rings
    } else if (!_controller.isAnimating) {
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
    final size = widget.size;
    final circle = size * 0.475; // 95 px when size = 200, as in the design

    return SizedBox.square(
      dimension: size,
      child: Stack(
        alignment: Alignment.center,
        clipBehavior: Clip.none,
        children: [
          // The big soft glow behind everything (does not move).
          IgnorePointer(
            child: OverflowBox(
              maxWidth: size * 2.6,
              maxHeight: size * 2.6,
              child: Container(
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: RadialGradient(
                    colors: [
                      AppColors.electricBlue.withValues(alpha: 0.85),
                      AppColors.electricBlue.withValues(alpha: 0.45),
                      AppColors.electricBlue.withValues(alpha: 0.12),
                      AppColors.electricBlue.withValues(alpha: 0),
                    ],
                    stops: const [0.0, 0.3, 0.6, 1.0],
                  ),
                ),
              ),
            ),
          ),
          // The rippling rings.
          AnimatedBuilder(
            animation: _controller,
            builder: (context, _) => CustomPaint(
              size: Size.square(size),
              painter: _RingsPainter(progress: _controller.value),
            ),
          ),
          // The blue circle with the contactless icon.
          Container(
            width: circle,
            height: circle,
            decoration: const BoxDecoration(
              shape: BoxShape.circle,
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [AppColors.glowBlue, AppColors.electricBlue],
              ),
            ),
            child: Icon(
              Icons.contactless_outlined,
              size: circle * 0.48,
              color: Colors.white,
            ),
          ),
        ],
      ),
    );
  }
}

/// Three thin rings, evenly spaced in time: each grows from just outside
/// the circle to the edge and fades out, then starts again.
class _RingsPainter extends CustomPainter {
  _RingsPainter({required this.progress});

  final double progress; // 0..1, repeating

  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);
    final minRadius = size.width * 0.27; // just outside the circle
    final maxRadius = size.width * 0.49;
    for (var i = 0; i < 3; i++) {
      final t = (progress + i / 3) % 1.0; // each ring is 1/3 behind the last
      final paint = Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.2
        ..color = AppColors.electricBlue.withValues(alpha: 1 - 0.75 * t);
      canvas.drawCircle(center, minRadius + (maxRadius - minRadius) * t, paint);
    }
  }

  @override
  bool shouldRepaint(_RingsPainter old) => old.progress != progress;
}
