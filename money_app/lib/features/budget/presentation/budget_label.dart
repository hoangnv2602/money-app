import '../../../l10n/app_localizations.dart';
import '../../category/domain/entities/category.dart';
import '../domain/entities/budget.dart';
import '../../../core/locale/system_names.dart';

/// Tên hiện cho người dùng: họ nhận ra danh mục, còn tên ngân sách chỉ là nhãn tự đặt.
String budgetLabel(AppLocalizations l10n, Budget budget, Map<String, Category> categories) {
  if (budget.isRemaining) return l10n.remainingCategories;

  final names = [for (final id in budget.categoryIds) ?categories[id]?.label];
  // Danh mục có thể đã bị xoá, hoặc chưa tải được.
  if (names.isEmpty || names.length < budget.categoryIds.length) {
    return budget.extraCategoryIds.isEmpty ? systemName(budget.categoryName ?? budget.name) : budget.name;
  }
  return categoryNamesLabel(l10n, names);
}

/// Server chỉ nhận tên dài tối đa 100 ký tự.
String categoryNamesLabel(AppLocalizations l10n, List<String> names, {int maxLength = 100}) {
  final all = names.join(', ');
  if (all.length <= maxLength) return all;

  for (var count = names.length - 1; count > 0; count--) {
    final label = l10n.namesAndMore(names.take(count).join(', '), names.length - count);
    if (label.length <= maxLength) return label;
  }
  return all.substring(0, maxLength);
}
