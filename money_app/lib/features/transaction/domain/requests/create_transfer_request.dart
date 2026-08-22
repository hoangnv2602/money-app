/// Trùng với `CreateTransferRequest` bên
/// api/src/DDD.Application.Contracts/Transactions/.
///
/// Chuyển tiền giữa hai ví của cùng một người dùng.
class CreateTransferRequest {
  final String fromWalletId;
  final String toWalletId;

  /// Số tiền trừ khỏi ví nguồn.
  final double amount;

  /// Số tiền cộng vào ví đích. Bỏ trống thì bằng [amount]; điền khi hai ví khác loại
  /// tiền hoặc khi có phí chuyển khoản.
  final double? receivedAmount;

  final DateTime transactionDate;
  final String? description;
  final String? note;

  const CreateTransferRequest({
    required this.fromWalletId,
    required this.toWalletId,
    required this.amount,
    this.receivedAmount,
    required this.transactionDate,
    this.description,
    this.note,
  });

  Map<String, dynamic> toJson() => {
        'fromWalletId': fromWalletId,
        'toWalletId': toWalletId,
        'amount': amount,
        if (receivedAmount != null) 'receivedAmount': receivedAmount,
        'transactionDate': transactionDate.toIso8601String(),
        if (description != null) 'description': description,
        if (note != null) 'note': note,
      };
}
