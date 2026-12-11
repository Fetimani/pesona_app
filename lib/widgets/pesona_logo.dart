import 'dart:math' as math;
import 'package:flutter/material.dart';

/// Logo Vektor Bunga Teratai Mekar (Concept 1 — Pesona Beauty & Fragrance)
class PesonaLotusLogo extends StatelessWidget {
  final double size;

  const PesonaLotusLogo({super.key, this.size = 44});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF3E193C), Color(0xFF230E22)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(size * 0.32),
        border: Border.all(
          color: const Color(0xFFF3B3B8).withOpacity(0.55),
          width: 1.2,
        ),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFFE15B64).withOpacity(0.22),
            blurRadius: 8,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      padding: EdgeInsets.all(size * 0.14),
      child: CustomPaint(
        painter: _LotusPetalPainter(),
      ),
    );
  }
}

class _LotusPetalPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final cx = w / 2;
    final bottomY = h * 0.86;

    final roseGoldGradient = const LinearGradient(
      colors: [
        Color(0xFFFFDFDC),
        Color(0xFFF4979C),
        Color(0xFFD95B66),
      ],
      begin: Alignment.topCenter,
      end: Alignment.bottomCenter,
    ).createShader(Rect.fromLTWH(0, 0, w, h));

    final softBackGradient = const LinearGradient(
      colors: [
        Color(0xFFF9C5C8),
        Color(0xFFC44D58),
      ],
      begin: Alignment.topCenter,
      end: Alignment.bottomCenter,
    ).createShader(Rect.fromLTWH(0, 0, w, h));

    final strokePaint = Paint()
      ..color = const Color(0xFFFFEFEF).withOpacity(0.75)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.9;

    void drawPetal(double angleRad, double lengthFactor, double widthFactor,
        Shader shader) {
      canvas.save();
      canvas.translate(cx, bottomY);
      canvas.rotate(angleRad);

      final len = h * lengthFactor;
      final wid = w * widthFactor;

      final path = Path()
        ..moveTo(0, 0)
        ..cubicTo(-wid, -len * 0.35, -wid * 0.85, -len * 0.80, 0, -len)
        ..cubicTo(wid * 0.85, -len * 0.80, wid, -len * 0.35, 0, 0)
        ..close();

      final fillPaint = Paint()
        ..shader = shader
        ..style = PaintingStyle.fill;

      canvas.drawPath(path, fillPaint);
      canvas.drawPath(path, strokePaint);
      canvas.restore();
    }

    drawPetal(-0.82, 0.56, 0.18, softBackGradient);
    drawPetal(0.82, 0.56, 0.18, softBackGradient);

    drawPetal(-0.46, 0.68, 0.21, roseGoldGradient);
    drawPetal(0.46, 0.68, 0.21, roseGoldGradient);

    drawPetal(0.0, 0.78, 0.23, roseGoldGradient);

    drawPetal(-1.12, 0.42, 0.14, softBackGradient);
    drawPetal(1.12, 0.42, 0.14, softBackGradient);

    final pearlPaint = Paint()
      ..color = const Color(0xFFFFF5F5)
      ..style = PaintingStyle.fill;
    canvas.drawCircle(
        Offset(cx, bottomY - h * 0.08), math.max(1.4, w * 0.045), pearlPaint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
