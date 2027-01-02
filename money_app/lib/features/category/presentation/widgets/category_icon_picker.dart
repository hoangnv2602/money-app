import 'package:flutter/material.dart';

import '../../../../core/locale/system_names.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/category_icon_set.dart';
import '../../../../core/widgets/category_glyph.dart';
import '../../../../core/widgets/sheet_header.dart';
import '../../../../l10n/app_localizations.dart';

/// Bảng chọn icon danh mục, xếp theo nhóm. Trả về tên icon.
Future<String?> showCategoryIconPicker(BuildContext context, {required String selected}) =>
    showModalBottomSheet<String>(
      context: context,
      isScrollControlled: true,
      builder: (_) => _CategoryIconPicker(selected: selected),
    );

class _CategoryIconPicker extends StatelessWidget {
  final String selected;

  const _CategoryIconPicker({required this.selected});

  /// Nhóm trùng nghĩa với danh mục có sẵn thì dùng luôn tên đã dịch của danh mục đó.
  static String _groupName(AppLocalizations l10n, String group) => switch (group) {
        'family' => l10n.iconGroupFamily,
        'money' => l10n.iconGroupMoney,
        _ => systemName(iconGroupNames[group]!),
      };

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return SafeArea(
      child: ConstrainedBox(
        constraints: BoxConstraints(maxHeight: MediaQuery.of(context).size.height * 0.85),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            SheetHeader(l10n.chooseIcon),
            Flexible(
              child: CustomScrollView(
                shrinkWrap: true,
                slivers: [
                  for (final MapEntry(key: group, value: icons) in categoryIconGroups.entries) ...[
                    SliverPadding(
                      padding: const EdgeInsets.fromLTRB(20, 12, 20, 8),
                      sliver: SliverToBoxAdapter(
                        child: Text(
                          _groupName(l10n, group),
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            color: AppTheme.textSecondary,
                          ),
                        ),
                      ),
                    ),
                    SliverPadding(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      sliver: SliverGrid.builder(
                        gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
                          maxCrossAxisExtent: 72,
                          mainAxisExtent: 72,
                        ),
                        itemCount: icons.length,
                        itemBuilder: (context, i) => _buildIcon(context, icons[i]),
                      ),
                    ),
                  ],
                  const SliverToBoxAdapter(child: SizedBox(height: 16)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildIcon(BuildContext context, String icon) {
    final isSelected = icon == selected;

    return Semantics(
      button: true,
      selected: isSelected,
      label: icon.replaceAll('_', ' '),
      child: Center(
        child: InkWell(
          key: ValueKey('icon-$icon'),
          onTap: () => Navigator.pop(context, icon),
          customBorder: const CircleBorder(),
          child: Container(
            padding: const EdgeInsets.all(2),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(
                color: isSelected ? AppTheme.primaryColor : Colors.transparent,
                width: 2.5,
              ),
            ),
            child: CategoryIconTile(icon, size: 54),
          ),
        ),
      ),
    );
  }
}
