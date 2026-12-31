import '../../../../core/utils/calendar_date.dart';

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

  /// Bắt buộc với giao dịch thường. Null với giao dịch điều chỉnh số dư — điều chỉnh
  /// không thuộc danh mục nào, giống hai vế chuyển ví.
  final String? categoryId;

  final String description;
  final double amount;

  /// Nhận 1=Thu nhập, 2=Chi tiêu, 3=Vay/Nợ, 6=Trả nợ/Cho vay, hoặc 7/8=điều chỉnh số dư
  /// (tăng/giảm). Chuyển tiền dùng [CreateTransferRequest] qua endpoint riêng.
  final int transactionType;

  final DateTime transactionDate;
  final String? note;

  /// Người vay hoặc cho vay và ngày hẹn trả; server bỏ qua nếu không phải khoản vay/nợ.
  final String? counterparty;
  final DateTime? dueDate;

  final bool excludeFromReport;
  final String? eventId;

  /// Hoá đơn được trả bằng giao dịch này, kèm hạn của kỳ được trả.
  final String? billId;
  final DateTime? billDueDate;

  const CreateTransactionRequest({
    this.id,
    required this.walletId,
    this.categoryId,
    required this.description,
    required this.amount,
    required this.transactionType,
    required this.transactionDate,
    this.note,
    this.counterparty,
    this.dueDate,
    this.excludeFromReport = false,
    this.eventId,
    this.billId,
    this.billDueDate,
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
        if (counterparty != null) 'counterparty': counterparty,
        if (dueDate != null) 'dueDate': CalendarDate.toWire(dueDate!),
        if (excludeFromReport) 'excludeFromReport': true,
        if (eventId != null) 'eventId': eventId,
        if (billId != null) 'billId': billId,
        if (billDueDate != null) 'billDueDate': billDueDate!.toUtc().toIso8601String(),
      };
}
