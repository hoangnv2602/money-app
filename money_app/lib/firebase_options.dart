// File giữ chỗ — CHƯA phải cấu hình Firebase thật.
//
// Chạy `flutterfire configure` ở thư mục money_app/ (sau khi `dart pub global activate
// flutterfire_cli`) để nó ghi đè file này bằng cấu hình thật của Firebase project, sinh theo
// đúng khuôn dạng flutterfire luôn tạo (class DefaultFirebaseOptions, một FirebaseOptions cho
// mỗi nền tảng). Tới lúc đó, PushNotificationService.initialize() tự phát hiện cấu hình giữ
// chỗ này (apiKey rỗng) và bỏ qua Firebase một cách an toàn — app vẫn chạy bình thường, chỉ
// không có push.
library;

import 'package:firebase_core/firebase_core.dart' show FirebaseOptions;
import 'package:flutter/foundation.dart'
    show defaultTargetPlatform, kIsWeb, TargetPlatform;

class DefaultFirebaseOptions {
  DefaultFirebaseOptions._();

  static FirebaseOptions get currentPlatform {
    if (kIsWeb) return web;

    switch (defaultTargetPlatform) {
      case TargetPlatform.android:
        return android;
      case TargetPlatform.iOS:
        return ios;
      case TargetPlatform.macOS:
        return macos;
      default:
        return web;
    }
  }

  /// `apiKey` rỗng là cờ báo "chưa cấu hình" — xem
  /// `PushNotificationService._isPlaceholder`.
  static const FirebaseOptions web = FirebaseOptions(
    apiKey: '',
    appId: '',
    messagingSenderId: '',
    projectId: '',
  );

  static const FirebaseOptions android = FirebaseOptions(
    apiKey: '',
    appId: '',
    messagingSenderId: '',
    projectId: '',
  );

  static const FirebaseOptions ios = FirebaseOptions(
    apiKey: '',
    appId: '',
    messagingSenderId: '',
    projectId: '',
    iosBundleId: 'com.supperapp.moneyApp',
  );

  static const FirebaseOptions macos = FirebaseOptions(
    apiKey: '',
    appId: '',
    messagingSenderId: '',
    projectId: '',
    iosBundleId: 'com.supperapp.moneyApp',
  );
}
