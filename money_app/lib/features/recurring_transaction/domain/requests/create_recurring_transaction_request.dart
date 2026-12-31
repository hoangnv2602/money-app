/// Trùng với `CreateRecurringRuleRequest` bên
/// api/src/DDD.Application.Contracts/RecurringRules/.
/// Mọi mốc thời gian gửi lên API đều phải là UTC.
///
/// Chuẩn hoá ngay trong `toJson` chứ không tin chỗ gọi: Postgres dùng
/// `timestamp with time zone`, và Npgsql từ chối `DateTime` có `Kind=Unspecified` —
/// gửi giờ địa phương là API nổ `DbUpdateException` ngay khi lưu. Đã xảy ra thật ở màn
/// chuyển tiền, nơi ngày lấy thẳng từ `DateTime.now()`.
class CreateRecurringTransactionRequest {
  /// Id do máy sinh, để tạo được lúc không có mạng và gửi lại không ra hai bản.
  final String? id;
  final String categoryId;

  /// Bỏ trống thì server dùng ví mặc định của người dùng.
  final String? walletId;

  final String description;
  final double amount;

  /// 1=Thu nhập, 2=Chi tiêu, 3=Vay/Nợ.
  final int transactionType;

  /// 1=Ngày, 2=Tuần, 3=Hai tuần, 4=Tháng, 5=Quý, 6=Năm.
  final int frequency;

  /// Ngày trong tháng (1-31) cho chu kỳ tháng/quý/năm. Bỏ trống thì lấy theo [startDate].
  final int? dayOfMonth;

  final DateTime startDate;
  final DateTime? endDate;

  /// Hoá đơn: chỉ nhắc, không tự ghi giao dịch.
  final bool isBill;

  const CreateRecurringTransactionRequest({
    this.id,
    required this.categoryId,
    this.walletId,
    required this.description,
    required this.amount,
    required this.transactionType,
    this.frequency = 4,
    this.dayOfMonth,
    required this.startDate,
    this.endDate,
    this.isBill = false,
  });

  CreateRecurringTransactionRequest withId(String id) => CreateRecurringTransactionRequest(
        id: id,
        categoryId: categoryId,
        walletId: walletId,
        description: description,
        amount: amount,
        transactionType: transactionType,
        frequency: frequency,
        dayOfMonth: dayOfMonth,
        startDate: startDate,
        endDate: endDate,
        isBill: isBill,
      );

  Map<String, dynamic> toJson() => {
        if (id != null) 'id': id,
        'categoryId': categoryId,
        if (walletId != null) 'walletId': walletId,
        'description': description,
        'amount': amount,
        'transactionType': transactionType,
        'frequency': frequency,
        if (dayOfMonth != null) 'dayOfMonth': dayOfMonth,
        'startDate': startDate.toUtc().toIso8601String(),
        if (endDate != null) 'endDate': endDate!.toUtc().toIso8601String(),
        if (isBill) 'isBill': true,
      };
}
