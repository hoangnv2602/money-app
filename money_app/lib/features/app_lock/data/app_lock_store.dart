import 'dart:convert';
import 'dart:math';

import 'package:crypto/crypto.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import '../../../core/constants/app_constants.dart';

/// Nơi giữ mã PIN và số lần nhập sai, trong vùng lưu trữ bảo mật của máy.
///
/// Số lần sai cũng phải lưu xuống: chỉ giữ trong bộ nhớ thì tắt app mở lại là được thử tiếp.
class AppLockStore {
  /// Mã PIN chỉ có vài nghìn tới một triệu khả năng, băm một lượt thì dò ra ngay nếu vùng lưu trữ bị lộ.
  static const int _hashRounds = 10000;

  final FlutterSecureStorage _storage;

  AppLockStore(this._storage);

  /// Số chữ số của mã đang đặt; null là chưa đặt. Bản cũ chỉ có mã 6 số và không ghi độ dài.
  Future<int?> pinLength() async {
    final parts = (await _storage.read(key: StorageKeys.appLockPin))?.split(':');
    if (parts == null) return null;
    return parts.length == 3 ? int.parse(parts[2]) : 6;
  }

  Future<bool> hasSession() async {
    final token = await _storage.read(key: StorageKeys.authToken);
    return token != null && token.isNotEmpty;
  }

  Future<void> savePin(String pin) async {
    final random = Random.secure();
    final salt = base64Encode(List.generate(16, (_) => random.nextInt(256)));
    await _storage.write(key: StorageKeys.appLockPin, value: '$salt:${_hash(pin, salt)}:${pin.length}');
  }

  Future<bool> matches(String pin) async {
    final parts = (await _storage.read(key: StorageKeys.appLockPin))?.split(':');
    return parts != null && parts.length >= 2 && _hash(pin, parts[0]) == parts[1];
  }

  Future<bool> readBiometric() async =>
      await _storage.read(key: StorageKeys.appLockBiometric) == 'true';

  Future<void> writeBiometric(bool enabled) =>
      _storage.write(key: StorageKeys.appLockBiometric, value: '$enabled');

  Future<({int count, DateTime? retryAt})> readFailures() async {
    final parts = (await _storage.read(key: StorageKeys.appLockFailures))?.split(':');
    if (parts == null || parts.length != 2) return (count: 0, retryAt: null);

    final retryAt = int.tryParse(parts[1]) ?? 0;
    return (
      count: int.tryParse(parts[0]) ?? 0,
      retryAt: retryAt == 0 ? null : DateTime.fromMillisecondsSinceEpoch(retryAt),
    );
  }

  Future<void> writeFailures(int count, DateTime? retryAt) => _storage.write(
    key: StorageKeys.appLockFailures,
    value: '$count:${retryAt?.millisecondsSinceEpoch ?? 0}',
  );

  Future<void> clearFailures() => _storage.delete(key: StorageKeys.appLockFailures);

  Future<void> clear() async {
    await _storage.delete(key: StorageKeys.appLockPin);
    await _storage.delete(key: StorageKeys.appLockBiometric);
    await clearFailures();
  }

  static String _hash(String pin, String salt) {
    final hmac = Hmac(sha256, utf8.encode(salt));
    var digest = hmac.convert(utf8.encode(pin)).bytes;
    for (var i = 1; i < _hashRounds; i++) {
      digest = hmac.convert(digest).bytes;
    }
    return base64Encode(digest);
  }
}
