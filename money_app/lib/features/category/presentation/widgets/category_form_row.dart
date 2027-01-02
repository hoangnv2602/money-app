import 'package:flutter/material.dart';

import '../../../../core/widgets/form_card.dart';
import '../../../../l10n/app_localizations.dart';
import '../../domain/entities/category.dart';
import 'category_avatar.dart';
import '../../../../core/utils/category_icon_set.dart';

/// Dòng chọn danh mục trong form.
class CategoryFormRow extends StatelessWidget {
  final Category? category;

  /// Null = "Danh mục".
  final String? label;
  final bool loading;
  final VoidCallback? onTap;

  const CategoryFormRow({
    super.key,
    required this.category,
    required this.onTap,
    this.label,
    this.loading = false,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final category = this.category;

    return FormFieldRow(
      icon: AppIcon.category,
      leading: category == null ? null : CategoryAvatar(category: category),
      label: label ?? l10n.category,
      value: category?.label ?? (loading ? l10n.loadingEllipsis : l10n.chooseCategory),
      isEmpty: category == null,
      onTap: loading ? null : onTap,
    );
  }
}
