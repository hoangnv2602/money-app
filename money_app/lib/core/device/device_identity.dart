import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:uuid/uuid.dart';

/// Thông tin thiết bị gửi kèm mỗi lần đăng nhập/đăng ký.
///
/// Trùng với `DeviceRegistrationDto` bên
/// api/src/DDD.Application.Contracts/Devices/.
class DeviceRegistration {
  final String deviceId;
  final String deviceName;
  final String platform;

  /// Token nhận push. Còn null tới khi app cấu hình Firebase Messaging.
  final String? fcmToken;

  const DeviceRegistration({
    required this.deviceId,
    required this.deviceName,
    required this.platform,
    this.fcmToken,
  });

  Map<String, dynamic> toJson() => {
        'deviceId': deviceId,
        'deviceName': deviceName,
        'platform': platform,
        if (fcmToken != null) 'fcmToken': fcmToken,
      };
}

/// Danh tính thiết bị này, ổn định qua các lần mở app.
///
/// Id do app sinh và lưu trong máy, **không** phải id phần cứng: iOS/Android không cho
/// đọc id phần cứng, và một định danh không xoá được thì người dùng cũng không dứt được
/// khỏi thiết bị cũ. Cài lại app coi như một thiết bị mới — đó là đánh đổi có chủ ý.
class DeviceIdentity {
  static const _deviceIdKey = 'device_id';

  final SharedPreferences _prefs;

  DeviceIdentity(this._prefs);

  /// Token nhận push mới nhất, do lớp Firebase đặt vào khi có. Giữ ở đây để luồng đăng
  /// nhập không phải biết Firebase tồn tại hay chưa.
  String? fcmToken;

  Future<DeviceRegistration> current() async {
    return DeviceRegistration(
      deviceId: await deviceId(),
      deviceName: _deviceName,
      platform: _platform,
      fcmToken: fcmToken,
    );
  }

  Future<String> deviceId() async {
    final saved = _prefs.getString(_deviceIdKey);
    if (saved != null && saved.isNotEmpty) return saved;

    final generated = const Uuid().v4();
    await _prefs.setString(_deviceIdKey, generated);
    return generated;
  }

  /// Tên cho người đọc trong danh sách thiết bị.
  ///
  /// Chỉ đến mức nền tảng vì lấy tên máy thật (`iPhone 15 của An`) cần thêm
  /// `device_info_plus`. Ghi "Android" khi chưa biết còn hơn đoán sai một cái tên.
  static String get _deviceName {
    if (kIsWeb) return 'Web (${_hostName(defaultTargetPlatform)})';
    return _hostName(defaultTargetPlatform);
  }

  static String get _platform {
    if (kIsWeb) return 'web';
    return switch (defaultTargetPlatform) {
      TargetPlatform.android => 'android',
      TargetPlatform.iOS => 'ios',
      TargetPlatform.macOS => 'macos',
      TargetPlatform.windows => 'windows',
      TargetPlatform.linux => 'linux',
      TargetPlatform.fuchsia => 'fuchsia',
    };
  }

  static String _hostName(TargetPlatform platform) => switch (platform) {
        TargetPlatform.android => 'Android',
        TargetPlatform.iOS => 'iOS',
        TargetPlatform.macOS => 'macOS',
        TargetPlatform.windows => 'Windows',
        TargetPlatform.linux => 'Linux',
        TargetPlatform.fuchsia => 'Fuchsia',
      };
}
