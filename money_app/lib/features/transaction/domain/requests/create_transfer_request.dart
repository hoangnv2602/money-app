/// Trùng với `CreateTransferRequest` bên
/// api/src/DDD.Application.Contracts/Transactions/.
///
/// Chuyển tiền giữa hai ví của cùng một người dùng.
/// Mọi mốc thời gian gửi lên API đều phải là UTC.
///
/// Chuẩn hoá ngay trong `toJson` chứ không tin chỗ gọi: Postgres dùng
/// `timestamp with time zone`, và Npgsql từ chối `DateTime` có `Kind=Unspecified` —
/// gửi giờ địa phương là API nổ `DbUpdateException` ngay khi lưu. Đã xảy ra thật ở màn
/// chuyển tiền, nơi ngày lấy thẳng từ `DateTime.now()`.
class CreateTransferRequest {
  /// Id hai vế, sinh tại máy. Gửi lại cùng id thì server trả lại cặp cũ, không chuyển hai lần.
  final String? outgoingId;
  final String? incomingId;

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
    this.outgoingId,
    this.incomingId,
    required this.fromWalletId,
    required this.toWalletId,
    required this.amount,
    this.receivedAmount,
    required this.transactionDate,
    this.description,
    this.note,
  });

  CreateTransferRequest withIds(String outgoing, String incoming) => CreateTransferRequest(
        outgoingId: outgoing,
        incomingId: incoming,
        fromWalletId: fromWalletId,
        toWalletId: toWalletId,
        amount: amount,
        receivedAmount: receivedAmount,
        transactionDate: transactionDate,
        description: description,
        note: note,
      );

  Map<String, dynamic> toJson() => {
        if (outgoingId != null) 'outgoingId': outgoingId,
        if (incomingId != null) 'incomingId': incomingId,
        'fromWalletId': fromWalletId,
        'toWalletId': toWalletId,
        'amount': amount,
        if (receivedAmount != null) 'receivedAmount': receivedAmount,
        'transactionDate': transactionDate.toUtc().toIso8601String(),
        if (description != null) 'description': description,
        if (note != null) 'note': note,
      };
}
