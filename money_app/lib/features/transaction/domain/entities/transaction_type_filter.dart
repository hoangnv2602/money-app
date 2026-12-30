import 'transaction.dart';

/// Bộ lọc loại giao dịch ở sổ giao dịch. Vay/nợ và chuyển ví đều gồm cả hai chiều.
enum TransactionTypeFilter {
  all,
  expense,
  income,
  debt,
  transfer;

  bool matches(Transaction tx) => switch (this) {
        TransactionTypeFilter.all => true,
        TransactionTypeFilter.expense => tx.type == TransactionType.expense,
        TransactionTypeFilter.income => tx.type == TransactionType.income,
        TransactionTypeFilter.debt =>
          tx.type == TransactionType.debt || tx.type == TransactionType.debtOut,
        TransactionTypeFilter.transfer => tx.isTransfer,
      };
}
