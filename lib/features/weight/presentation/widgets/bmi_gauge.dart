import 'package:flutter/material.dart';

/// Animated horizontal BMI gauge bar with 4 color zones and moving dot indicator.
class BmiGauge extends StatefulWidget {
  final double bmi;
  const BmiGauge({super.key, required this.bmi});

  @override
  State<BmiGauge> createState() => _BmiGaugeState();
}

class _BmiGaugeState extends State<BmiGauge>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _animation;
  double _oldBmi = 0;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 800));
    _animation =
        CurvedAnimation(parent: _controller, curve: Curves.easeOutCubic);
    _controller.forward();
    _oldBmi = widget.bmi;
  }

  @override
  void didUpdateWidget(BmiGauge oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.bmi != widget.bmi) {
      _oldBmi = oldWidget.bmi;
      _controller.forward(from: 0);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  /// Maps a BMI value to a 0–1 position on the gauge.
  double _bmiToFraction(double bmi) {
    // Range displayed: 10 – 40
    return ((bmi - 10) / 30).clamp(0.0, 1.0);
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        AnimatedBuilder(
          animation: _animation,
          builder: (context, _) {
            final animatedBmi =
                _oldBmi + (_animation.value * (widget.bmi - _oldBmi));
            final fraction = _bmiToFraction(animatedBmi);

            return LayoutBuilder(builder: (context, constraints) {
              final width = constraints.maxWidth;
              const barHeight = 14.0;
              const dotRadius = 9.0;

              return Stack(
                clipBehavior: Clip.none,
                children: [
                  // Zone bar
                  ClipRRect(
                    borderRadius: BorderRadius.circular(barHeight / 2),
                    child: SizedBox(
                      height: barHeight,
                      child: Row(
                        children: [
                          Expanded(
                              flex: 17,
                              child: Container(color: const Color(0xFF3B82F6))), // blue — underweight
                          Expanded(
                              flex: 65,
                              child: Container(color: const Color(0xFF22C55E))), // green — normal
                          Expanded(
                              flex: 50,
                              child: Container(color: const Color(0xFFF97316))), // orange — overweight
                          Expanded(
                              flex: 68,
                              child: Container(color: const Color(0xFFEF4444))), // red — obese
                        ],
                      ),
                    ),
                  ),
                  // Dot indicator
                  Positioned(
                    left: (fraction * width) - dotRadius,
                    top: (barHeight / 2) - dotRadius,
                    child: Container(
                      width: dotRadius * 2,
                      height: dotRadius * 2,
                      decoration: BoxDecoration(
                        color: Colors.white,
                        shape: BoxShape.circle,
                        border: Border.all(
                            color: _zoneColor(animatedBmi), width: 3),
                        boxShadow: [
                          BoxShadow(
                              color: _zoneColor(animatedBmi).withValues(alpha: 0.5),
                              blurRadius: 6),
                        ],
                      ),
                    ),
                  ),
                ],
              );
            });
          },
        ),
        const SizedBox(height: 6),
        const Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text('Insuffisant', style: TextStyle(fontSize: 9, color: Color(0xFF3B82F6), fontWeight: FontWeight.w600)),
            Text('Normal', style: TextStyle(fontSize: 9, color: Color(0xFF22C55E), fontWeight: FontWeight.w600)),
            Text('Surpoids', style: TextStyle(fontSize: 9, color: Color(0xFFF97316), fontWeight: FontWeight.w600)),
            Text('Obèse', style: TextStyle(fontSize: 9, color: Color(0xFFEF4444), fontWeight: FontWeight.w600)),
          ],
        ),
      ],
    );
  }

  Color _zoneColor(double bmi) {
    if (bmi < 18.5) return const Color(0xFF3B82F6);
    if (bmi < 25.0) return const Color(0xFF22C55E);
    if (bmi < 30.0) return const Color(0xFFF97316);
    return const Color(0xFFEF4444);
  }
}
