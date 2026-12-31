import '../../category/domain/entities/category.dart';
import '../../transaction/domain/entities/transaction.dart';
import 'import_row.dart';

/// Một dòng đã biết vào ví nào, loại gì.
class PlannedTransaction {
  final ImportRow row;
  final String walletId;
  final TransactionType type;
  final Category? category;

  /// Khoá của danh mục sẽ tạo mới lúc nhập, khi [category] còn null.
  final String? newCategoryKey;

  const PlannedTransaction({
    required this.row,
    required this.walletId,
    required this.type,
    this.category,
    this.newCategoryKey,
  });
}
