import 'dart:convert';
import '../../domain/entities/device_session.dart';

/// DTO for device session API communication
class DeviceSessionDto {
  final String id;
  final String deviceId;
  final String userId;
  final String deviceName;
  final String platform;
  final String? appVersion;
  final String? pushToken;
  final DateTime createdAt;
  final DateTime lastActiveAt;
  final bool isActive;
  final String? location;
  final String? ipAddress;

  DeviceSessionDto({
    required this.id,
    required this.deviceId,
    required this.userId,
    required this.deviceName,
    required this.platform,
    this.appVersion,
    this.pushToken,
    required this.createdAt,
    required this.lastActiveAt,
    this.isActive = true,
    this.location,
    this.ipAddress,
  });

  /// Create from JSON
  factory DeviceSessionDto.fromJson(Map<String, dynamic> json) {
    return DeviceSessionDto(
      id: json['id'] as String,
      deviceId: json['device_id'] as String,
      userId: json['user_id'] as String,
      deviceName: json['device_name'] as String,
      platform: json['platform'] as String,
      appVersion: json['app_version'] as String?,
      pushToken: json['push_token'] as String?,
      createdAt: DateTime.parse(json['created_at'] as String),
      lastActiveAt: DateTime.parse(json['last_active_at'] as String),
      isActive: json['is_active'] as bool? ?? true,
      location: json['location'] as String?,
      ipAddress: json['ip_address'] as String?,
    );
  }

  /// Convert to JSON
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'device_id': deviceId,
      'user_id': userId,
      'device_name': deviceName,
      'platform': platform,
      'app_version': appVersion,
      'push_token': pushToken,
      'created_at': createdAt.toIso8601String(),
      'last_active_at': lastActiveAt.toIso8601String(),
      'is_active': isActive,
      'location': location,
      'ip_address': ipAddress,
    };
  }

  /// Convert to entity
  DeviceSession toEntity() {
    return DeviceSession(
      id: id,
      deviceId: deviceId,
      userId: userId,
      deviceName: deviceName,
      platform: platform,
      appVersion: appVersion,
      pushToken: pushToken,
      createdAt: createdAt,
      lastActiveAt: lastActiveAt,
      isActive: isActive,
      location: location,
      ipAddress: ipAddress,
    );
  }

  /// Create from entity
  factory DeviceSessionDto.fromEntity(DeviceSession entity) {
    return DeviceSessionDto(
      id: entity.id,
      deviceId: entity.deviceId,
      userId: entity.userId,
      deviceName: entity.deviceName,
      platform: entity.platform,
      appVersion: entity.appVersion,
      pushToken: entity.pushToken,
      createdAt: entity.createdAt,
      lastActiveAt: entity.lastActiveAt,
      isActive: entity.isActive,
      location: entity.location,
      ipAddress: entity.ipAddress,
    );
  }
}

/// DTO for registering a new device
class RegisterDeviceDto {
  final String deviceId;
  final String deviceName;
  final String platform;
  final String? appVersion;
  final String? pushToken;

  RegisterDeviceDto({
    required this.deviceId,
    required this.deviceName,
    required this.platform,
    this.appVersion,
    this.pushToken,
  });

  Map<String, dynamic> toJson() {
    return {
      'device_id': deviceId,
      'device_name': deviceName,
      'platform': platform,
      'app_version': appVersion,
      'push_token': pushToken,
    };
  }
}

/// DTO for updating device activity
class UpdateActivityDto {
  final String deviceId;
  final String? pushToken;
  final String? location;

  UpdateActivityDto({
    required this.deviceId,
    this.pushToken,
    this.location,
  });

  Map<String, dynamic> toJson() {
    return {
      'device_id': deviceId,
      if (pushToken != null) 'push_token': pushToken,
      if (location != null) 'location': location,
    };
  }
}

/// DTO for session revocation
class RevokeSessionDto {
  final String sessionId;
  final String? reason;

  RevokeSessionDto({
    required this.sessionId,
    this.reason,
  });

  Map<String, dynamic> toJson() {
    return {
      'session_id': sessionId,
      if (reason != null) 'reason': reason,
    };
  }
}
