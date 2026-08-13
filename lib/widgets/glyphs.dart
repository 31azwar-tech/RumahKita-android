import 'dart:math' as math;
import 'package:flutter/material.dart';

/// Ikon "Goal" (tumpukan koin / celengan tabung) — meniru path 'savings'
/// pada PWA (gaya Lucide "database"): elips atas + badan tabung + cincin.
class RkCoinGlyph extends StatelessWidget {
  final double size;
  final Color color;
  final double strokeWidth;
  const RkCoinGlyph({
    super.key,
    this.size = 26,
    this.color = Colors.white,
    this.strokeWidth = 2,
  });

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      size: Size(size, size),
      painter: _CoinPainter(color: color, strokeWidth: strokeWidth),
    );
  }
}

class _CoinPainter extends CustomPainter {
  final Color color;
  final double strokeWidth;
  _CoinPainter({required this.color, required this.strokeWidth});

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.width / 24.0; // path digambar pada viewBox 24
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeJoin = StrokeJoin.round
      ..strokeCap = StrokeCap.round;

    // konstanta (koordinat viewBox)
    const cx = 12.0, rx = 7.0, ry = 3.0;
    const topY = 7.0, botY = 17.0, midY = 12.0;

    Offset o(double x, double y) => Offset(x * s, y * s);
    Rect ellipse(double cy) =>
        Rect.fromCenter(center: o(cx, cy), width: rx * 2 * s, height: ry * 2 * s);

    // elips atas (penuh)
    canvas.drawOval(ellipse(topY), paint);
    // sisi kiri & kanan
    canvas.drawLine(o(cx - rx, topY), o(cx - rx, botY), paint);
    canvas.drawLine(o(cx + rx, topY), o(cx + rx, botY), paint);
    // lengkung bawah (setengah depan)
    canvas.drawArc(ellipse(botY), 0, math.pi, false, paint);
    // cincin tengah
    canvas.drawArc(ellipse(midY), 0, math.pi, false, paint);
  }

  @override
  bool shouldRepaint(covariant _CoinPainter old) =>
      old.color != color || old.strokeWidth != strokeWidth;
}
