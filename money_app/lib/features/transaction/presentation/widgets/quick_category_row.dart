import 'package:flutter/material.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/category_icons.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../category/domain/entities/category.dart';

/// Hàng danh mục hay dùng, ô cuối "Khác" mở màn chọn đầy đủ.
class QuickCategoryRow extends StatelessWidget {
  final List<Category> categories;
  final Category? selected;
  final ValueChanged<Category> onSelected;
  final VoidCallback onMore;

  const QuickCategoryRow({
    super.key,
    required this.categories,
    required this.selected,
    required this.onSelected,
    required this.onMore,
  });

  @override
  Widget build(BuildContext context) {
    final current = selected;
    // Danh mục chọn từ màn đầy đủ có thể không nằm trong nhóm hay dùng — phải hiện nó,
    // không thì nhìn hàng này tưởng chưa chọn gì.
    final shown = current == null || categories.any((c) => c.id == current.id)
        ? categories
        : [current, ...categories.take(3)];

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          for (final category in shown)
            Expanded(
              child: _buildCell(
                icon: categoryIcon(category.icon),
                color: parseCategoryColor(category.color),
                label: category.name,
                isSelected: category.id == current?.id,
                onTap: () => onSelected(category),
              ),
            ),
          Expanded(
            child: _buildCell(
              icon: Icons.more_horiz,
              color: AppTheme.textSecondary,
              label: AppLocalizations.of(context)!.otherCategory,
              isSelected: false,
              onTap: onMore,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCell({
    required IconData icon,
    required Color color,
    required String label,
    required bool isSelected,
    required VoidCallback onTap,
  }) {
    return Semantics(
      button: true,
      selected: isSelected,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 8),
          decoration: BoxDecoration(
            color: isSelected ? AppTheme.primaryColor.withValues(alpha: 0.06) : null,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: isSelected ? AppTheme.primaryColor : Colors.transparent,
            ),
          ),
          child: Column(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(icon, color: color, size: 20),
              ),
              const SizedBox(height: 4),
              Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
                  color: isSelected ? AppTheme.textPrimary : AppTheme.textSecondary,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
