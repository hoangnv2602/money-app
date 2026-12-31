import '../../../category/domain/entities/category.dart';
import '../../../quick_entry/domain/category_guesser.dart';
import '../entities/transaction.dart';

/// Đoán danh mục khi người dùng chưa chọn.
class CategorySuggester {
  const CategorySuggester._();

  /// Trùng số tiền một, hai lần thì chưa đủ để coi là thói quen.
  static const _minRepeats = 3;

  /// Ghi chú nói rõ ý hơn nên được xét trước; không có thì dựa vào số tiền hay lặp lại trong
  /// cùng ví, như 15.000 đ gửi xe mỗi ngày.
  static Category? suggest({
    required String note,
    required double amount,
    required String walletId,
    required List<Category> categories,
    required List<Transaction> history,
  }) {
    final byNote = CategoryGuesser.guess(note, categories: categories, history: history);
    if (byNote != null || amount <= 0) return byNote;

    final counts = <String, int>{};
    for (final t in history) {
      final id = t.categoryId;
      if (id == null || t.walletId != walletId || t.amount != amount) continue;
      counts[id] = (counts[id] ?? 0) + 1;
    }

    Category? best;
    for (final category in categories.where((c) => c.isActive)) {
      final count = counts[category.id] ?? 0;
      if (count >= _minRepeats && count > (counts[best?.id] ?? 0)) best = category;
    }
    return best;
  }
}
