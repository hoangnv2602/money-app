import 'dart:math' as math;

import 'package:flutter/material.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/category_icons.dart';

/// Một lát trong biểu đồ tròn: tỉ lệ phần trăm (0-100) và màu để vẽ.
class DonutSegment {
  final double percent;
  final Color color;

  const DonutSegment({required this.percent, required this.color});
}

const _spareColors = [
  Color(0xFF4C7DF0),
  Color(0xFF3DBE8B),
  Color(0xFFFFBE45),
  Color(0xFFF26D6D),
  Color(0xFF9A7AF2),
  Color(0xFF1EA7C9),
  Color(0xFFF283B6),
  Color(0xFF8CC152),
];

/// Màu từng lát: theo màu của icon để nhìn lát là biết danh mục. Hai icon cùng màu thì lát sau
/// lấy màu khác, không thì hai lát cạnh nhau dính thành một.
List<Color> donutColors(List<String?> icons) {
  final used = <Color>{};
  return [
    for (final (index, icon) in icons.indexed)
      () {
        final own = parseCategoryColor(categoryIconColor(icon));
        final color = used.contains(own)
            ? _spareColors.firstWhere((c) => !used.contains(c),
                orElse: () => _spareColors[index % _spareColors.length])
            : own;
        used.add(color);
        // Màu xanh đậm gần như chìm vào thẻ ở giao diện tối.
        return color.computeLuminance() < 0.12 ? AppTheme.onSurface(color) : color;
      }(),
  ];
}

/// Biểu đồ tròn rỗng giữa (donut), dùng cho phần "Báo cáo theo nhóm".
///
/// Chỉ vẽ vành khuyên — nhãn phần trăm/icon danh mục vẽ riêng bên ngoài (xem
/// `report_page.dart`), vì đặt nhãn toả tia quanh vành như bản thiết kế gốc cần định vị
/// theo toạ độ cực khá rườm rà cho lượng thông tin mang lại; một chú thích dạng danh
/// sách bên dưới vẫn truyền tải đúng số liệu, dễ đọc hơn trên màn hình nhỏ.
class DonutChart extends StatelessWidget {
  final List<DonutSegment> segments;
  final double size;
  final double strokeWidth;

  const DonutChart({
    super.key,
    required this.segments,
    this.size = 120,
    this.strokeWidth = 18,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(
        painter: _DonutPainter(segments: segments, strokeWidth: strokeWidth),
      ),
    );
  }
}

class _DonutPainter extends CustomPainter {
  final List<DonutSegment> segments;
  final double strokeWidth;

  _DonutPainter({required this.segments, required this.strokeWidth});

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = (math.min(size.width, size.height) - strokeWidth) / 2;
    final rect = Rect.fromCircle(center: center, radius: radius);

    final backgroundPaint = Paint()
      ..color = AppTheme.borderColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth;
    canvas.drawArc(rect, 0, 2 * math.pi, false, backgroundPaint);

    // Bắt đầu từ đỉnh (12 giờ), vẽ xuôi chiều kim đồng hồ — cùng hướng đọc số phần trăm
    // ghi cạnh mỗi lát.
    var start = -math.pi / 2;
    // Khe hở nhỏ giữa các lát để phân biệt bằng mắt khi hai danh mục màu gần giống nhau.
    const gap = 0.02;

    for (final segment in segments) {
      if (segment.percent <= 0) continue;

      final sweep = (segment.percent / 100) * 2 * math.pi;
      final paint = Paint()
        ..color = segment.color
        ..style = PaintingStyle.stroke
        ..strokeWidth = strokeWidth
        ..strokeCap = StrokeCap.butt;

      final drawSweep = math.max(sweep - gap, 0.0);
      canvas.drawArc(rect, start, drawSweep, false, paint);
      start += sweep;
    }
  }

  @override
  bool shouldRepaint(covariant _DonutPainter oldDelegate) =>
      oldDelegate.segments != segments ||
      oldDelegate.strokeWidth != strokeWidth;
}
