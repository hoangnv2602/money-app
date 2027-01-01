import 'package:equatable/equatable.dart';
import '../../../../core/locale/app_text.dart';

/// Lời nhắc của người dùng.
///
/// Việc "còn bao nhiêu ngày" và "đã quá hạn chưa" tính lại mỗi lần đọc ([asOf]): danh sách
/// có thể lấy từ bản lưu trong máy, con số server tính hôm trước thì nay đã sai.
class Reminder extends Equatable {
  final String id;
  final String title;
  final String? message;

  /// 1=Ngân sách, 2=Hoá đơn, 3=Mục tiêu, 4=Định kỳ, 5=Tự đặt
  final int reminderType;
  final String reminderTypeName;

  final String? relatedId;
  final String? relatedName;

  final DateTime remindAt;

  /// Âm nghĩa là mốc nhắc đã trôi qua.
  final int daysUntil;

  final bool isOverdue;

  /// Đã đánh dấu xử lý xong.
  final bool isSent;

  final bool isActive;

  const Reminder({
    required this.id,
    required this.title,
    this.message,
    this.reminderType = 5,
    this.reminderTypeName = '',
    this.relatedId,
    this.relatedName,
    required this.remindAt,
    this.daysUntil = 0,
    this.isOverdue = false,
    this.isSent = false,
    this.isActive = true,
  });

  factory Reminder.fromJson(Map<String, dynamic> json) {
    return Reminder(
      id: json['id'] as String,
      title: json['title'] as String,
      message: json['message'] as String?,
      reminderType: json['reminderType'] as int? ?? 5,
      reminderTypeName: json['reminderTypeName'] as String? ?? '',
      relatedId: json['relatedId'] as String?,
      relatedName: json['relatedName'] as String?,
      remindAt: DateTime.parse(json['remindAt'] as String).toLocal(),
      daysUntil: json['daysUntil'] as int? ?? 0,
      isOverdue: json['isOverdue'] as bool? ?? false,
      isSent: json['isSent'] as bool? ?? false,
      isActive: json['isActive'] as bool? ?? true,
    );
  }

  static String typeNameOf(int type) => switch (type) {
        1 => appText.navBudget,
        2 => appText.typeBill,
        3 => appText.reminderTypeGoal,
        4 => appText.recurringShort,
        _ => appText.typeCustom,
      };

  Reminder asOf(DateTime now) => Reminder(
        id: id,
        title: title,
        message: message,
        reminderType: reminderType,
        reminderTypeName: reminderTypeName,
        relatedId: relatedId,
        relatedName: relatedName,
        remindAt: remindAt,
        daysUntil: DateTime.utc(remindAt.year, remindAt.month, remindAt.day)
            .difference(DateTime.utc(now.year, now.month, now.day))
            .inDays,
        isOverdue: isPending && remindAt.isBefore(now),
        isSent: isSent,
        isActive: isActive,
      );

  /// Đúng hình dạng [Reminder.fromJson] đọc vào.
  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'message': message,
        'reminderType': reminderType,
        'reminderTypeName': reminderTypeName,
        'relatedId': relatedId,
        'relatedName': relatedName,
        'remindAt': remindAt.toUtc().toIso8601String(),
        'isSent': isSent,
        'isActive': isActive,
      };

  /// Còn phải làm: chưa đánh dấu xong và chưa tắt.
  bool get isPending => isActive && !isSent;

  @override
  List<Object?> get props => [id, title, remindAt, isSent, isActive];
}
