import '../../../../core/utils/calendar_date.dart';

/// Trùng với `UpdateTransactionRequest` bên
/// api/src/DDD.Application.Contracts/Transactions/.
///
/// Trường nào null là "không đổi".
/// Mọi mốc thời gian gửi lên API đều phải là UTC.
///
/// Chuẩn hoá ngay trong `toJson` chứ không tin chỗ gọi: Postgres dùng
/// `timestamp with time zone`, và Npgsql từ chối `DateTime` có `Kind=Unspecified` —
/// gửi giờ địa phương là API nổ `DbUpdateException` ngay khi lưu. Đã xảy ra thật ở màn
/// chuyển tiền, nơi ngày lấy thẳng từ `DateTime.now()`.
class UpdateTransactionRequest {
  final String? walletId;
  final String? categoryId;
  final String? description;
  final double? amount;
  final int? transactionType;
  final DateTime? transactionDate;

  /// Chuỗi rỗng = xoá ghi chú.
  final String? note;

  /// Chuỗi rỗng = xoá tên.
  final String? counterparty;

  /// [clearDueDate] = bỏ hạn trả.
  final DateTime? dueDate;

  final bool? excludeFromReport;

  /// [clearEvent] = bỏ khỏi sự kiện.
  final String? eventId;

  static const String clearEvent = '00000000-0000-0000-0000-000000000000';
  static final DateTime clearDueDate = DateTime.utc(1, 1, 1);

  const UpdateTransactionRequest({
    this.walletId,
    this.categoryId,
    this.description,
    this.amount,
    this.transactionType,
    this.transactionDate,
    this.note,
    this.counterparty,
    this.dueDate,
    this.excludeFromReport,
    this.eventId,
  });

  Map<String, dynamic> toJson() => {
        if (walletId != null) 'walletId': walletId,
        if (categoryId != null) 'categoryId': categoryId,
        if (description != null) 'description': description,
        if (amount != null) 'amount': amount,
        if (transactionType != null) 'transactionType': transactionType,
        if (transactionDate != null)
          'transactionDate': transactionDate!.toUtc().toIso8601String(),
        if (note != null) 'note': note,
        if (counterparty != null) 'counterparty': counterparty,
        if (dueDate != null) 'dueDate': CalendarDate.toWire(dueDate!),
        if (excludeFromReport != null) 'excludeFromReport': excludeFromReport,
        if (eventId != null) 'eventId': eventId,
      };
}
