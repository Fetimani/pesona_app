import 'package:flutter/material.dart';

/// Ilustrasi Kode QRIS statis/dinamis bergaya nyata untuk pembayaran instan
class QrisCodeBox extends StatelessWidget {
  final String referenceCode;
  final double size;

  const QrisCodeBox({
    super.key,
    required this.referenceCode,
    this.size = 156,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFE5D4D4), width: 1.2),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'QRIS',
                style: TextStyle(
                  fontWeight: FontWeight.w900,
                  fontSize: 15,
                  letterSpacing: 1.2,
                  color: Color(0xFF2D142C),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                decoration: BoxDecoration(
                  color: const Color(0xFFF9ECEC),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: const Text(
                  'GPN • Nasional',
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFFE15B64),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          SizedBox(
            width: size,
            height: size,
            child: CustomPaint(
              painter: _QrisPatternPainter(seedText: referenceCode),
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            'NMID: ID1026008849210 • Pesona Store',
            style: TextStyle(
              fontSize: 10,
              fontWeight: FontWeight.w600,
              color: Colors.black54,
            ),
          ),
        ],
      ),
    );
  }
}

class _QrisPatternPainter extends CustomPainter {
  final String seedText;
  _QrisPatternPainter({required this.seedText});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = const Color(0xFF2D142C)
      ..style = PaintingStyle.fill;

    const grid = 21;
    final cell = size.width / grid;

    void drawFinder(int gx, int gy) {
      canvas.drawRect(
        Rect.fromLTWH(gx * cell, gy * cell, 7 * cell, 7 * cell),
        paint,
      );
      canvas.drawRect(
        Rect.fromLTWH((gx + 1) * cell, (gy + 1) * cell, 5 * cell, 5 * cell),
        Paint()..color = Colors.white,
      );
      canvas.drawRect(
        Rect.fromLTWH((gx + 2) * cell, (gy + 2) * cell, 3 * cell, 3 * cell),
        paint,
      );
    }

    drawFinder(0, 0);
    drawFinder(grid - 7, 0);
    drawFinder(0, grid - 7);

    int hash = seedText.codeUnits.fold(17, (acc, c) => acc * 31 + c);

    for (int y = 0; y < grid; y++) {
      for (int x = 0; x < grid; x++) {
        final inTopLeft = x < 8 && y < 8;
        final inTopRight = x >= grid - 8 && y < 8;
        final inBottomLeft = x < 8 && y >= grid - 8;
        final inCenterLogo = x >= 8 && x <= 12 && y >= 8 && y <= 12;
        if (inTopLeft || inTopRight || inBottomLeft || inCenterLogo) continue;

        final bit = ((hash >> ((x + y * 3) % 16)) ^ (x * 7 + y * 13)) & 1;
        if (bit == 1) {
          canvas.drawRRect(
            RRect.fromRectAndRadius(
              Rect.fromLTWH(
                  x * cell + 0.6, y * cell + 0.6, cell - 1.2, cell - 1.2),
              const Radius.circular(1.5),
            ),
            paint,
          );
        }
      }
    }

    // Emblem tengah QRIS
    final centerRect = Rect.fromLTWH(8.3 * cell, 8.3 * cell, 4.4 * cell, 4.4 * cell);
    canvas.drawRRect(
      RRect.fromRectAndRadius(centerRect, const Radius.circular(6)),
      Paint()..color = const Color(0xFFE15B64),
    );
    final innerRect = Rect.fromLTWH(9.3 * cell, 9.3 * cell, 2.4 * cell, 2.4 * cell);
    canvas.drawRRect(
      RRect.fromRectAndRadius(innerRect, const Radius.circular(3)),
      Paint()..color = Colors.white,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
