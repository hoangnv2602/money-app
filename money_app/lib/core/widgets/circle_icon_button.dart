import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

/// Nút tròn ở đầu những màn không có thanh tiêu đề (Tổng quan, Sổ giao dịch).
class CircleIconButton extends StatelessWidget {
  final IconData icon;
  final String? tooltip;
  final VoidCallback? onPressed;

  const CircleIconButton({super.key, required this.icon, this.tooltip, required this.onPressed});

  @override
  Widget build(BuildContext context) => IconButton(
        icon: Icon(icon, size: 20, color: AppTheme.textSecondary),
        tooltip: tooltip,
        style: IconButton.styleFrom(backgroundColor: AppTheme.cardColor),
        constraints: const BoxConstraints.tightFor(width: 40, height: 40),
        onPressed: onPressed,
      );
}
