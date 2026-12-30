/// Kết quả xin mã xác minh email.
class EmailVerification {
  final String email;

  /// Đã xác minh từ trước (ví dụ trên máy khác), không cần nhập mã nữa.
  final bool alreadyVerified;

  /// Bao nhiêu giây nữa thì xin được mã khác.
  final int resendAfterSeconds;

  const EmailVerification({
    required this.email,
    this.alreadyVerified = false,
    this.resendAfterSeconds = 0,
  });

  factory EmailVerification.fromJson(Map<String, dynamic> json) => EmailVerification(
        email: json['email'] as String? ?? '',
        alreadyVerified: json['alreadyVerified'] as bool? ?? false,
        resendAfterSeconds: json['resendAfterSeconds'] as int? ?? 0,
      );
}
