import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

/// Nút tròn ở đầu những màn không có thanh tiêu đề (Tổng quan, Sổ giao dịch).
class CircleIconButton extends StatelessWidget {
  final IconData icon;
  final String? tooltip;
  final VoidCallback? onPressed;

  /// Số hiện ở góc icon; 0 thì không hiện.
  final int badge;

  /// Nằm trên nền màu đậm.
  final bool onDark;

  const CircleIconButton({
    super.key,
    required this.icon,
    this.tooltip,
    required this.onPressed,
    this.onDark = false,
    this.badge = 0,
  });

  @override
  Widget build(BuildContext context) => IconButton(
        icon: Badge.count(
          count: badge,
          isLabelVisible: badge > 0,
          child: Icon(icon, size: 20, color: onDark ? Colors.white : AppTheme.textSecondary),
        ),
        tooltip: tooltip,
        style: IconButton.styleFrom(
          backgroundColor: onDark ? Colors.white.withValues(alpha: 0.18) : AppTheme.cardColor,
          // Vùng bấm mặc định rộng hơn hình tròn nên trong thẻ nút bị thụt vào so với mép phải.
          tapTargetSize: onDark ? MaterialTapTargetSize.shrinkWrap : null,
        ),
        constraints: const BoxConstraints.tightFor(width: 40, height: 40),
        onPressed: onPressed,
      );
}
