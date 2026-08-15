import '../../domain/entities/notification.dart';

/// DTO for notification API communication
class NotificationDto {
  final String id;
  final String userId;
  final String type;
  final String title;
  final String body;
  final Map<String, dynamic>? data;
  final String priority;
  final bool isRead;
  final DateTime createdAt;
  final String? relatedDeviceId;
  final String? actionLink;

  NotificationDto({
    required this.id,
    required this.userId,
    required this.type,
    required this.title,
    required this.body,
    this.data,
    this.priority = 'normal',
    this.isRead = false,
    required this.createdAt,
    this.relatedDeviceId,
    this.actionLink,
  });

  /// Create from JSON
  factory NotificationDto.fromJson(Map<String, dynamic> json) {
    return NotificationDto(
      id: json['id'] as String,
      userId: json['user_id'] as String,
      type: json['type'] as String,
      title: json['title'] as String,
      body: json['body'] as String,
      data: json['data'] as Map<String, dynamic>?,
      priority: json['priority'] as String? ?? 'normal',
      isRead: json['is_read'] as bool? ?? false,
      createdAt: DateTime.parse(json['created_at'] as String),
      relatedDeviceId: json['related_device_id'] as String?,
      actionLink: json['action_link'] as String?,
    );
  }

  /// Convert to JSON
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'user_id': userId,
      'type': type,
      'title': title,
      'body': body,
      'data': data,
      'priority': priority,
      'is_read': isRead,
      'created_at': createdAt.toIso8601String(),
      'related_device_id': relatedDeviceId,
      'action_link': actionLink,
    };
  }

  /// Convert to entity
  AppNotification toEntity() {
    return AppNotification(
      id: id,
      userId: userId,
      type: _parseType(type),
      title: title,
      body: body,
      data: data,
      priority: _parsePriority(priority),
      isRead: isRead,
      createdAt: createdAt,
      relatedDeviceId: relatedDeviceId,
      actionLink: actionLink,
    );
  }

  /// Create from entity
  factory NotificationDto.fromEntity(AppNotification entity) {
    return NotificationDto(
      id: entity.id,
      userId: entity.userId,
      type: entity.type.name,
      title: entity.title,
      body: entity.body,
      data: entity.data,
      priority: entity.priority.name,
      isRead: entity.isRead,
      createdAt: entity.createdAt,
      relatedDeviceId: entity.relatedDeviceId,
      actionLink: entity.actionLink,
    );
  }

  NotificationType _parseType(String type) {
    return NotificationType.values.firstWhere(
      (e) => e.name == type,
      orElse: () => NotificationType.general,
    );
  }

  NotificationPriority _parsePriority(String priority) {
    return NotificationPriority.values.firstWhere(
      (e) => e.name == priority,
      orElse: () => NotificationPriority.normal,
    );
  }
}

/// DTO for FCM payload
class FcmPayloadDto {
  final String? title;
  final String? body;
  final String? icon;
  final String? clickAction;
  final Map<String, dynamic>? data;

  FcmPayloadDto({
    this.title,
    this.body,
    this.icon,
    this.clickAction,
    this.data,
  });

  factory FcmPayloadDto.fromFcmMap(Map<String, dynamic> map) {
    final notification = map['notification'] as Map<String, dynamic>?;
    final data = map['data'] as Map<String, dynamic>?;

    return FcmPayloadDto(
      title: notification?['title'] as String?,
      body: notification?['body'] as String?,
      icon: notification?['icon'] as String?,
      clickAction: notification?['click_action'] as String?,
      data: data,
    );
  }

  Map<String, dynamic> get notificationType => data?['type'] as String? ?? 'general';
  String? get relatedDeviceId => data?['device_id'] as String?;
  String? get sessionId => data?['session_id'] as String?;
}
