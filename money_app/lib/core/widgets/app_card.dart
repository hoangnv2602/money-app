import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

/// Thẻ nền trắng bo góc. Dùng Material chứ không phải Container: nền vẽ bằng Container che mất
/// màu lúc chạm của các dòng bên trong, và không cắt màu đó theo góc bo.
class AppCard extends StatelessWidget {
  final Widget child;
  final double? width;
  final EdgeInsetsGeometry margin;
  final EdgeInsetsGeometry padding;

  /// Khác null = chạm được cả thẻ.
  final VoidCallback? onTap;
  final VoidCallback? onLongPress;

  const AppCard({
    super.key,
    required this.child,
    this.width,
    this.margin = EdgeInsets.zero,
    this.padding = EdgeInsets.zero,
    this.onTap,
    this.onLongPress,
  });

  @override
  Widget build(BuildContext context) {
    final content = Padding(padding: padding, child: child);

    return Padding(
      padding: margin,
      child: SizedBox(
        width: width,
        child: Material(
          color: AppTheme.cardColor,
          borderRadius: BorderRadius.circular(AppTheme.cardRadius),
          clipBehavior: Clip.antiAlias,
          child: onTap == null ? content : InkWell(onTap: onTap, onLongPress: onLongPress, child: content),
        ),
      ),
    );
  }
}
