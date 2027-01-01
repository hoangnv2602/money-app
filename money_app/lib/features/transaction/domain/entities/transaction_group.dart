import 'transaction.dart';

import '../../../../core/utils/device_currency.dart';

/// Các giao dịch cùng một danh mục, cùng loại tiền.
class TransactionGroup {
  final String currency;
  final List<Transaction> transactions;

  const TransactionGroup(this.currency, this.transactions);

  double get net =>
      transactions.fold(0, (sum, tx) => sum + (tx.type.isOutgoing ? -tx.amount : tx.amount));

  /// Gom theo danh mục, nhóm nhiều tiền nhất lên đầu. Chuyển ví và điều chỉnh số dư không có
  /// danh mục nên gom theo loại.
  static List<TransactionGroup> byCategory(
    Iterable<Transaction> transactions,
    String Function(Transaction) currencyOf, {
    required String primaryCurrency,
  }) {
    final groups = <(String, String), List<Transaction>>{};
    for (final tx in transactions) {
      final currency = currencyOf(tx);
      final key = tx.categoryId ??
          (tx.isAdjustment ? 'adjustment' : tx.type.name);
      groups.putIfAbsent((key, currency), () => []).add(tx);
    }

    return [
      for (final MapEntry(:key, :value) in groups.entries) TransactionGroup(key.$2, value),
    ]..sort((a, b) {
        // So số tiền chỉ có nghĩa trong cùng một loại tiền.
        final byCurrency = DeviceCurrency.compare(a.currency, b.currency, primaryCurrency);
        return byCurrency != 0 ? byCurrency : b.net.abs().compareTo(a.net.abs());
      });
  }
}
