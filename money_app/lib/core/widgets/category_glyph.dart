import 'package:flutter/material.dart';
import 'package:path_parsing/path_parsing.dart';

import '../utils/category_icon_set.dart';
import '../utils/category_icons.dart';

/// Hình danh mục của riêng app (`icons/category-icons.mjs`): hình phẳng nhiều màu trên nền tròn.
/// Tên lạ thì hiện hình mặc định.
class CategoryIconTile extends StatelessWidget {
  final String? icon;

  /// Màu nền. Null = màu của chính icon.
  final Color? color;
  final double size;

  const CategoryIconTile(this.icon, {super.key, this.color, this.size = 40});

  @override
  Widget build(BuildContext context) => CustomPaint(
        size: Size.square(size),
        painter: _IconPainter(
          _layersOf(icon),
          color ?? parseCategoryColor(categoryIconColor(icon)),
        ),
      );
}

/// Khung cha (ListView, Column kéo giãn) có thể ép ô rộng hơn cỡ đã xin. Vẽ theo cạnh ngắn và đặt giữa, không thì hình phình
/// ra đè lên chữ bên dưới.
void _fit(Canvas canvas, Size size) {
  final side = size.shortestSide;
  canvas.translate((size.width - side) / 2, (size.height - side) / 2);
  canvas.scale(side / 24);
}

/// Cuộn sổ vẽ cùng vài hình lặp lại hàng trăm lần, chỉ đọc chuỗi đường nét một lần.
final _cache = <String, List<(Path, Paint)>>{};

List<(Path, Paint)> _layersOf(String? icon) {
  final name = categoryIconName(icon);
  return _cache[name] ??= [
    for (final layer in categoryIconArt[name]!.layers)
      (
        _parse(layer.d),
        Paint()
          ..color = Color(layer.color)
          ..style = layer.width == 0 ? PaintingStyle.fill : PaintingStyle.stroke
          ..strokeWidth = layer.width
          ..strokeCap = StrokeCap.round
          ..strokeJoin = StrokeJoin.round,
      ),
  ];
}

/// Hình của menu chính, một màu như [Icon]: mục đang mở nổi lên nhờ màu chứ không nhờ đổi hình.
class NavGlyph extends StatelessWidget {
  final NavIcon icon;
  final Color color;
  final double size;

  const NavGlyph(this.icon, {super.key, required this.color, this.size = 24});

  @override
  Widget build(BuildContext context) =>
      CustomPaint(size: Size.square(size), painter: _NavPainter(icon, color));
}

final _navPaths = <NavIcon, List<Path>>{};

class _NavPainter extends CustomPainter {
  final NavIcon icon;
  final Color color;

  const _NavPainter(this.icon, this.color);

  @override
  void paint(Canvas canvas, Size size) {
    _fit(canvas, size);
    final paths = _navPaths[icon] ??= [for (final layer in icon.layers) _parse(layer.d)];
    for (final (i, layer) in icon.layers.indexed) {
      canvas.drawPath(
        paths[i],
        Paint()
          ..color = layer.soft ? color.withValues(alpha: color.a * 0.38) : color
          ..style = layer.width == 0 ? PaintingStyle.fill : PaintingStyle.stroke
          ..strokeWidth = layer.width
          ..strokeCap = StrokeCap.round
          ..strokeJoin = StrokeJoin.round,
      );
    }
  }

  @override
  bool shouldRepaint(_NavPainter old) => old.icon != icon || old.color != color;
}

Path _parse(String data) {
  final proxy = _PathBuilder();
  writeSvgPathDataToPath(data, proxy);
  return proxy.path;
}

class _PathBuilder extends PathProxy {
  final path = Path();

  @override
  void moveTo(double x, double y) => path.moveTo(x, y);

  @override
  void lineTo(double x, double y) => path.lineTo(x, y);

  @override
  void cubicTo(double x1, double y1, double x2, double y2, double x3, double y3) =>
      path.cubicTo(x1, y1, x2, y2, x3, y3);

  @override
  void close() => path.close();
}

class _IconPainter extends CustomPainter {
  final List<(Path, Paint)> layers;
  final Color color;

  const _IconPainter(this.layers, this.color);

  @override
  void paint(Canvas canvas, Size size) {
    _fit(canvas, size);
    canvas.drawCircle(const Offset(12, 12), 12, Paint()..color = color);
    for (final (path, paint) in layers) {
      canvas.drawPath(path, paint);
    }
  }

  @override
  bool shouldRepaint(_IconPainter old) => old.layers != layers || old.color != color;
}
