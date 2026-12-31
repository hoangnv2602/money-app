import '../entities/transaction.dart';

enum ExportType { all, expense, income, debt }

/// Chọn giao dịch nào vào file. Hai mốc ngày tính cả hai đầu và xét độc lập: thiếu mốc nào là
/// không giới hạn phía đó.
class ExportFilter {
  final String? walletId;
  final DateTime? from;
  final DateTime? to;
  final ExportType type;

  const ExportFilter({this.walletId, this.from, this.to, this.type = ExportType.all});

  List<Transaction> apply(List<Transaction> transactions) => transactions.where(_accepts).toList();

  bool _accepts(Transaction t) {
    if (walletId != null && t.walletId != walletId) return false;

    final date = t.transactionDate.toLocal();
    if (from case final from? when date.isBefore(DateTime(from.year, from.month, from.day))) {
      return false;
    }
    if (to case final to? when !date.isBefore(DateTime(to.year, to.month, to.day + 1))) {
      return false;
    }

    return switch (type) {
      ExportType.all => true,
      ExportType.expense => t.type == TransactionType.expense,
      ExportType.income => t.type == TransactionType.income,
      ExportType.debt => t.type == TransactionType.debt || t.type == TransactionType.debtOut,
    };
  }
}
