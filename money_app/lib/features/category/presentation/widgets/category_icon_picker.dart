import 'package:flutter/material.dart';

import '../../../../core/locale/system_names.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/category_icon_set.dart';
import '../../../../core/widgets/category_glyph.dart';
import '../../../../core/widgets/sheet_header.dart';
import '../../../../l10n/app_localizations.dart';

/// Bảng chọn icon của danh mục hoặc ví, xếp theo nhóm. Trả về tên icon.
Future<String?> showCategoryIconPicker(
  BuildContext context, {
  required String selected,
  bool forWallet = false,
}) =>
    showModalBottomSheet<String>(
      context: context,
      isScrollControlled: true,
      builder: (_) => _CategoryIconPicker(selected: selected, forWallet: forWallet),
    );

/// Hình đứng ngay trước ô tên trong form, bấm vào để đổi.
class IconPickerButton extends StatelessWidget {
  final String icon;
  final Color? color;
  final VoidCallback onTap;

  const IconPickerButton({super.key, required this.icon, this.color, required this.onTap});

  @override
  Widget build(BuildContext context) => Tooltip(
        message: AppLocalizations.of(context)!.chooseIcon,
        child: Material(
          color: AppTheme.subtleColor,
          borderRadius: BorderRadius.circular(28),
          child: InkWell(
            borderRadius: BorderRadius.circular(28),
            onTap: onTap,
            child: Padding(
              padding: const EdgeInsets.all(6),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  CategoryIconTile(icon, color: color, size: 44),
                  const SizedBox(width: 2),
                  Icon(Icons.unfold_more, size: 20, color: AppTheme.textSecondary),
                ],
              ),
            ),
          ),
        ),
      );
}

class _CategoryIconPicker extends StatelessWidget {
  final String selected;
  final bool forWallet;

  const _CategoryIconPicker({required this.selected, required this.forWallet});

  /// Nhóm trùng nghĩa với danh mục có sẵn thì dùng luôn tên đã dịch của danh mục đó.
  static String _groupName(AppLocalizations l10n, String group) => switch (group) {
        'wallet' => l10n.walletLabel,
        'family' => l10n.iconGroupFamily,
        'money' => l10n.iconGroupMoney,
        _ => systemName(iconGroupNames[group]!),
      };

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final groups = {
      if (forWallet) 'wallet': walletIconNames,
      for (final MapEntry(:key, :value) in categoryIconGroups.entries)
        key: forWallet ? value.where((icon) => !walletIconNames.contains(icon)).toList() : value,
    };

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
                  for (final MapEntry(key: group, value: icons) in groups.entries) ...[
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
