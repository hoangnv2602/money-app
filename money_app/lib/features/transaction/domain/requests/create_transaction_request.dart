/// Trùng với `CreateTransactionRequest` bên
/// api/src/DDD.Application.Contracts/Transactions/.
/// Mọi mốc thời gian gửi lên API đều phải là UTC.
///
/// Chuẩn hoá ngay trong `toJson` chứ không tin chỗ gọi: Postgres dùng
/// `timestamp with time zone`, và Npgsql từ chối `DateTime` có `Kind=Unspecified` —
/// gửi giờ địa phương là API nổ `DbUpdateException` ngay khi lưu. Đã xảy ra thật ở màn
/// chuyển tiền, nơi ngày lấy thẳng từ `DateTime.now()`.
class CreateTransactionRequest {
  /// Id do client sinh để ghi được giao dịch lúc không có mạng. Gửi lại cùng id thì
  /// server trả về chính giao dịch đó thay vì tạo thêm bản ghi thứ hai.
  final String? id;

  final String walletId;
  final String categoryId;
  final String description;
  final double amount;

  /// Chỉ nhận 1=Thu nhập, 2=Chi tiêu, 3=Vay/Nợ. Chuyển tiền dùng
  /// [CreateTransferRequest] qua endpoint riêng.
  final int transactionType;

  final DateTime transactionDate;
  final String? note;

  const CreateTransactionRequest({
    this.id,
    required this.walletId,
    required this.categoryId,
    required this.description,
    required this.amount,
    required this.transactionType,
    required this.transactionDate,
    this.note,
  });

  Map<String, dynamic> toJson() => {
        if (id != null) 'id': id,
        'walletId': walletId,
        'categoryId': categoryId,
        'description': description,
        'amount': amount,
        'transactionType': transactionType,
        'transactionDate': transactionDate.toUtc().toIso8601String(),
        if (note != null) 'note': note,
      };
}
