import 'package:equatable/equatable.dart';

/// Một thông báo app đã gửi cho người dùng, do server giữ lại để xem lại.
class AppNotification extends Equatable {
  final String id;

  /// Cùng giá trị với `type` trong push, nên mở màn nào cũng hỏi `PushNotificationService.routeOf`.
  final String type;
  final String? relatedId;
  final String title;
  final String body;
  final DateTime createdAt;
  final bool isRead;

  const AppNotification({
    required this.id,
    required this.type,
    this.relatedId,
    required this.title,
    required this.body,
    required this.createdAt,
    required this.isRead,
  });

  factory AppNotification.fromJson(Map<String, dynamic> json) => AppNotification(
        id: json['id'] as String,
        type: json['type'] as String? ?? '',
        relatedId: json['relatedId'] as String?,
        title: json['title'] as String? ?? '',
        body: json['body'] as String? ?? '',
        createdAt: DateTime.parse(json['createdAt'] as String),
        isRead: json['isRead'] as bool? ?? false,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'type': type,
        'relatedId': relatedId,
        'title': title,
        'body': body,
        'createdAt': createdAt.toUtc().toIso8601String(),
        'isRead': isRead,
      };

  AppNotification asRead() => AppNotification(
        id: id,
        type: type,
        relatedId: relatedId,
        title: title,
        body: body,
        createdAt: createdAt,
        isRead: true,
      );

  @override
  List<Object?> get props => [id, type, relatedId, title, body, createdAt, isRead];
}
