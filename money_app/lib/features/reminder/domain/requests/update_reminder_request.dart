/// Trùng với `UpdateReminderRequest` bên api/src/DDD.Application.Contracts/Reminders/.
///
/// Trường nào null là "không đổi".
/// Mọi mốc thời gian gửi lên API đều phải là UTC.
///
/// Chuẩn hoá ngay trong `toJson` chứ không tin chỗ gọi: Postgres dùng
/// `timestamp with time zone`, và Npgsql từ chối `DateTime` có `Kind=Unspecified` —
/// gửi giờ địa phương là API nổ `DbUpdateException` ngay khi lưu. Đã xảy ra thật ở màn
/// chuyển tiền, nơi ngày lấy thẳng từ `DateTime.now()`.
class UpdateReminderRequest {
  final String? title;
  final String? message;
  final DateTime? remindAt;

  /// Đánh dấu đã xử lý xong lời nhắc.
  final bool? isSent;

  /// Tắt lời nhắc mà không xoá.
  final bool? isActive;

  const UpdateReminderRequest({
    this.title,
    this.message,
    this.remindAt,
    this.isSent,
    this.isActive,
  });

  Map<String, dynamic> toJson() => {
        if (title != null) 'title': title,
        if (message != null) 'message': message,
        if (remindAt != null) 'remindAt': remindAt!.toUtc().toIso8601String(),
        if (isSent != null) 'isSent': isSent,
        if (isActive != null) 'isActive': isActive,
      };
}
