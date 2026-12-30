/// Trùng với `CreateReminderRequest` bên api/src/DDD.Application.Contracts/Reminders/.
/// Mọi mốc thời gian gửi lên API đều phải là UTC.
///
/// Chuẩn hoá ngay trong `toJson` chứ không tin chỗ gọi: Postgres dùng
/// `timestamp with time zone`, và Npgsql từ chối `DateTime` có `Kind=Unspecified` —
/// gửi giờ địa phương là API nổ `DbUpdateException` ngay khi lưu. Đã xảy ra thật ở màn
/// chuyển tiền, nơi ngày lấy thẳng từ `DateTime.now()`.
class CreateReminderRequest {
  /// Id do máy sinh, để tạo được lúc không có mạng và gửi lại không ra hai bản.
  final String? id;
  final String title;
  final String? message;

  /// 1=Ngân sách, 2=Hoá đơn, 3=Mục tiêu, 4=Giao dịch định kỳ, 5=Tự đặt.
  /// Bỏ trống = 5.
  final int? reminderType;

  /// Bản ghi mà lời nhắc trỏ tới; bảng nào là do [reminderType] quyết định.
  final String? relatedId;

  final DateTime remindAt;

  const CreateReminderRequest({
    this.id,
    required this.title,
    this.message,
    this.reminderType,
    this.relatedId,
    required this.remindAt,
  });

  CreateReminderRequest withId(String id) => CreateReminderRequest(
        id: id,
        title: title,
        message: message,
        reminderType: reminderType,
        relatedId: relatedId,
        remindAt: remindAt,
      );

  Map<String, dynamic> toJson() => {
        if (id != null) 'id': id,
        'title': title,
        if (message != null) 'message': message,
        if (reminderType != null) 'reminderType': reminderType,
        if (relatedId != null) 'relatedId': relatedId,
        'remindAt': remindAt.toUtc().toIso8601String(),
      };
}
