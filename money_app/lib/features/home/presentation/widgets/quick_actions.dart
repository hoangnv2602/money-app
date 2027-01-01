import 'package:flutter/material.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../l10n/app_localizations.dart';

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
                  color: const Color(0xFF10B981),
                  onTap: onGoals,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _buildActionButton(
                  icon: Icons.swap_horiz,
                  label: l10n.transfer,
                  color: AppTheme.warningColor,
                  onTap: onTransfer,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _buildActionButton(
                  icon: Icons.repeat,
                  label: l10n.recurringShort,
                  color: const Color(0xFFEC4899),
                  onTap: onRecurring,
                ),
              ),
              if (onScan case final onScan?) ...[
                const SizedBox(width: 12),
                Expanded(
                  child: _buildActionButton(
                    icon: Icons.document_scanner_outlined,
                    label: l10n.scanReceipt,
                    color: const Color(0xFF0EA5E9),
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
    required IconData icon,
    required String label,
    required Color color,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Column(
        children: [
          Container(
            width: 52,
            height: 52,
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(18),
            ),
            child: Icon(icon, color: color, size: 24),
          ),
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
