import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

/// Tên bảng trượt. Tay nắm phía trên do theme vẽ (`showDragHandle`), đừng tự vẽ thêm.
class SheetHeader extends StatelessWidget {
  final String title;
  final EdgeInsetsGeometry padding;

  const SheetHeader(
    this.title, {
    super.key,
    this.padding = const EdgeInsets.fromLTRB(20, 0, 20, 8),
  });

  @override
  Widget build(BuildContext context) => Padding(
        padding: padding,
        child: Text(
          title,
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w600,
            color: AppTheme.textPrimary,
          ),
        ),
      );
}
