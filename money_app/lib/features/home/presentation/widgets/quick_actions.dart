import 'package:flutter/material.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../../core/utils/category_icon_set.dart';
import '../../../../core/widgets/app_icon_tile.dart';

/// Những việc ghi sổ ngoài khoản thu chi thường, thứ đã có nút cộng ở thanh dưới.
///
/// Không lặp lại ví, ngân sách (đã là tab) hay nhắc nhở (đã có chuông ở đầu trang).
class QuickActions extends StatelessWidget {
  final VoidCallback onQuickEntry;
  final VoidCallback onGoals;
  final VoidCallback onTransfer;
  final VoidCallback onRecurring;

  /// Null khi máy chủ chưa bật đọc hoá đơn.
  final VoidCallback? onScan;

  const QuickActions({
    super.key,
    required this.onQuickEntry,
    required this.onGoals,
    required this.onTransfer,
    required this.onRecurring,
    this.onScan,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(
                child: _buildActionButton(
                  icon: AppIcon.quickEntry,
                  label: l10n.quickEntry,
                  onTap: onQuickEntry,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _buildActionButton(
                  icon: AppIcon.goal,
                  label: l10n.goals,
                  onTap: onGoals,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _buildActionButton(
                  icon: AppIcon.transfer,
                  label: l10n.transfer,
                  onTap: onTransfer,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _buildActionButton(
                  icon: AppIcon.recurring,
                  label: l10n.recurringShort,
                  onTap: onRecurring,
                ),
              ),
              if (onScan case final onScan?) ...[
                const SizedBox(width: 12),
                Expanded(
                  child: _buildActionButton(
                    icon: AppIcon.scan,
                    label: l10n.scanReceipt,
                    onTap: onScan,
                  ),
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildActionButton({
    required AppIcon icon,
    required String label,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Column(
        children: [
          AppIconTile(icon, size: 52),
          const SizedBox(height: 8),
          // Tiếng Đức, tiếng Nga có từ dài hơn cả ô: xuống dòng ở dấu cách rồi thu nhỏ, chứ không bẻ đôi từ.
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              label.length > 12 ? label.replaceFirst(' ', '\n') : label,
              textAlign: TextAlign.center,
              style: TextStyle(
                color: AppTheme.textPrimary,
                fontWeight: FontWeight.w500,
                fontSize: 12,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
