/// Trùng với `UpdateReminderRequest` bên api/src/DDD.Application.Contracts/Reminders/.
///
/// Trường nào null là "không đổi".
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
        if (remindAt != null) 'remindAt': remindAt!.toIso8601String(),
        if (isSent != null) 'isSent': isSent,
        if (isActive != null) 'isActive': isActive,
      };
}
