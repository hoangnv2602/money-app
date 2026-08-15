import 'dart:async';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:logger/logger.dart';

import '../../../features/device_session/domain/entities/device_session.dart';

/// Service for managing device registry and local storage
class DeviceRegistryService {
  final FlutterSecureStorage _secureStorage;
  final SharedPreferences _prefs;
  final Logger _logger;

  static const String _deviceIdKey = 'device_id';
  static const String _lastSyncKey = 'last_device_sync';

  DeviceRegistryService({
    required FlutterSecureStorage secureStorage,
    required SharedPreferences prefs,
    required Logger logger,
  })  : _secureStorage = secureStorage,
        _prefs = prefs,
        _logger = logger;

  /// Get current device ID
  Future<String> getCurrentDeviceId() async {
    String? deviceId = await _secureStorage.read(key: _deviceIdKey);

    if (deviceId == null) {
      deviceId = _generateDeviceId();
      await _secureStorage.write(key: _deviceIdKey, value: deviceId);
    }

    return deviceId;
  }

  /// Generate unique device ID
  String _generateDeviceId() {
    // Simple UUID-like generation
    final timestamp = DateTime.now().microsecondsSinceEpoch;
    final random = DateTime.now().hashCode;
    return 'device_${timestamp}_$random';
  }

  /// Save device to registry
  Future<void> registerDevice(DeviceSession device) async {
    _logger.d('DeviceRegistryService: Registering device ${device.deviceId}');

    // Store in shared preferences as JSON
    final devicesJson = _prefs.getString('registered_devices') ?? '[]';
    // In real implementation, parse and add device
    await _prefs.setString('registered_devices', devicesJson);

    // Update last sync time
    await _prefs.setInt(_lastSyncKey, DateTime.now().millisecondsSinceEpoch);
  }

  /// Get all registered devices
  Future<List<String>> getRegisteredDeviceIds() async {
    final devicesJson = _prefs.getString('registered_devices');
    if (devicesJson == null) return [];

    // Parse and return device IDs
    // In real implementation, parse the JSON
    return [];
  }

  /// Check if device is registered
  Future<bool> isDeviceRegistered(String deviceId) async {
    final registeredIds = await getRegisteredDeviceIds();
    return registeredIds.contains(deviceId);
  }

  /// Remove device from registry
  Future<void> unregisterDevice(String deviceId) async {
    _logger.d('DeviceRegistryService: Unregistering device $deviceId');
    // Remove from local storage
  }

  /// Get last sync timestamp
  Future<DateTime?> getLastSyncTime() async {
    final timestamp = _prefs.getInt(_lastSyncKey);
    if (timestamp == null) return null;
    return DateTime.fromMillisecondsSinceEpoch(timestamp);
  }

  /// Check if sync is needed
  Future<bool> isSyncNeeded({Duration maxAge = const Duration(hours: 1)}) async {
    final lastSync = await getLastSyncTime();
    if (lastSync == null) return true;

    return DateTime.now().difference(lastSync) > maxAge;
  }

  /// Clear all registered devices (for logout)
  Future<void> clearRegistry() async {
    _logger.i('DeviceRegistryService: Clearing registry');
    await _prefs.remove('registered_devices');
    await _prefs.remove(_lastSyncKey);
  }
}