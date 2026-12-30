import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

/// Hàng nút lọc dạng viên thuốc, cuộn ngang, chọn đúng một.
class FilterChipBar<T> extends StatelessWidget {
  final List<(T, String)> options;
  final T selected;
  final ValueChanged<T> onSelected;
  final EdgeInsetsGeometry padding;

  const FilterChipBar({
    super.key,
    required this.options,
    required this.selected,
    required this.onSelected,
    this.padding = EdgeInsets.zero,
  });

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: padding,
      child: Row(
        children: [
          for (final (index, (value, label)) in options.indexed) ...[
            if (index > 0) const SizedBox(width: 8),
            _buildChip(value, label),
          ],
        ],
      ),
    );
  }

  Widget _buildChip(T value, String label) {
    final isSelected = value == selected;

    return Semantics(
      button: true,
      selected: isSelected,
      child: Material(
        color: isSelected ? AppTheme.primaryColor : AppTheme.cardColor,
        shape: StadiumBorder(
          side: BorderSide(
            color: isSelected ? AppTheme.primaryColor : AppTheme.borderColor,
          ),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: () => onSelected(value),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Text(
              label,
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: isSelected ? Colors.white : AppTheme.textSecondary,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
