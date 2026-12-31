import '../../../budget/domain/entities/budget.dart';
import '../../../transaction/domain/entities/transaction.dart';
import '../entities/category.dart';

/// Những gì sẽ đổi khi gộp một danh mục vào danh mục khác, để nói trước với người dùng vì
/// thao tác này không hoàn tác được. Luật giống `CategoryService.MergeCategoryAsync` bên API.
class CategoryMerge {
  final int transactions;
  final int children;
  final int budgetsMoved;

  /// Ngân sách trùng kỳ với ngân sách của danh mục đích nên bị bỏ.
  final int budgetsDropped;

  const CategoryMerge._({
    required this.transactions,
    required this.children,
    required this.budgetsMoved,
    required this.budgetsDropped,
  });

  factory CategoryMerge.preview({
    required Category source,
    required Category target,
    required List<Category> categories,
    required List<Transaction> transactions,
    required List<Budget> budgets,
  }) {
    final real = budgets.where((b) => b.projectedFrom == null);
    final kept = real
        .where((b) => b.categoryIds.contains(target.id) && !b.categoryIds.contains(source.id))
        .toList();
    final moving = real.where((b) => b.categoryIds.contains(source.id)).toList();
    final dropped = moving
        .where((b) => kept.any((k) =>
            k.walletId == b.walletId &&
            k.currency == b.currency &&
            !k.startDate.isAfter(b.endDate) &&
            !k.endDate.isBefore(b.startDate)))
        .length;

    return CategoryMerge._(
      transactions: transactions.where((t) => t.categoryId == source.id).length,
      children: categories.where((c) => c.parentCategoryId == source.id).length,
      budgetsMoved: moving.length - dropped,
      budgetsDropped: dropped,
    );
  }

  /// Danh mục nhận được [source]. Danh mục có con thì chỉ gộp vào danh mục cấp cao nhất, không
  /// thì thành ba cấp.
  static List<Category> targetsFor(Category source, List<Category> all) {
    final hasChildren = all.any((c) => c.parentCategoryId == source.id);
    return all
        .where((c) =>
            c.id != source.id &&
            c.type == source.type &&
            c.isActive &&
            c.parentCategoryId != source.id &&
            (!hasChildren || c.parentCategoryId == null))
        .toList();
  }
}
