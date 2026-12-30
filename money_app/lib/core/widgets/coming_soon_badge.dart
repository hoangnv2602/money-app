import 'package:flutter/material.dart';

import '../../l10n/app_localizations.dart';
import '../theme/app_theme.dart';

/// Nhãn cho tính năng đã có chỗ trong app nhưng chưa mở.
class ComingSoonBadge extends StatelessWidget {
  const ComingSoonBadge({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: AppTheme.warningColor.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        AppLocalizations.of(context)!.comingSoon,
        style: TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w600,
          // Vàng cam trên nền trắng quá nhạt để đọc chữ nhỏ.
          color: AppTheme.isDark ? AppTheme.warningColor : const Color(0xFFB45309),
        ),
      ),
    );
  }
}
