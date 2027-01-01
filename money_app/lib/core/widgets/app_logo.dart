import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

/// Logo của app: chữ C khép thành vòng, đồng xu nằm ở chỗ hở. Bản gốc là `docs/logo.svg`; sửa hình
/// thì sửa cả `ic_launcher_foreground.xml`, `ic_notification.xml` và các ảnh icon.
class AppLogo extends StatelessWidget {
  final double size;

  const AppLogo({super.key, this.size = 72});

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
        child: CustomPaint(
          size: Size.square(size),
          painter: _LogoPainter(ring: AppTheme.primaryColor, coin: AppTheme.warningColor),
        ),
      );
}

class _LogoPainter extends CustomPainter {
  final Color ring;
  final Color coin;

  const _LogoPainter({required this.ring, required this.coin});

  @override
  void paint(Canvas canvas, Size size) {
    // Khung thật của hình là 18,5 đơn vị, không tính lề của ô 24.
    final unit = size.width / 18.5;
    final center = Offset(9.1 * unit, size.height / 2);
    const gap = 48 * math.pi / 180;

    canvas
      ..drawArc(
        Rect.fromCircle(center: center, radius: 7 * unit),
        gap,
        2 * math.pi - 2 * gap,
        false,
        Paint()
          ..color = ring
          ..style = PaintingStyle.stroke
          ..strokeCap = StrokeCap.round
          ..strokeWidth = 4.2 * unit,
      )
      ..drawCircle(center + Offset(7 * unit, 0), 2.4 * unit, Paint()..color = coin);
  }

  @override
  bool shouldRepaint(_LogoPainter old) => old.ring != ring || old.coin != coin;
}
