import '../../../../core/utils/vietnamese_text.dart';
import '../../../wallet/domain/entities/wallet.dart';
import 'transaction.dart';
import 'transaction_type_filter.dart';
import '../../../../core/locale/system_names.dart';

/// Điều kiện của màn tìm kiếm nâng cao. Trường để trống là không lọc theo nó.
class TransactionSearchFilter {
  final String keyword;
  final Wallet? wallet;

  /// Danh mục đã chọn kèm các danh mục con của nó.
  final Set<String>? categoryIds;
  final TransactionTypeFilter type;
  final double? minAmount;
  final double? maxAmount;

  /// Ngày lịch, tính trọn cả hai đầu.
  final DateTime? from;
  final DateTime? to;

  const TransactionSearchFilter({
    this.keyword = '',
    this.wallet,
    this.categoryIds,
    this.type = TransactionTypeFilter.all,
    this.minAmount,
    this.maxAmount,
    this.from,
    this.to,
  });

  bool matches(Transaction tx) {
    final date = tx.transactionDate;
    final day = DateTime(date.year, date.month, date.day);

    return type.matches(tx) &&
        (wallet == null || tx.walletId == wallet!.id) &&
        (categoryIds == null || categoryIds!.contains(tx.categoryId)) &&
        (minAmount == null || tx.amount >= minAmount!) &&
        (maxAmount == null || tx.amount <= maxAmount!) &&
        (from == null || !day.isBefore(from!)) &&
        (to == null || !day.isAfter(to!)) &&
        matchesKeyword(tx, keyword);
  }

  /// Tìm trong những gì hiện trên một dòng giao dịch: người dùng gõ lại thứ họ từng nhìn thấy.
  /// Gõ không dấu vẫn ra chữ có dấu.
  static bool matchesKeyword(Transaction tx, String keyword) {
    final needle = keyword.trim().toLowerCase();
    if (needle.isEmpty) return true;

    final plain = VietnameseText.fold(needle) == needle;
    return [tx.description, tx.note, tx.categoryName, systemName(tx.categoryName ?? ''), tx.walletName, tx.counterparty]
        .nonNulls
        .map((text) => plain ? VietnameseText.fold(text) : text.toLowerCase())
        .any((text) => text.contains(needle));
  }
}
