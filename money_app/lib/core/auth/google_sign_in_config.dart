import 'package:flutter/foundation.dart';

/// OAuth Client ID (loại "Web application") lấy từ Google Cloud Console — chỉ nền tảng
/// web cần khai ở đây; Android/iOS tự đọc client id tương ứng từ
/// `google-services.json`/`GoogleService-Info.plist`.
///
/// Còn để trống: tạo OAuth Client ID trên Google Cloud Console (hoặc `flutterfire
/// configure` nếu dự án đã gắn Firebase) rồi điền vào đây để bật đăng nhập Google trên
/// web. Xem [GoogleSignInWebClientId.isConfigured] — chỗ gọi phải tự kiểm trước khi
/// dùng, đừng để `GoogleSignIn` ném lỗi khó hiểu vì thiếu cấu hình.
class GoogleSignInWebClientId {
  const GoogleSignInWebClientId._();

  static const String value = '';

  static bool get isConfigured => value.isNotEmpty;
}

/// Có cho đăng nhập bằng Google hay không. iPhone chưa có: App Store đòi app có nút Google phải kèm một cách đăng
/// nhập giấu được email (Sign in with Apple), và thiếu client id trong Info.plist thì bấm vào là app tắt ngang.
bool get canSignInWithGoogle => kIsWeb
    ? GoogleSignInWebClientId.isConfigured
    : defaultTargetPlatform == TargetPlatform.android;
