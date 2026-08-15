import 'package:equatable/equatable.dart';

/// Entity representing a device session
class DeviceSession extends Equatable {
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

  const DeviceSession({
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

  /// Check if this is the current device
  bool get isCurrentDevice {
    // Compare with stored current device ID
    return true; // Will be determined by SessionManager
  }

  /// Get device icon based on platform
  String get platformIcon {
    switch (platform.toLowerCase()) {
      case 'ios':
        return '📱';
      case 'android':
        return '📱';
      case 'web':
        return '🌐';
      case 'windows':
        return '💻';
      case 'macos':
        return '🖥';
      case 'linux':
        return '🖥';
      default:
        return '📱';
    }
  }

  /// Get platform display name
  String get platformDisplayName {
    switch (platform.toLowerCase()) {
      case 'ios':
        return 'iOS';
      case 'android':
        return 'Android';
      case 'web':
        return 'Web';
      case 'windows':
        return 'Windows';
      case 'macos':
        return 'macOS';
      case 'linux':
        return 'Linux';
      default:
        return platform;
    }
  }

  /// Time since last activity
  Duration get timeSinceLastActive => DateTime.now().difference(lastActiveAt);

  /// Check if session is recent (within 24 hours)
  bool get isRecent => timeSinceLastActive.inHours < 24;

  /// Format last active time
  String get lastActiveDisplay {
    final diff = timeSinceLastActive;
    if (diff.inMinutes < 1) return 'Vừa xong';
    if (diff.inMinutes < 60) return '${diff.inMinutes} phút trước';
    if (diff.inHours < 24) return '${diff.inHours} giờ trước';
    if (diff.inDays < 7) return '${diff.inDays} ngày trước';
    return '${diff.inDays} ngày trước';
  }

  DeviceSession copyWith({
    String? id,
    String? deviceId,
    String? userId,
    String? deviceName,
    String? platform,
    String? appVersion,
    String? pushToken,
    DateTime? createdAt,
    DateTime? lastActiveAt,
    bool? isActive,
    String? location,
    String? ipAddress,
  }) {
    return DeviceSession(
      id: id ?? this.id,
      deviceId: deviceId ?? this.deviceId,
      userId: userId ?? this.userId,
      deviceName: deviceName ?? this.deviceName,
      platform: platform ?? this.platform,
      appVersion: appVersion ?? this.appVersion,
      pushToken: pushToken ?? this.pushToken,
      createdAt: createdAt ?? this.createdAt,
      lastActiveAt: lastActiveAt ?? this.lastActiveAt,
      isActive: isActive ?? this.isActive,
      location: location ?? this.location,
      ipAddress: ipAddress ?? this.ipAddress,
    );
  }

  @override
  List<Object?> get props => [
        id,
        deviceId,
        userId,
        deviceName,
        platform,
        appVersion,
        pushToken,
        createdAt,
        lastActiveAt,
        isActive,
        location,
        ipAddress,
      ];
}