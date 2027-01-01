import 'package:flutter/material.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../l10n/app_localizations.dart';

/// Lối tắt tới những màn hình không nằm sẵn ở thanh dưới hay nút cộng.
///
/// Ô đầu là ghi nhanh bằng một câu chứ không phải form thêm giao dịch: form đã có nút cộng
/// ở thanh dưới. Cũng cố ý **không** lặp lại ví hay ngân sách: hai thứ đó đã là tab riêng, đặt thêm ở đây
/// chỉ tổ chiếm chỗ của những màn hình đang bị chôn trong menu Tài khoản.
class QuickActions extends StatelessWidget {
  final VoidCallback onQuickEntry;
  final VoidCallback onGoals;
  final VoidCallback onReminders;
  final VoidCallback onSubscription;

  const QuickActions({
    super.key,
    required this.onQuickEntry,
    required this.onGoals,
    required this.onReminders,
    required this.onSubscription,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(l10n.quickActions, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
        const SizedBox(height: 16),
        IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(
                child: _buildActionButton(
                  icon: Icons.bolt_outlined,
                  label: l10n.quickEntry,
                  color: AppTheme.primaryColor,
                  onTap: onQuickEntry,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _buildActionButton(
                  icon: Icons.flag_outlined,
                  label: l10n.goals,
                  color: AppTheme.secondaryColor,
                  onTap: onGoals,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _buildActionButton(
                  icon: Icons.notifications_none,
                  label: l10n.reminders,
                  color: AppTheme.warningColor,
                  onTap: onReminders,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _buildActionButton(
                  icon: Icons.workspace_premium,
                  label: l10n.proPlan,
                  color: const Color(0xFFB8860B),
                  onTap: onSubscription,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildActionButton({
    required IconData icon,
    required String label,
    required Color color,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 4),
        decoration: BoxDecoration(color: color.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(16)),
        child: Column(
          children: [
            Icon(icon, color: color, size: 28),
            const SizedBox(height: 8),
            // Tiếng Đức, tiếng Nga có từ dài hơn cả ô: xuống dòng ở dấu cách rồi thu nhỏ, chứ không bẻ đôi từ.
            FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                label.length > 10 ? label.replaceFirst(' ', '\n') : label,
                textAlign: TextAlign.center,
                style: TextStyle(color: color, fontWeight: FontWeight.w600, fontSize: 12),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
