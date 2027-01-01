import '../../../../core/locale/app_text.dart';

/// Một thiết bị đã đăng nhập. Trùng với `CustomerDeviceDto` bên
/// api/src/DDD.Application.Contracts/Devices/.
class CustomerDevice {
  final String id;

  /// Id do app sinh; so với id của máy này để biết dòng nào là "thiết bị này".
  final String deviceId;

  final String? deviceName;
  final String? platform;
  final bool hasFcmToken;
  final DateTime createdAt;
  final DateTime lastSeenAt;

  /// Server tính sẵn để mọi client hiện cùng một con số.
  final int daysSinceLastSeen;

  final bool isCurrentDevice;

  const CustomerDevice({
    required this.id,
    required this.deviceId,
    this.deviceName,
    this.platform,
    this.hasFcmToken = false,
    required this.createdAt,
    required this.lastSeenAt,
    this.daysSinceLastSeen = 0,
    this.isCurrentDevice = false,
  });

  factory CustomerDevice.fromJson(Map<String, dynamic> json) => CustomerDevice(
        id: json['id'] as String,
        deviceId: json['deviceId'] as String? ?? '',
        deviceName: json['deviceName'] as String?,
        platform: json['platform'] as String?,
        hasFcmToken: json['hasFcmToken'] as bool? ?? false,
        createdAt: DateTime.parse(json['createdAt'] as String),
        lastSeenAt: DateTime.parse(json['lastSeenAt'] as String),
        daysSinceLastSeen: json['daysSinceLastSeen'] as int? ?? 0,
        isCurrentDevice: json['isCurrentDevice'] as bool? ?? false,
      );

  /// Tên hiển thị, không bao giờ rỗng.
  String get displayName =>
      (deviceName != null && deviceName!.isNotEmpty) ? deviceName! : appText.unknownDevice;

  String get lastSeenLabel => switch (daysSinceLastSeen) {
        0 => appText.todayShort,
        1 => appText.yesterdayShort,
        final d when d < 30 => appText.daysAgo(d),
        _ => appText.monthsAgo((daysSinceLastSeen / 30).floor()),
      };
}
