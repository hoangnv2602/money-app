import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

/// Nhãn của bộ lọc đang bật, bấm ✕ để bỏ.
///
/// Bộ lọc nằm trong nút ba chấm nên phải có dấu hiệu bên ngoài: không thì danh sách
/// thiếu khoản mà người dùng tưởng mất dữ liệu.
class ActiveFilterTag extends StatelessWidget {
  final String label;
  final String clearTooltip;
  final VoidCallback onClear;

  const ActiveFilterTag({
    super.key,
    required this.label,
    required this.clearTooltip,
    required this.onClear,
  });

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: AlignmentDirectional.centerStart,
      child: InputChip(
        label: Text(label),
        labelStyle: TextStyle(
          fontSize: 13,
          fontWeight: FontWeight.w600,
          color: AppTheme.primaryColor,
        ),
        backgroundColor: AppTheme.primaryColor.withValues(alpha: 0.1),
        side: BorderSide.none,
        shape: const StadiumBorder(),
        deleteIcon: const Icon(Icons.close, size: 16),
        deleteIconColor: AppTheme.primaryColor,
        deleteButtonTooltipMessage: clearTooltip,
        onDeleted: onClear,
      ),
    );
  }
}
