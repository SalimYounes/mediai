import 'dart:math';
import 'package:flutter/material.dart';

/// CustomPainter for the circular progress arc in the Objectif tab.
/// Draws a gradient arc from teal to green.
class CircularProgressPainter extends CustomPainter {
  final double progress; // 0.0 – 1.0
  final double strokeWidth;
  final Color trackColor;

  const CircularProgressPainter({
    required this.progress,
    this.strokeWidth = 14,
    this.trackColor = const Color(0xFFE0F2F1),
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = (size.width / 2) - strokeWidth / 2;

    // Track
    final trackPaint = Paint()
      ..color = trackColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round;
    canvas.drawCircle(center, radius, trackPaint);

    if (progress <= 0) return;

    // Gradient arc
    final rect = Rect.fromCircle(center: center, radius: radius);
    const gradient = SweepGradient(
      startAngle: -pi / 2,
      endAngle: -pi / 2 + 2 * pi,
      colors: [Color(0xFF0D7377), Color(0xFF00B894)],
      tileMode: TileMode.clamp,
    );
    final arcPaint = Paint()
      ..shader = gradient.createShader(rect)
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round;

    canvas.drawArc(
      rect,
      -pi / 2,
      2 * pi * progress,
      false,
      arcPaint,
    );
  }

  @override
  bool shouldRepaint(CircularProgressPainter old) =>
      old.progress != progress;
}

/// Widget that wraps [CircularProgressPainter] with an enter animation and a
/// count-up percentage text in the centre.
class AnimatedCircularProgress extends StatefulWidget {
  final double progress; // 0.0–1.0
  final double size;
  final Widget? centerChild;

  const AnimatedCircularProgress({
    super.key,
    required this.progress,
    this.size = 180,
    this.centerChild,
  });

  @override
  State<AnimatedCircularProgress> createState() =>
      _AnimatedCircularProgressState();
}

class _AnimatedCircularProgressState extends State<AnimatedCircularProgress>
    with SingleTickerProviderStateMixin {
  late AnimationController _ctrl;
  late Animation<double> _anim;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 1200));
    _anim = CurvedAnimation(parent: _ctrl, curve: Curves.easeOutCubic);
    _ctrl.forward();
  }

  @override
  void didUpdateWidget(AnimatedCircularProgress old) {
    super.didUpdateWidget(old);
    if (old.progress != widget.progress) {
      _ctrl.forward(from: 0);
    }
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _anim,
      builder: (context, _) {
        final animProgress = _anim.value * widget.progress;
        return SizedBox(
          width: widget.size,
          height: widget.size,
          child: CustomPaint(
            painter: CircularProgressPainter(progress: animProgress),
            child: Center(
              child: widget.centerChild ??
                  Text(
                    '${(animProgress * 100).round()}%',
                    style: const TextStyle(
                      fontSize: 32,
                      fontWeight: FontWeight.w900,
                      color: Color(0xFF0D7377),
                    ),
                  ),
            ),
          ),
        );
      },
    );
  }
}
