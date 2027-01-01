import '../../../../core/utils/vietnamese_text.dart';
import '../../../transaction/domain/entities/transaction.dart';
import '../../../wallet/domain/entities/wallet.dart';
import '../entities/bank_item.dart';

class BankInbox {
  const BankInbox._();

  static const _sameMoment = Duration(minutes: 15);

  /// Gộp hai nguồn, mới nhất lên đầu. Ngân hàng vừa liên kết vừa có thông báo trên máy thì mỗi khoản
  /// tới hai lần; giữ bản từ máy chủ vì nó biết ví nào.
  static List<BankItem> merge(List<BankItem> linked, List<BankItem> notified) {
    final rest = [...notified];
    final merged = [
      for (final item in linked)
        if (rest.where((n) => _isSame(item, n)).firstOrNull case final twin?)
          (() {
            rest.remove(twin);
            return item.withNotifications(twin.notificationIds);
          })()
        else
          item,
      ...rest,
    ];
    return merged..sort((a, b) => b.occurredAt.compareTo(a.occurredAt));
  }

  static bool _isSame(BankItem a, BankItem b) =>
      a.amount == b.amount &&
      a.isIncome == b.isIncome &&
      a.occurredAt.difference(b.occurredAt).abs() <= _sameMoment;

  /// Sổ đã có khoản cùng ngày, cùng số tiền, cùng chiều: nhiều khả năng người dùng đã tự ghi.
  static bool looksRecorded(BankItem item, List<Transaction> ledger) => ledger.any((t) =>
      t.amount == item.amount &&
      _isMoneyIn(t.type) == item.isIncome &&
      t.transactionDate.year == item.occurredAt.year &&
      t.transactionDate.month == item.occurredAt.month &&
      t.transactionDate.day == item.occurredAt.day);

  static bool _isMoneyIn(TransactionType type) => switch (type) {
        TransactionType.income ||
        TransactionType.debt ||
        TransactionType.transferIn ||
        TransactionType.adjustmentIncrease =>
          true,
        _ => false,
      };

  /// Ví đã liên kết, không thì ví trùng tên ngân hàng, không nữa thì ví mặc định. Chỉ ví VND.
  static Wallet? walletFor(BankItem item, List<Wallet> wallets) {
    final usable =
        wallets.where((w) => w.isActive && w.canWrite && w.currency == 'VND').toList();
    final bank = _squash(item.bankName);

    return usable.where((w) => w.id == item.walletId).firstOrNull ??
        usable.where((w) => _squash(w.name).contains(bank)).firstOrNull ??
        usable.where((w) => w.isDefault).firstOrNull ??
        usable.firstOrNull;
  }

  static String _squash(String name) => VietnameseText.fold(name).replaceAll(RegExp(r'\s'), '');

  static Transaction toDraft(BankItem item, Wallet? wallet) => Transaction(
        id: '',
        walletId: wallet?.id ?? '',
        description: '',
        amount: item.amount,
        type: item.isIncome ? TransactionType.income : TransactionType.expense,
        transactionDate: item.occurredAt,
        note: item.content,
        createdAt: DateTime.now(),
      );
}
