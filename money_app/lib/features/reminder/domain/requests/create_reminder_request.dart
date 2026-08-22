/// Trùng với `CreateReminderRequest` bên api/src/DDD.Application.Contracts/Reminders/.
class CreateReminderRequest {
  final String title;
  final String? message;

  /// 1=Ngân sách, 2=Hoá đơn, 3=Mục tiêu, 4=Giao dịch định kỳ, 5=Tự đặt.
  /// Bỏ trống = 5.
  final int? reminderType;

  /// Bản ghi mà lời nhắc trỏ tới; bảng nào là do [reminderType] quyết định.
  final String? relatedId;

  final DateTime remindAt;

  const CreateReminderRequest({
    required this.title,
    this.message,
    this.reminderType,
    this.relatedId,
    required this.remindAt,
  });

  Map<String, dynamic> toJson() => {
        'title': title,
        if (message != null) 'message': message,
        if (reminderType != null) 'reminderType': reminderType,
        if (relatedId != null) 'relatedId': relatedId,
        'remindAt': remindAt.toIso8601String(),
      };
}
