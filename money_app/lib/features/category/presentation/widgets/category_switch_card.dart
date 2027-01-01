import 'package:flutter/material.dart';

import '../../../../core/theme/app_theme.dart';

/// Một dòng có công tắc trong [SwitchCard].
class SwitchRow {
  final Widget leading;
  final String title;
  final String? subtitle;
  final bool value;
  final bool indented;
  final ValueChanged<bool> onChanged;

  const SwitchRow({
    required this.leading,
    required this.title,
    required this.value,
    required this.onChanged,
    this.subtitle,
    this.indented = false,
  });
}

/// Thẻ gồm nhiều dòng công tắc, dùng ở hai chiều của cùng một cài đặt: danh mục nào dùng ở
/// ví này, và ví nào dùng danh mục này.
class SwitchCard extends StatelessWidget {
  final String? label;
  final List<SwitchRow> rows;

  const SwitchCard({super.key, this.label, required this.rows});

  @override
  Widget build(BuildContext context) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (label case final label?)
            Padding(
              padding: const EdgeInsetsDirectional.only(start: 4, bottom: 8),
              child: Text(
                label,
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: AppTheme.textSecondary,
                ),
              ),
            ),
          Material(
            color: AppTheme.cardColor,
            borderRadius: BorderRadius.circular(16),
            clipBehavior: Clip.antiAlias,
            child: Column(
              children: [
                for (final (index, row) in rows.indexed) ...[
                  if (index > 0) Divider(height: 1, indent: 64, color: AppTheme.subtleColor),
                  SwitchListTile(
                    contentPadding: EdgeInsetsDirectional.only(start: row.indented ? 36 : 16, end: 8),
                    secondary: row.leading,
                    title: Text(
                      row.title,
                      style: TextStyle(fontSize: 15, color: AppTheme.textPrimary),
                    ),
                    subtitle: row.subtitle == null
                        ? null
                        : Text(
                            row.subtitle!,
                            style: TextStyle(fontSize: 12, color: AppTheme.textSecondary),
                          ),
                    value: row.value,
                    activeThumbColor: AppTheme.primaryColor,
                    onChanged: row.onChanged,
                  ),
                ],
              ],
            ),
          ),
        ],
      );
}
