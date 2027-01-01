import '../../../core/finance/debt_balance.dart';
import '../../../core/finance/finance_service.dart';
import '../../transaction/domain/entities/transaction.dart';
import '../../transaction/domain/repositories/transaction_repository.dart';
import '../../transaction/domain/requests/update_transaction_request.dart';

/// Đổi tên một người ở mọi khoản vay/nợ, đủ các loại tiền và cả khoản ghi trước. Trùng tên người khác là gộp hai người.
///
/// Sửa từng giao dịch qua hàng đợi chứ không gọi lệnh đổi tên của server: mất mạng vẫn gộp được, và khoản chưa kịp gửi
/// lên cũng được đổi.
Future<void> renameDebtPerson(
  String name,
  String newName, {
  required TransactionRepository transactions,
  required FinanceService finance,
}) async {
  final key = DebtBalance.keyOf(name);
  final target = newName.trim();
  if (key.isEmpty || target.isEmpty) return;

  final own = await finance.ownWalletCurrencies();
  for (final transaction in await transactions.getTransactions()) {
    if (transaction.type.isDebt &&
        own.containsKey(transaction.walletId) &&
        transaction.counterparty != target &&
        DebtBalance.keyOf(transaction.counterparty ?? '') == key) {
      await transactions.updateTransaction(
        transaction.id,
        UpdateTransactionRequest(counterparty: target),
      );
    }
  }
}
