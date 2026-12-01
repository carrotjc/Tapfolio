import 'package:flutter/material.dart';

import '../../theme/tapfolio_logo.dart';

/// The "searching for a sticker" animation: rings that keep rippling out
/// from the Tapfolio symbol, like a phone looking for an NFC tag.
///
/// It repeats while it is on screen. If the phone's "remove animations"
/// accessibility setting is on, the rings are drawn standing still.
class ScanPulse extends StatefulWidget {
  const ScanPulse({super.key, this.size = 220});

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
      _controller.value = 0.35; // a nice still frame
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
    final scheme = Theme.of(context).colorScheme;
    final size = widget.size;

    return SizedBox.square(
      dimension: size,
      child: Stack(
        alignment: Alignment.center,
        children: [
          // The rippling rings.
          AnimatedBuilder(
            animation: _controller,
            builder: (context, _) => CustomPaint(
              size: Size.square(size),
              painter: _RingsPainter(
                progress: _controller.value,
                color: scheme.primary,
              ),
            ),
          ),
          // The symbol in a softly lit circle.
          Container(
            width: size * 0.42,
            height: size * 0.42,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: scheme.surfaceContainer,
              border: Border.all(color: scheme.primary.withValues(alpha: 0.5)),
              boxShadow: [
                BoxShadow(
                  color: scheme.primary.withValues(alpha: 0.35),
                  blurRadius: 32,
                ),
              ],
            ),
            child: TapfolioMark(size: size * 0.26),
          ),
        ],
      ),
    );
  }
}

/// Three rings, evenly spaced in time: each grows from the center circle to
/// the edge and fades out, then starts again.
class _RingsPainter extends CustomPainter {
  _RingsPainter({required this.progress, required this.color});

  final double progress; // 0..1, repeating
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);
    final minRadius = size.width * 0.21;
    final maxRadius = size.width * 0.5;
    for (var i = 0; i < 3; i++) {
      final t = (progress + i / 3) % 1.0; // each ring is 1/3 behind the last
      final paint = Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2
        ..color = color.withValues(alpha: 0.55 * (1 - t));
      canvas.drawCircle(center, minRadius + (maxRadius - minRadius) * t, paint);
    }
  }

  @override
  bool shouldRepaint(_RingsPainter old) => old.progress != progress;
}
