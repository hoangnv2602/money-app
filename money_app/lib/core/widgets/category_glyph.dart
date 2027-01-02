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
    canvas.scale(size.width / 24);
    canvas.drawCircle(const Offset(12, 12), 12, Paint()..color = color);
    for (final (path, paint) in layers) {
      canvas.drawPath(path, paint);
    }
  }

  @override
  bool shouldRepaint(_IconPainter old) => old.layers != layers || old.color != color;
}
