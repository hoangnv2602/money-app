import 'package:equatable/equatable.dart';

/// Notification priority levels
enum NotificationPriority { low, normal, high, urgent }

/// Notification type enum
enum NotificationType {
  newLogin,
  sessionRevoked,
  passwordChanged,
  deviceRemoved,
  securityAlert,
  general,
}

/// Entity representing an app notification
class AppNotification extends Equatable {
  final String id;
  final String userId;
  final NotificationType type;
  final String title;
  final String body;
  final Map<String, dynamic>? data;
  final NotificationPriority priority;
  final bool isRead;
  final bool isDismissed;
  final DateTime createdAt;
  final DateTime? readAt;
  final String? relatedDeviceId;
  final String? actionLink;

  const AppNotification({
    required this.id,
    required this.userId,
    required this.type,
    required this.title,
    required this.body,
    this.data,
    this.priority = NotificationPriority.normal,
    this.isRead = false,
    this.isDismissed = false,
    required this.createdAt,
    this.readAt,
    this.relatedDeviceId,
    this.actionLink,
  });

  /// Check if notification is recent (within 24 hours)
  bool get isRecent => DateTime.now().difference(createdAt).inHours < 24;

  /// Time elapsed since creation
  Duration get timeElapsed => DateTime.now().difference(createdAt);

  /// Format time since creation
  String get timeDisplay {
    final diff = timeElapsed;
    if (diff.inMinutes < 1) return 'Vừa xong';
    if (diff.inMinutes < 60) return '${diff.inMinutes}p trước';
    if (diff.inHours < 24) return '${diff.inHours}g trước';
    if (diff.inDays < 7) return '${diff.inDays}ngày trước';
    return '${diff.inDays}ngày trước';
  }

  /// Get icon for notification type
  String get typeIcon {
    switch (type) {
      case NotificationType.newLogin:
        return '🔐';
      case NotificationType.sessionRevoked:
        return '⚠️';
      case NotificationType.passwordChanged:
        return '🔑';
      case NotificationType.deviceRemoved:
        return '📱';
      case NotificationType.securityAlert:
        return '🚨';
      case NotificationType.general:
        return '📢';
    }
  }

  /// Get notification type display name
  String get typeDisplayName {
    switch (type) {
      case NotificationType.newLogin:
        return 'Đăng nhập mới';
      case NotificationType.sessionRevoked:
        return 'Phiên bị thu hồi';
      case NotificationType.passwordChanged:
        return 'Mật khẩu thay đổi';
      case NotificationType.deviceRemoved:
        return 'Thiết bị bị xóa';
      case NotificationType.securityAlert:
        return 'Cảnh báo bảo mật';
      case NotificationType.general:
        return 'Thông báo';
    }
  }

  AppNotification copyWith({
    String? id,
    String? userId,
    NotificationType? type,
    String? title,
    String? body,
    Map<String, dynamic>? data,
    NotificationPriority? priority,
    bool? isRead,
    bool? isDismissed,
    DateTime? createdAt,
    DateTime? readAt,
    String? relatedDeviceId,
    String? actionLink,
  }) {
    return AppNotification(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      type: type ?? this.type,
      title: title ?? this.title,
      body: body ?? this.body,
      data: data ?? this.data,
      priority: priority ?? this.priority,
      isRead: isRead ?? this.isRead,
      isDismissed: isDismissed ?? this.isDismissed,
      createdAt: createdAt ?? this.createdAt,
      readAt: readAt ?? this.readAt,
      relatedDeviceId: relatedDeviceId ?? this.relatedDeviceId,
      actionLink: actionLink ?? this.actionLink,
    );
  }

  @override
  List<Object?> get props => [
        id,
        userId,
        type,
        title,
        body,
        data,
        priority,
        isRead,
        isDismissed,
        createdAt,
        readAt,
        relatedDeviceId,
        actionLink,
      ];
}
