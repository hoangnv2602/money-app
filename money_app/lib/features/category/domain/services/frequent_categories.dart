import '../../../transaction/domain/entities/transaction.dart';
import '../entities/category.dart';

/// Danh mục hay dùng nhất của một nhóm loại giao dịch, để chọn bằng một chạm.
///
/// Chưa đủ lịch sử thì lấp bằng các danh mục đầu danh sách: người mới dùng cần hàng nút
/// này nhất, để trống thì nó vô dụng đúng lúc đó.
List<Category> frequentCategories({
  required List<Category> categories,
  required Iterable<Transaction> history,
  required Set<int> types,
  int limit = 4,
}) {
  final candidates = categories.where((c) => c.isActive && types.contains(c.type)).toList();
  final counts = <String, int>{};
  for (final tx in history) {
    final id = tx.categoryId;
    if (id != null) counts[id] = (counts[id] ?? 0) + 1;
  }

  // List.sort không ổn định nên phải tự giữ thứ tự gốc khi số lần dùng bằng nhau.
  final order = {for (final (index, c) in candidates.indexed) c.id: index};
  candidates.sort((a, b) {
    final byCount = (counts[b.id] ?? 0).compareTo(counts[a.id] ?? 0);
    return byCount != 0 ? byCount : order[a.id]!.compareTo(order[b.id]!);
  });
  return candidates.take(limit).toList();
}
