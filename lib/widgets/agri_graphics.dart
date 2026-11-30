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
        painter: _AgriFieldPainter(color: color.withOpacity(opacity)),
        size: Size.infinite,
      ),
    );
  }
}

class _AgriFieldPainter extends CustomPainter {
  final Color color;

  _AgriFieldPainter({required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.6;

    for (int i = 0; i < 4; i++) {
      final path = Path();
      final yOffset = size.height * (0.28 + i * 0.18);
      path.moveTo(0, yOffset);
      path.quadraticBezierTo(
        size.width * 0.25,
        yOffset - 22,
        size.width * 0.55,
        yOffset + 8,
      );
      path.quadraticBezierTo(
        size.width * 0.8,
        yOffset + 32,
        size.width,
        yOffset - 10,
      );
      canvas.drawPath(path, paint);
    }

    final circlePaint = Paint()
      ..color = color
      ..style = PaintingStyle.fill;

    canvas.drawCircle(
      Offset(size.width * 0.88, size.height * 0.22),
      38,
      circlePaint,
    );
    canvas.drawCircle(
      Offset(size.width * 0.12, size.height * 0.82),
      26,
      circlePaint,
    );
  }

  @override
  bool shouldRepaint(covariant _AgriFieldPainter oldDelegate) =>
      oldDelegate.color != color;
}

