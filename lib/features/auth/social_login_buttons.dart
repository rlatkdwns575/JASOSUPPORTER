import 'package:flutter/material.dart';

/// Google · Kakao · Naver 원형 로고 버튼.
class SocialLoginButtons extends StatelessWidget {
  const SocialLoginButtons({
    super.key,
    required this.enabled,
    required this.onProvider,
  });

  final bool enabled;
  final ValueChanged<String> onProvider;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        _LogoButton(
          tooltip: 'Google',
          enabled: enabled,
          fill: Colors.white,
          border: const Color(0xFFE5E7EB),
          onPressed: () => onProvider('google'),
          child: const CustomPaint(
            size: Size(20, 20),
            painter: _GoogleMarkPainter(),
          ),
        ),
        const SizedBox(width: 16),
        _LogoButton(
          tooltip: 'Kakao',
          enabled: enabled,
          fill: const Color(0xFFFEE500),
          onPressed: () => onProvider('kakao'),
          child: const CustomPaint(
            size: Size(20, 20),
            painter: _KakaoMarkPainter(),
          ),
        ),
        const SizedBox(width: 16),
        _LogoButton(
          tooltip: 'Naver',
          enabled: enabled,
          fill: const Color(0xFF03C75A),
          onPressed: () => onProvider('naver'),
          child: const CustomPaint(
            size: Size(16, 16),
            painter: _NaverMarkPainter(),
          ),
        ),
      ],
    );
  }
}

class _LogoButton extends StatelessWidget {
  const _LogoButton({
    required this.tooltip,
    required this.enabled,
    required this.fill,
    required this.onPressed,
    required this.child,
    this.border,
  });

  final String tooltip;
  final bool enabled;
  final Color fill;
  final Color? border;
  final VoidCallback onPressed;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Opacity(
      opacity: enabled ? 1 : 0.4,
      child: Tooltip(
        message: tooltip,
        child: Material(
          color: fill,
          shape: CircleBorder(
            side: border == null ? BorderSide.none : BorderSide(color: border!),
          ),
          child: InkWell(
            customBorder: const CircleBorder(),
            onTap: enabled ? onPressed : null,
            child: SizedBox(
              width: 44,
              height: 44,
              child: Center(child: child),
            ),
          ),
        ),
      ),
    );
  }
}

class _GoogleMarkPainter extends CustomPainter {
  const _GoogleMarkPainter();

