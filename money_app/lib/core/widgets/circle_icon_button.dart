import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

/// Nút tròn ở đầu những màn không có thanh tiêu đề (Tổng quan, Sổ giao dịch).
class CircleIconButton extends StatelessWidget {
  final IconData icon;
  final String? tooltip;
  final VoidCallback? onPressed;

  /// Số hiện ở góc nút; 0 thì không hiện.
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
  Widget build(BuildContext context) {
    final button = IconButton(
      icon: Icon(icon, size: 20, color: onDark ? Colors.white : AppTheme.textSecondary),
      tooltip: tooltip,
      style: IconButton.styleFrom(
        backgroundColor: onDark ? Colors.white.withValues(alpha: 0.18) : AppTheme.cardColor,
        // Vùng bấm mặc định rộng hơn hình tròn nên trong thẻ nút bị thụt vào so với mép phải.
        tapTargetSize: onDark ? MaterialTapTargetSize.shrinkWrap : null,
      ),
      constraints: const BoxConstraints.tightFor(width: 40, height: 40),
      onPressed: onPressed,
    );
    if (badge <= 0) return button;

    return Stack(
      clipBehavior: Clip.none,
      children: [
        button,
        // Ở góc nút chứ không đè lên hình; bấm trúng số cũng là bấm nút.
        PositionedDirectional(top: -6, end: -6, child: IgnorePointer(child: _CountBadge(badge))),
      ],
    );
  }
}

class _CountBadge extends StatelessWidget {
  final int count;

  const _CountBadge(this.count);

  @override
  Widget build(BuildContext context) => Container(
        constraints: const BoxConstraints(minWidth: 20),
        height: 20,
        padding: const EdgeInsets.symmetric(horizontal: 4),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: AppTheme.errorColor,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: Colors.white, width: 1.5),
        ),
        child: Text(
          count > 9 ? '9+' : '$count',
          // Huy hiệu cao cố định, chữ phóng to theo máy sẽ bị cắt.
          textScaler: TextScaler.noScaling,
          style: const TextStyle(color: Colors.white, fontSize: 11, height: 1, fontWeight: FontWeight.w700),
        ),
      );
}
