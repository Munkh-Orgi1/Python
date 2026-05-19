import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../services/posture_detector.dart';

/// Big circular gauge showing live tilt + colored state.
class PostureGauge extends StatelessWidget {
  final double angle; // current tilt degrees
  final double threshold; // bad threshold degrees
  final PostureState state;

  const PostureGauge({
    super.key,
    required this.angle,
    required this.threshold,
    required this.state,
  });

  @override
  Widget build(BuildContext context) {
    final color = switch (state) {
      PostureState.good => const Color(0xFF00C896),
      PostureState.bad => const Color(0xFFFF5A5F),
      PostureState.unknown => Colors.grey,
    };

    final label = switch (state) {
      PostureState.good => 'GOOD',
      PostureState.bad => 'SLOUCHING',
      PostureState.unknown => 'STANDBY',
    };

    return SizedBox(
      width: 260,
      height: 260,
      child: CustomPaint(
        painter: _GaugePainter(
          angle: angle,
          threshold: threshold,
          color: color,
        ),
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                '${angle.toStringAsFixed(1)}°',
                style: TextStyle(
                  color: color,
                  fontSize: 48,
                  fontWeight: FontWeight.w700,
                  letterSpacing: -1,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                label,
                style: TextStyle(
                  color: color,
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  letterSpacing: 2,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _GaugePainter extends CustomPainter {
  final double angle;
  final double threshold;
  final Color color;

  _GaugePainter({
    required this.angle,
    required this.threshold,
    required this.color,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = math.min(size.width, size.height) / 2 - 14;

    // Track
    final track = Paint()
      ..color = Colors.white.withOpacity(0.08)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 14
      ..strokeCap = StrokeCap.round;
    canvas.drawCircle(center, radius, track);

    // Sweep proportional to angle (capped at 2x threshold).
    final maxAngle = math.max(threshold * 2, 1.0);
    final sweep = (angle / maxAngle).clamp(0.0, 1.0) * 2 * math.pi;

    final progress = Paint()
      ..shader = SweepGradient(
        colors: [color.withOpacity(0.3), color],
        startAngle: -math.pi / 2,
        endAngle: -math.pi / 2 + sweep,
      ).createShader(Rect.fromCircle(center: center, radius: radius))
      ..style = PaintingStyle.stroke
      ..strokeWidth = 14
      ..strokeCap = StrokeCap.round;

    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      -math.pi / 2,
      sweep == 0 ? 0.001 : sweep,
      false,
      progress,
    );

    // Threshold tick marker
    final tickAngle = -math.pi / 2 + (threshold / maxAngle) * 2 * math.pi;
    final tickStart = Offset(
      center.dx + (radius - 22) * math.cos(tickAngle),
      center.dy + (radius - 22) * math.sin(tickAngle),
    );
    final tickEnd = Offset(
      center.dx + (radius + 6) * math.cos(tickAngle),
      center.dy + (radius + 6) * math.sin(tickAngle),
    );
    final tickPaint = Paint()
      ..color = const Color(0xFFFF5A5F)
      ..strokeWidth = 3;
    canvas.drawLine(tickStart, tickEnd, tickPaint);
  }

  @override
  bool shouldRepaint(covariant _GaugePainter old) =>
      old.angle != angle || old.threshold != threshold || old.color != color;
}
