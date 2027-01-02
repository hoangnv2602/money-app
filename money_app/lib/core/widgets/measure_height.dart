import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';

/// Báo chiều cao thật của [child] mỗi khi nó đổi, để chỗ khác chừa đúng khoảng trống.
class MeasureHeight extends SingleChildRenderObjectWidget {
  final ValueChanged<double> onChanged;

  const MeasureHeight({super.key, required this.onChanged, required Widget super.child});

  @override
  RenderObject createRenderObject(BuildContext context) => _RenderMeasureHeight(onChanged);

  @override
  void updateRenderObject(BuildContext context, covariant RenderObject renderObject) =>
      (renderObject as _RenderMeasureHeight).onChanged = onChanged;
}

class _RenderMeasureHeight extends RenderProxyBox {
  ValueChanged<double> onChanged;
  double? _reported;

  _RenderMeasureHeight(this.onChanged);

  @override
  void performLayout() {
    super.performLayout();
    if (size.height == _reported) return;
    _reported = size.height;
    // Đang dàn trang thì không được dựng lại widget, phải chờ hết khung hình.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (attached) onChanged(size.height);
    });
  }
}
