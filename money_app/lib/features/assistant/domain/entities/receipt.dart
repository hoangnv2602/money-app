import '../../../../core/utils/calendar_date.dart';
import '../../../transaction/domain/entities/transaction.dart';
import '../../../wallet/domain/entities/wallet.dart';

/// Những gì AI đọc được trên hoá đơn. Chỗ nào không đọc rõ thì null.
class Receipt {
  final double? amount;
  final String? currency;
  final DateTime? date;
  final String? merchant;
  final String? categoryId;

  const Receipt({this.amount, this.currency, this.date, this.merchant, this.categoryId});

  factory Receipt.fromJson(Map<String, dynamic> json) => Receipt(
        amount: (json['amount'] as num?)?.toDouble(),
        currency: json['currency'] as String?,
        date: json['date'] == null ? null : DateTime.parse(json['date'] as String),
        merchant: json['merchant'] as String?,
        categoryId: json['categoryId'] as String?,
      );

  /// Ví mặc định nếu cùng loại tiền, không thì ví đầu tiên cùng loại tiền. Null = không có ví nào hợp.
  Wallet? walletFrom(List<Wallet> wallets) {
    final usable = wallets
        .where((w) => w.isActive && w.canWrite && (currency == null || w.currency == currency))
        .toList()
      ..sort((a, b) => (b.isDefault ? 1 : 0) - (a.isDefault ? 1 : 0));
    return usable.firstOrNull;
  }

  /// Không có ví cùng loại tiền thì bỏ trống số tiền và ghi số gốc vào ghi chú: điền 12 đô vào ví
  /// VND là sai hàng chục nghìn lần mà nhìn qua không thấy.
  Transaction toDraft(List<Wallet> wallets, DateTime now) {
    final wallet = walletFrom(wallets);
    final original = wallet == null && amount != null ? '$amount $currency' : null;
    final day = date;
    final sameDay = day == null || CalendarDate.daysBetween(day, now) == 0;

    return Transaction(
      id: '',
      walletId: wallet?.id ?? '',
      categoryId: categoryId,
      description: '',
      amount: wallet == null ? 0 : amount ?? 0,
      type: TransactionType.expense,
      transactionDate: sameDay ? now : DateTime(day.year, day.month, day.day, 12),
      note: [?merchant, ?original].join(' · '),
      createdAt: now,
    );
  }
}