  static const List<({Color color, String data})> _parts = <({Color color, String data})>[
    (
      color: Color(0xFFEA4335),
      data:
          'M24 9.5c3.54 0 6.71 1.22 9.21 3.6l6.85-6.85C35.9 2.38 30.47 0 24 0 14.62 0 6.51 5.38 2.56 13.22l7.98 6.19C12.43 13.72 17.74 9.5 24 9.5z',
    ),
    (
      color: Color(0xFF4285F4),
      data:
          'M46.98 24.55c0-1.57-.15-3.09-.38-4.55H24v9.02h12.94c-.58 2.96-2.26 5.48-4.78 7.18l7.73 6c4.51-4.18 7.09-10.36 7.09-17.65z',
    ),
    (
      color: Color(0xFFFBBC05),
      data:
          'M10.53 28.59c-.48-1.45-.76-2.99-.76-4.59s.27-3.14.76-4.59l-7.98-6.19C.92 16.46 0 20.12 0 24c0 3.88.92 7.54 2.56 10.78l7.97-6.19z',
    ),
    (
      color: Color(0xFF34A853),
      data:
          'M24 48c6.48 0 11.93-2.13 15.89-5.81l-7.73-6c-2.15 1.45-4.92 2.3-8.16 2.3-6.26 0-11.57-4.22-13.47-9.91l-7.98 6.19C6.51 42.62 14.62 48 24 48z',
    ),
  ];

  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    canvas.scale(size.width / 48, size.height / 48);
    for (final ({Color color, String data}) part in _parts) {
      canvas.drawPath(_svgPath(part.data), Paint()..color = part.color);
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

Path _svgPath(String source) {
  final RegExp token = RegExp(r'[MmLlHhVvCcSsZz]|-?\d*\.?\d+(?:e[-+]?\d+)?');
  final List<String> tokens = token.allMatches(source).map((RegExpMatch match) => match.group(0)!).toList();
  final Path path = Path();
  int index = 0;
  String command = '';
  Offset current = Offset.zero;
  Offset start = Offset.zero;
  Offset? cubicControl;

  double read() => double.parse(tokens[index++]);

  Offset reflect(Offset? control, Offset point) {
    if (control == null) {
      return point;
    }
    return Offset(point.dx * 2 - control.dx, point.dy * 2 - control.dy);
  }

  while (index < tokens.length) {
    if (RegExp(r'^[A-Za-z]$').hasMatch(tokens[index])) {
      command = tokens[index++];
    }
    switch (command) {
      case 'M':
        current = Offset(read(), read());
        start = current;
        path.moveTo(current.dx, current.dy);
        command = 'L';
      case 'm':
        current = current + Offset(read(), read());
        start = current;
        path.moveTo(current.dx, current.dy);
        command = 'l';
      case 'L':
        current = Offset(read(), read());
        path.lineTo(current.dx, current.dy);
        cubicControl = null;
      case 'l':
        current = current + Offset(read(), read());
        path.lineTo(current.dx, current.dy);
        cubicControl = null;
      case 'H':
        current = Offset(read(), current.dy);
        path.lineTo(current.dx, current.dy);
        cubicControl = null;
      case 'h':
        current = Offset(current.dx + read(), current.dy);
        path.lineTo(current.dx, current.dy);
        cubicControl = null;
      case 'V':
        current = Offset(current.dx, read());
        path.lineTo(current.dx, current.dy);
        cubicControl = null;
      case 'v':
        current = Offset(current.dx, current.dy + read());
        path.lineTo(current.dx, current.dy);
        cubicControl = null;
      case 'C':
        final Offset control1 = Offset(read(), read());
        final Offset control2 = Offset(read(), read());
        final Offset end = Offset(read(), read());
        path.cubicTo(control1.dx, control1.dy, control2.dx, control2.dy, end.dx, end.dy);
        cubicControl = control2;
        current = end;
      case 'c':
        final Offset origin = current;
        final Offset control1 = origin + Offset(read(), read());
        final Offset control2 = origin + Offset(read(), read());
        final Offset end = origin + Offset(read(), read());
        path.cubicTo(control1.dx, control1.dy, control2.dx, control2.dy, end.dx, end.dy);
        cubicControl = control2;
        current = end;
      case 'S':
        final Offset control1 = reflect(cubicControl, current);
        final Offset control2 = Offset(read(), read());
        final Offset end = Offset(read(), read());
        path.cubicTo(control1.dx, control1.dy, control2.dx, control2.dy, end.dx, end.dy);
        cubicControl = control2;
        current = end;
      case 's':
        final Offset control1 = reflect(cubicControl, current);
        final Offset origin = current;
        final Offset control2 = origin + Offset(read(), read());
        final Offset end = origin + Offset(read(), read());
        path.cubicTo(control1.dx, control1.dy, control2.dx, control2.dy, end.dx, end.dy);
        cubicControl = control2;
        current = end;
      case 'Z':
      case 'z':
        path.close();
        current = start;
        cubicControl = null;
      default:
        index = tokens.length;
    }
  }
  return path;
}

class _KakaoMarkPainter extends CustomPainter {
  const _KakaoMarkPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final double side = size.shortestSide;
    final Paint paint = Paint()..color = const Color(0xFF191919);
    final RRect bubble = RRect.fromRectAndRadius(
      Rect.fromLTWH(side * 0.12, side * 0.18, side * 0.76, side * 0.52),
      Radius.circular(side * 0.16),
    );
    canvas.drawRRect(bubble, paint);
    final Path tail = Path()
      ..moveTo(side * 0.28, side * 0.66)
      ..lineTo(side * 0.22, side * 0.88)
      ..lineTo(side * 0.48, side * 0.66)
      ..close();
    canvas.drawPath(tail, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _NaverMarkPainter extends CustomPainter {
  const _NaverMarkPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final double side = size.shortestSide;
    final TextPainter painter = TextPainter(
      text: TextSpan(
        text: 'N',
        style: TextStyle(
          color: Colors.white,
          fontSize: side,
          fontWeight: FontWeight.w800,
          height: 1,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    painter.paint(
      canvas,
      Offset((size.width - painter.width) / 2, (size.height - painter.height) / 2),
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
