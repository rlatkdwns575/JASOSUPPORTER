import 'dart:ui' as ui;

import 'package:flutter/material.dart';

/// 앱 마크. 검은 상자 없이, 푸른 그라데이션 형태만 그린다.
class AppBrandMark extends StatelessWidget {
  const AppBrandMark({super.key, this.size = 28});

  final double size;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(painter: _JasoMarkPainter()),
    );
  }
}

class _JasoMarkPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final double s = size.shortestSide;
    canvas.save();
    canvas.translate((size.width - s) / 2, (size.height - s) / 2);

    final Paint fill = Paint()
      ..shader = ui.Gradient.linear(
        Offset(s * 0.1, s * 0.9),
        Offset(s * 0.9, s * 0.1),
        const [Color(0xFF1D74F8), Color(0xFF7C6BF2)],
      );

    final Path pebble = Path()
      ..moveTo(s * 0.52, s * 0.10)
      ..cubicTo(s * 0.86, s * 0.08, s * 0.98, s * 0.36, s * 0.86, s * 0.56)
      ..cubicTo(s * 0.76, s * 0.74, s * 0.58, s * 0.66, s * 0.46, s * 0.76)
      ..cubicTo(s * 0.26, s * 0.92, s * 0.06, s * 0.74, s * 0.12, s * 0.50)
      ..cubicTo(s * 0.18, s * 0.26, s * 0.24, s * 0.12, s * 0.52, s * 0.10)
      ..close();
    canvas.drawPath(pebble, fill);

    canvas.drawOval(
      Rect.fromLTWH(s * 0.30, s * 0.24, s * 0.22, s * 0.14),
      Paint()..color = const Color(0x66FFFFFF),
    );

    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _JasoMarkPainter old) => false;
}
