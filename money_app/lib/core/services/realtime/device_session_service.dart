import 'dart:io';
import 'dart:uuid';
import 'package:flutter/foundation.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Device information used for session management
class DeviceInfo {
  final String deviceId;
  final String deviceName;
  final String platform;
  final String? appVersion;
  final String? osVersion;

  DeviceInfo({
    required this.deviceId,
    required this.deviceName,
    required this.platform,
    this.appVersion,
    this.osVersion,
  });

  Map<String, dynamic> toJson() => {
    'device_id': deviceId,
    'device_name': deviceName,
    'platform': platform,
    'app_version': appVersion,
    'os_version': osVersion,
  };
}

/// Service for managing device registration and current device info
class DeviceSessionService {
  final FlutterSecureStorage _secureStorage;
  final SharedPreferences _prefs;
  final Logger _logger;

  static const String _deviceIdKey = 'current_device_id';
  static const String _deviceNameKey = 'current_device_name';
  static const String _platformKey = 'current_platform';

  DeviceInfo? _cachedDeviceInfo;

  DeviceSessionService({
    required FlutterSecureStorage secureStorage,
    required SharedPreferences prefs,
    required Logger logger,
  })  : _secureStorage = secureStorage,
        _prefs = prefs,
        _logger = logger;

  /// Get current device information
  Future<DeviceInfo> getCurrentDeviceInfo() async {
    if (_cachedDeviceInfo != null) return _cachedDeviceInfo!;

    // Try to get from secure storage
    String? deviceId = await _secureStorage.read(key: _deviceIdKey);
    String? deviceName = await _secureStorage.read(key: _deviceNameKey);
    String? platform = await _secureStorage.read(key: _platformKey);

    // If not found, generate new device info
    if (deviceId == null) {
      deviceId = _generateDeviceId();
      deviceName = await _getDeviceName();
      platform = _getPlatform();

      // Save to secure storage
      await _secureStorage.write(key: _deviceIdKey, value: deviceId);
      await _secureStorage.write(key: _deviceNameKey, value: deviceName);
      await _secureStorage.write(key: _platformKey, value: platform);
    }

    _cachedDeviceInfo = DeviceInfo(
      deviceId: deviceId,
      deviceName: deviceName,
      platform: platform,
      appVersion: _getAppVersion(),
      osVersion: _getOsVersion(),
    );

    return _cachedDeviceInfo!;
  }

  /// Get current device ID
  Future<String> getCurrentDeviceId() async {
    final info = await getCurrentDeviceInfo();
    return info.deviceId;
  }

  /// Generate a unique device ID
  String _generateDeviceId() {
    // Use UUID v5 with device-specific info
    final deviceData = '${Platform.operatingSystem}${Platform.localHostname}${DateTime.now().toUtc().toIso8601String()}';
    return Uuid.v5(deviceData, 'money-app');
  }

  /// Get human-readable device name
  Future<String> _getDeviceName() async {
    // Try to get from system
    String deviceName = 'Unknown Device';

    try {
      if (Platform.isIOS) {
        // On iOS, use model name
        deviceName = 'iPhone';
      } else if (Platform.isAndroid) {
        // On Android, try to get device model
        deviceName = await _getAndroidDeviceName();
      } else if (Platform.isMacOS) {
        deviceName = 'Mac';
      } else if (Platform.isWindows) {
        deviceName = 'Windows PC';
      } else if (Platform.isLinux) {
        deviceName = 'Linux';
      } else if (Platform.isFuchsia) {
        deviceName = 'Fuchsia Device';
      }
    } catch (e) {
      _logger.w('DeviceSessionService: Failed to get device name', e);
    }

    // Add unique suffix to avoid duplicates
    final shortId = (await getCurrentDeviceId()).substring(0, 6);
    return '$deviceName-$shortId';
  }

  /// Get Android device name
  Future<String> _getAndroidDeviceName() async {
    try {
      // Use platform channels to get device model
      return Platform.localHostname;
    } catch (_) {
      return 'Android Device';
    }
  }

  /// Get platform name
  String _getPlatform() {
    if (Platform.isIOS) return 'ios';
    if (Platform.isAndroid) return 'android';
    if (Platform.isMacOS) return 'macos';
    if (Platform.isWindows) return 'windows';
    if (Platform.isLinux) return 'linux';
    if (Platform.isFuchsia) return 'fuchsia';
    return 'unknown';
  }

  /// Get app version
  String? _getAppVersion() {
    // Would be set from pubspec
    return null;
  }

  /// Get OS version
  String? _getOsVersion() {
    return Platform.operatingSystemVersion;
  }

  /// Clear device info (on logout)
  Future<void> clearDeviceInfo() async {
    await _secureStorage.delete(key: _deviceIdKey);
    await _secureStorage.delete(key: _deviceNameKey);
    await _secureStorage.delete(key: _platformKey);
    _cachedDeviceInfo = null;
  }

  /// Update device name
  Future<void> updateDeviceName(String name) async {
    await _secureStorage.write(key: _deviceNameKey, value: name);
    _cachedDeviceInfo = null;
  }
}

/// Logger class (simplified)
class Logger {
  final String prefix;

  Logger({this.prefix = 'App'});

  void d(String message) => debugPrint('[$prefix] $message');
  void i(String message) => debugPrint('[$prefix] INFO: $message');
  void w(String message) => debugPrint('[$prefix] WARN: $message');
  void e(String message, [Object? error, StackTrace? trace]) {
    debugPrint('[$prefix] ERROR: $message');
    if (error != null) debugPrint('[$prefix] ERROR DETAILS: $error');
  }
}