import 'dart:math' as math;
import 'package:flutter/material.dart';

/// Subtle decorative wave & contour field lines for banners and headers.
class AgriFieldPattern extends StatelessWidget {
  final Color color;
  final double opacity;

  const AgriFieldPattern({
    super.key,
    this.color = Colors.white,
    this.opacity = 0.08,
  });

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: CustomPaint(
        painter: _AgriFieldPainter(color: color.withOpacity(opacity), phase: 0),
        size: Size.infinite,
      ),
    );
  }
}

/// Continuous smooth motion graphic with flowing field waves and drifting orbs.
class AnimatedAgriMotionBackground extends StatefulWidget {
  final Color color;
  final double opacity;

  const AnimatedAgriMotionBackground({
    super.key,
    this.color = Colors.white,
    this.opacity = 0.10,
  });

  @override
  State<AnimatedAgriMotionBackground> createState() =>
      _AnimatedAgriMotionBackgroundState();
}

class _AnimatedAgriMotionBackgroundState
    extends State<AnimatedAgriMotionBackground>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 10),
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: AnimatedBuilder(
        animation: _controller,
        builder: (context, _) {
          return CustomPaint(
            painter: _AgriFieldPainter(
              color: widget.color.withOpacity(widget.opacity),
              phase: _controller.value * 2 * math.pi,
            ),
            size: Size.infinite,
          );
        },
      ),
    );
  }
}

class _AgriFieldPainter extends CustomPainter {
  final Color color;
  final double phase;

  _AgriFieldPainter({required this.color, required this.phase});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.6;

    for (int i = 0; i < 4; i++) {
      final path = Path();
      final yOffset = size.height * (0.24 + i * 0.19);
      final waveShift = math.sin(phase + i * 0.9) * 14;
      path.moveTo(0, yOffset + waveShift * 0.4);
      path.quadraticBezierTo(
        size.width * 0.25,
        yOffset - 22 + waveShift,
        size.width * 0.55,
        yOffset + 8 - waveShift * 0.6,
      );
      path.quadraticBezierTo(
        size.width * 0.8,
        yOffset + 30 + waveShift * 0.5,
        size.width,
        yOffset - 10 - waveShift * 0.4,
      );
      canvas.drawPath(path, paint);
    }

    final circlePaint = Paint()
      ..color = color
      ..style = PaintingStyle.fill;

    canvas.drawCircle(
      Offset(
        size.width * 0.88 + math.cos(phase) * 10,
        size.height * 0.22 + math.sin(phase) * 8,
      ),
      38,
      circlePaint,
    );
    canvas.drawCircle(
      Offset(
        size.width * 0.12 + math.sin(phase) * 10,
        size.height * 0.80 + math.cos(phase) * 8,
      ),
      26,
      circlePaint,
    );
    canvas.drawCircle(
      Offset(
        size.width * 0.52 + math.cos(phase * 0.5) * 14,
        size.height * 0.16 + math.sin(phase * 0.5) * 6,
      ),
      14,
      circlePaint,
    );
  }

  @override
  bool shouldRepaint(covariant _AgriFieldPainter oldDelegate) =>
      oldDelegate.color != color || oldDelegate.phase != phase;
}
