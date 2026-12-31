import 'package:flutter/foundation.dart';
import 'package:local_auth/local_auth.dart';
import 'package:local_auth_android/local_auth_android.dart';
import 'package:local_auth_darwin/local_auth_darwin.dart';

import '../../../core/utils/app_log.dart';

/// Hỏi vân tay hoặc khuôn mặt của máy. Mọi trục trặc đều coi là "không được": người dùng
/// luôn còn mã PIN để vào.
class BiometricAuth {
  final LocalAuthentication _auth;

  BiometricAuth([LocalAuthentication? auth]) : _auth = auth ?? LocalAuthentication();

  Future<bool> isAvailable() async {
    if (kIsWeb) return false;

    try {
      return (await _auth.getAvailableBiometrics()).isNotEmpty;
    } catch (e) {
      AppLog.info('Máy không dùng được vân tay/khuôn mặt: $e');
      return false;
    }
  }

  Future<bool> authenticate({
    required String title,
    required String reason,
    required String cancel,
  }) async {
    try {
      return await _auth.authenticate(
        localizedReason: reason,
        // Không cho rơi về mật khẩu màn hình: người biết mật khẩu máy của mình thì mã PIN
        // riêng của app là lớp chặn duy nhất còn lại.
        biometricOnly: true,
        authMessages: [
          AndroidAuthMessages(signInTitle: title, signInHint: '', cancelButton: cancel),
          const IOSAuthMessages(localizedFallbackTitle: ''),
        ],
      );
    } catch (e) {
      AppLog.info('Chưa xác thực được bằng vân tay/khuôn mặt: $e');
      return false;
    }
  }
}
