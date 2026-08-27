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
